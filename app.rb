# ============================================================================
# BookClub Manager - Application Principale
# ============================================================================
# Application web Sinatra pour la gestion de clubs de lecture avec:
# - Authentification des utilisateurs
# - Catalogue de livres avec notation
# - Clubs de lecture collaboratifs
# - Moteur de recommandation
# - Quiz de culture littéraire
# - Système de gamification (badges)
# ============================================================================

# Importation des gems nécessaires
require 'sinatra'              # Framework web léger
require 'sinatra/activerecord' # Intégration ActiveRecord avec Sinatra
require 'bcrypt'               # Hachage des mots de passe
require 'erubis'               # Moteur de templates ERB
require 'json'                 # Manipulation JSON
require 'rotp'                 # Authentification 2FA
require 'rqrcode'              # Génération QR code
require 'faraday'              # Client HTTP
require 'omniauth'             # Authentification OAuth
require 'omniauth-google-oauth2'  # OAuth Google
require 'omniauth-facebook'    # OAuth Facebook
require 'dotenv'               # Chargement des variables d'environnement
require 'logger'               # Système de logging avancé
require 'fileutils'           # Gestion des fichiers

# Charger les variables d'environnement depuis .env
Dotenv.load

# ============================================================================
# Configuration du système de logging avancé
# ============================================================================

# Créer le dossier logs s'il n'existe pas
FileUtils.mkdir_p('logs') unless Dir.exist?('logs')

# Configuration du logger principal
$logger = Logger.new('logs/application.log', 'daily')
$logger.level = Logger::INFO
$logger.formatter = proc do |severity, datetime, progname, msg|
  "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
end

# Logger pour les erreurs séparées
$error_logger = Logger.new('logs/errors.log', 'daily')
$error_logger.level = Logger::ERROR
$error_logger.formatter = proc do |severity, datetime, progname, msg|
  "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
end

# Logger pour les requêtes API
$api_logger = Logger.new('logs/api.log', 'daily')
$api_logger.level = Logger::INFO
$api_logger.formatter = proc do |severity, datetime, progname, msg|
  "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
end

# Logger pour les activités utilisateur
$activity_logger = Logger.new('logs/activities.log', 'daily')
$activity_logger.level = Logger::INFO
$activity_logger.formatter = proc do |severity, datetime, progname, msg|
  "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
end

# Méthodes helper pour le logging
def log_info(message, context = {})
  $logger.info("#{message} | Context: #{context.to_json}")
  $activity_logger.info("#{message} | Context: #{context.to_json}")
end

def log_warning(message, context = {})
  $logger.warn("#{message} | Context: #{context.to_json}")
end

def log_error(message, context = {})
  $logger.error("#{message} | Context: #{context.to_json}")
  $error_logger.error("#{message} | Context: #{context.to_json}")
end

def log_api_request(endpoint, method, params = {}, response = {})
  $api_logger.info("#{method} #{endpoint} | Params: #{params.to_json} | Response: #{response.to_json}")
end

# Logs de test pour vérifier le système
log_info("Système de logging initialisé", { version: "1.0", status: "active" })
log_info("Application BookClub Manager démarrée", { environment: settings.environment, port: 9292 })
log_warning("Ceci est un avertissement de test", { test: true, timestamp: Time.now.to_s })
log_error("Ceci est une erreur de test", { test: true, severity: "low" })
log_api_request('/test/endpoint', 'GET', { test: true }, { status: "success" })

# ============================================================================
# Service de traduction avec API en ligne (MyMemory)
# ============================================================================

def translate_text(text, source_lang = 'auto', target_lang = 'fr')
  begin
    # API MyMemory (gratuite, pas de clé API requise pour usage modéré)
    url = "https://api.mymemory.translated.net/get"
    
    response = Faraday.get(url) do |req|
      req.params = {
        q: text,
        langpair: "#{source_lang}|#{target_lang}"
      }
    end
    
    if response.success?
      data = JSON.parse(response.body)
      
      if data['responseStatus'] == 200
        translated_text = data['responseData']['translatedText']
        log_info("Traduction réussie", { 
          source_lang: source_lang, 
          target_lang: target_lang, 
          original_length: text.length,
          translated_length: translated_text.length 
        })
        return translated_text
      else
        log_error("Erreur de traduction API", { 
          status: data['responseStatus'], 
          message: data['responseDetails'] 
        })
        return text # Retourner le texte original en cas d'erreur
      end
    else
      log_error("Erreur de requête API", { 
        status: response.status, 
        body: response.body 
      })
      return text
    end
  rescue => e
    log_error("Exception lors de la traduction", { 
      error: e.message, 
      backtrace: e.backtrace[0..3] 
    })
    return text
  end
end

# ============================================================================
# Configuration de l'application Sinatra
# ============================================================================

# Configuration de la base de données via fichier YAML
set :database_file, 'config/database.yml'

# Configuration des dossiers statiques et vues
set :public_folder, 'public'    # Dossier pour les fichiers statiques (CSS, JS, images)
set :views, 'views'             # Dossier contenant les templates ERB
set :erb, :escape_html => true  # Échapper automatiquement le HTML pour la sécurité

# ============================================================================
# Configuration OmniAuth pour OAuth
# ============================================================================

# Charger les variables d'environnement depuis .env
Dotenv.load

auth_config = {
  google_client_id: ENV['GOOGLE_CLIENT_ID'],
  google_client_secret: ENV['GOOGLE_CLIENT_SECRET'],
  facebook_app_id: ENV['FACEBOOK_APP_ID'],
  facebook_app_secret: ENV['FACEBOOK_APP_SECRET']
}

use OmniAuth::Builder do
  if auth_config[:google_client_id] && auth_config[:google_client_secret]
    provider :google_oauth2, auth_config[:google_client_id], auth_config[:google_client_secret], {
      scope: ['email', 'profile']
    }
  end

  if auth_config[:facebook_app_id] && auth_config[:facebook_app_secret]
    provider :facebook, auth_config[:facebook_app_id], auth_config[:facebook_app_secret], {
      scope: ['email']
    }
  end
end

# ============================================================================
# Helpers pour les logs d'activité
# ============================================================================

helpers do
  # Enregistre une activité utilisateur
  def log_activity(user, action, details = nil)
    ActivityLog.create(
      user: user,
      action: action,
      ip_address: request.ip,
      user_agent: request.user_agent,
      details: details
    )
  end
  
  # Rate limiting basé sur l'IP
  def check_rate_limit(key, max_requests, time_window = 60)
    redis_key = "rate_limit:#{key}:#{request.ip}"
    current_count = session[redis_key] || 0
    current_time = Time.now.to_i
    
    if session["#{redis_key}:time"].nil? || current_time - session["#{redis_key}:time"] > time_window
      session[redis_key] = 1
      session["#{redis_key}:time"] = current_time
      return true
    end
    
    if current_count >= max_requests
      return false
    end
    
    session[redis_key] = current_count + 1
    true
  end
  
  # Rate limiting pour la connexion
  def check_login_rate_limit
    unless check_rate_limit('login', 5, 300) # 5 tentatives par 5 minutes
      @error = "Trop de tentatives de connexion. Veuillez réessayer dans 5 minutes."
      erb :login
      halt
    end
  end
end

# ============================================================================
# Configuration des sessions
# ============================================================================
enable :sessions  # Activation des sessions pour stocker les données utilisateur
# Clé secrète pour chiffrer les sessions (doit faire exactement 32 octets pour AES-256)
set :session_secret, ENV['SESSION_SECRET'] || 'change-me-in-production'

# ============================================================================
# Chargement des modèles et contrôleurs
# ============================================================================
# Chargement automatique de tous les fichiers modèles dans app/models/
Dir.glob('./app/models/*.rb').each { |file| require file }
# Chargement automatique de tous les fichiers contrôleurs dans app/controllers/
Dir.glob('./app/controllers/*.rb').each { |file| require file }

# ============================================================================
# Helpers (méthodes d'aide disponibles dans toutes les vues)
# ============================================================================
helpers do
  # Retourne l'utilisateur connecté actuel depuis la session
  # Utilise le mémoïzation (@current_user ||=) pour éviter les requêtes répétées
  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  # Vérifie si un utilisateur est connecté
  # Retourne true si current_user existe, false sinon
  def logged_in?
    !!current_user
  end

  # Middleware de protection: redirige vers login si l'utilisateur n'est pas connecté
  # À utiliser avant les routes qui nécessitent une authentification
  def require_login
    unless logged_in?
      redirect '/login'
    end
  end

  # Échappe les caractères HTML pour prévenir les attaques XSS
  def escape_html(text)
    CGI.escapeHTML(text)
  end
end

# ============================================================================
# Routes de l'application
# ============================================================================

# ----------------------------------------------------------------------------
# Page d'accueil
# ----------------------------------------------------------------------------
get '/' do
  # Affiche la nouvelle page d'accueil moderne
  erb :home
end

# ----------------------------------------------------------------------------
# Page de contact
# ----------------------------------------------------------------------------
get '/contact' do
  erb :contact
end

# ----------------------------------------------------------------------------
# Page à propos
# ----------------------------------------------------------------------------
get '/about' do
  erb :about
end

# ----------------------------------------------------------------------------
# Routes d'authentification
# ----------------------------------------------------------------------------

# Affiche le formulaire de connexion
get '/login' do
  erb :login
end

# Traite la soumission du formulaire de connexion
post '/login' do
  # Appliquer le rate limiting
  check_login_rate_limit
  
  # Recherche l'utilisateur par email
  user = User.find_by(email: params[:email])
  # Vérifie si l'utilisateur existe et si le mot de passe est correct
  if user && user.authenticate(params[:password])
    # Vérifie si l'email est confirmé
    unless user.email_confirmed?
      @error = "Veuillez confirmer votre email avant de vous connecter. Un nouveau lien de confirmation a été envoyé."
      user.send_confirmation_email
      erb :login
      return
    end
    
    # Vérifie si la 2FA est activée
    if user.two_factor_enabled
      session[:pending_user_id] = user.id
      redirect '/two_factor/verify'
      return
    end
    
    # Vérifie si le compte nécessite 2FA obligatoire
    if user.requires_mandatory_2fa?
      session[:pending_user_id] = user.id
      session[:mandatory_2fa] = true
      redirect '/two_factor/setup'
      return
    end
    
    # Stocke l'ID utilisateur dans la session
    session[:user_id] = user.id
    # Enregistre l'activité de connexion
    log_activity(user, 'login', 'Connexion réussie')
    # Redirige vers le dashboard après connexion réussie
    redirect '/dashboard'
  else
    # Enregistre l'activité de connexion échouée
    log_activity(nil, 'login_failed', "Email: #{params[:email]}")
    # Affiche un message d'erreur si la connexion échoue
    @error = 'Invalid email or password'
    erb :login
  end
end

# Affiche le formulaire d'inscription
get '/register' do
  erb :register
end

# Traite la soumission du formulaire d'inscription
post '/register' do
  # Crée un nouvel utilisateur avec les données du formulaire
  user = User.new(
    email: params[:email],
    username: params[:username],
    password: params[:password]
  )
  
  # Tente de sauvegarder l'utilisateur en base de données
  if user.save
    # Envoie l'email de confirmation
    user.send_confirmation_email
    
    @success = "Compte créé avec succès! Veuillez confirmer votre email en cliquant sur le lien envoyé."
    redirect '/login'
  else
    # Affiche les erreurs de validation si l'inscription échoue
    @error = user.errors.full_messages.join(', ')
    erb :register
  end
end

# Déconnecte l'utilisateur et détruit la session
get '/logout' do
  user = current_user
  session.clear
  log_activity(user, 'logout', 'Déconnexion') if user
  redirect '/'
end

# Confirmation de l'email via le lien envoyé
get '/confirm/:token' do
  user = User.find_by(confirmation_token: params[:token])
  
  if user && user.confirm_email(params[:token])
    @success = "Votre email a été confirmé avec succès! Vous pouvez maintenant vous connecter."
    redirect '/login'
  else
    @error = "Lien de confirmation invalide ou expiré."
    redirect '/login'
  end
end

# Affiche le formulaire de demande de réinitialisation de mot de passe
get '/forgot_password' do
  erb :forgot_password
end

# Traite la demande de réinitialisation de mot de passe
post '/forgot_password' do
  user = User.find_by(email: params[:email])
  
  if user
    user.send_password_reset_email
    @success = "Un email de réinitialisation a été envoyé à votre adresse email."
    redirect '/login'
  else
    @error = "Aucun utilisateur trouvé avec cet email."
    erb :forgot_password
  end
end

# Affiche le formulaire de réinitialisation de mot de passe avec le token
get '/reset_password/:token' do
  user = User.find_by(reset_password_token: params[:token])
  
  unless user
    @error = "Lien de réinitialisation invalide ou expiré."
    redirect '/forgot_password'
    return
  end
  
  @token = params[:token]
  erb :reset_password
end

# Traite la réinitialisation du mot de passe
post '/reset_password/:token' do
  user = User.find_by(reset_password_token: params[:token])
  
  unless user
    @error = "Lien de réinitialisation invalide ou expiré."
    redirect '/forgot_password'
    return
  end
  
  if params[:password] != params[:password_confirmation]
    @error = "Les mots de passe ne correspondent pas."
    @token = params[:token]
    erb :reset_password
    return
  end
  
  if user.reset_password(params[:token], params[:password])
    @success = "Votre mot de passe a été réinitialisé avec succès! Vous pouvez maintenant vous connecter."
    redirect '/login'
  else
    @error = "Erreur lors de la réinitialisation du mot de passe."
    @token = params[:token]
    erb :reset_password
  end
end

# ----------------------------------------------------------------------------
# Dashboard utilisateur
# ----------------------------------------------------------------------------
get '/dashboard' do
  # Protège la route: nécessite une connexion
  require_login
  # Récupère l'utilisateur connecté
  @user = current_user
  # Récupère les livres de l'utilisateur avec eager loading pour optimiser les performances
  @user_books = @user.user_books.includes(:book)
  # Récupère les memberships (clubs) de l'utilisateur avec eager loading
  @memberships = @user.memberships.includes(:book_club)
  # Récupère les badges obtenus par l'utilisateur
  @badges = @user.badges
  # Affiche la vue dashboard.erb
  erb :dashboard
end

# ----------------------------------------------------------------------------
# Routes pour les livres
# ----------------------------------------------------------------------------

# Affiche la liste de tous les livres avec filtres et pagination
get '/books' do
  @books = Book.includes(:user_books).all
  
  # Filtres
  if params[:genre] && !params[:genre].empty?
    @books = @books.where(genre: params[:genre])
  end
  
  if params[:author] && !params[:author].empty?
    @books = @books.where('author LIKE ?', "%#{params[:author]}%")
  end
  
  # Pagination
  page = (params[:page] || 1).to_i
  per_page = 12
  @total_books = @books.count
  @total_pages = (@total_books.to_f / per_page).ceil
  @current_page = page
  
  @books = @books.offset((page - 1) * per_page).limit(per_page)
  
  # Récupérer tous les genres uniques pour le filtre
  @genres = Book.distinct.pluck(:genre).compact.sort
  
  erb :books_index
end

# Affiche les détails d'un livre spécifique
get '/books/:id' do
  # Récupère le livre par son ID
  @book = Book.find(params[:id])
  # Si l'utilisateur est connecté, récupère sa relation avec ce livre (note, critique)
  @user_book = @book.user_books.find_by(user: current_user) if logged_in?
  # Récupère les recommandations basées sur ce livre
  @recommendations = @book.recommendations
  erb :books_show
end

# Permet à un utilisateur de noter et critiquer un livre
post '/books/:id/rate' do
  require_login
  # Trouve ou crée la relation entre l'utilisateur et le livre
  user_book = UserBook.find_or_create_by(
    user: current_user,
    book: Book.find(params[:id])
  )
  # Met à jour la note, le statut et la critique
  user_book.update(rating: params[:rating], status: 'read', review: params[:review])
  # Redirige vers la page du livre
  redirect "/books/#{params[:id]}"
end

# ----------------------------------------------------------------------------
# Routes pour les critiques détaillées
# ----------------------------------------------------------------------------

# Créer une critique détaillée pour un livre
post '/books/:id/reviews' do
  require_login
  book = Book.find(params[:id])
  
  review = Review.create(
    user: current_user,
    book: book,
    title: params[:title],
    content: params[:content]
  )
  
  if review.save
    @success = "Critique publiée avec succès!"
    # Donner de l'XP pour avoir écrit une critique
    current_user.add_xp(5)
  else
    @error = review.errors.full_messages.join(', ')
  end
  
  redirect "/books/#{book.id}"
end

# Liker une critique
post '/reviews/:id/like' do
  require_login
  review = Review.find(params[:id])
  review.update(likes: review.likes + 1)
  redirect "/books/#{review.book.id}"
end

# ----------------------------------------------------------------------------
# Routes pour les listes de lecture personnalisées
# ----------------------------------------------------------------------------

# Liste des listes de lecture de l'utilisateur
get '/reading_lists' do
  require_login
  @reading_lists = current_user.reading_lists.order(created_at: :desc)
  erb :reading_lists
end

# Créer une nouvelle liste de lecture
post '/reading_lists' do
  require_login
  reading_list = ReadingList.create(
    user: current_user,
    name: params[:name],
    description: params[:description],
    color: params[:color] || '#667eea',
    is_public: params[:is_public] == 'true'
  )
  
  if reading_list.save
    @success = "Liste de lecture créée avec succès!"
  else
    @error = reading_list.errors.full_messages.join(', ')
  end
  
  redirect '/reading_lists'
end

# Afficher une liste de lecture spécifique
get '/reading_lists/:id' do
  require_login
  @reading_list = ReadingList.find(params[:id])
  
  # Vérifier que l'utilisateur est le propriétaire ou que la liste est publique
  unless @reading_list.user_id == current_user.id || @reading_list.is_public
    @error = "Vous n'avez pas accès à cette liste."
    redirect '/reading_lists'
    return
  end
  
  erb :reading_list_show
end

# Ajouter un livre à une liste de lecture
post '/reading_lists/:id/add_book' do
  require_login
  reading_list = ReadingList.find(params[:id])
  
  # Vérifier que l'utilisateur est le propriétaire
  unless reading_list.user_id == current_user.id
    @error = "Vous n'avez pas le droit de modifier cette liste."
    redirect '/reading_lists'
    return
  end
  
  book = Book.find(params[:book_id])
  
  # Vérifier que le livre n'est pas déjà dans la liste
  unless reading_list.books.include?(book)
    position = reading_list.reading_list_items.count
    ReadingListItem.create(
      reading_list: reading_list,
      book: book,
      position: position
    )
    @success = "Livre ajouté à la liste!"
  else
    @error = "Ce livre est déjà dans la liste."
  end
  
  redirect "/reading_lists/#{reading_list.id}"
end

# Supprimer un livre d'une liste de lecture
post '/reading_lists/:id/remove_book' do
  require_login
  reading_list = ReadingList.find(params[:id])
  
  # Vérifier que l'utilisateur est le propriétaire
  unless reading_list.user_id == current_user.id
    @error = "Vous n'avez pas le droit de modifier cette liste."
    redirect '/reading_lists'
    return
  end
  
  book = Book.find(params[:book_id])
  reading_list.reading_list_items.find_by(book: book)&.destroy
  
  @success = "Livre supprimé de la liste!"
  redirect "/reading_lists/#{reading_list.id}"
end

# Supprimer une liste de lecture
post '/reading_lists/:id/delete' do
  require_login
  reading_list = ReadingList.find(params[:id])
  
  # Vérifier que l'utilisateur est le propriétaire
  unless reading_list.user_id == current_user.id
    @error = "Vous n'avez pas le droit de supprimer cette liste."
    redirect '/reading_lists'
    return
  end
  
  reading_list.destroy
  @success = "Liste supprimée avec succès!"
  redirect '/reading_lists'
end

# ----------------------------------------------------------------------------
# Routes pour la messagerie privée
# ----------------------------------------------------------------------------

# Liste des conversations de l'utilisateur
get '/messages' do
  require_login
  # Récupérer tous les utilisateurs avec qui l'utilisateur a des conversations
  @conversations = User.where(id: Message.where(sender: current_user).or(Message.where(recipient: current_user))
    .select(:sender_id, :recipient_id)
    .map { |m| [m.sender_id, m.recipient_id] }.flatten.uniq - [current_user.id])
  erb :messages
end

# Conversation avec un utilisateur spécifique
get '/messages/:user_id' do
  require_login
  @other_user = User.find(params[:user_id])
  
  # Récupérer tous les messages entre les deux utilisateurs
  @messages = Message.where(
    "(sender_id = ? AND recipient_id = ?) OR (sender_id = ? AND recipient_id = ?)",
    current_user.id, @other_user.id, @other_user.id, current_user.id
  ).order(created_at: :asc)
  
  # Marquer les messages reçus comme lus
  Message.where(recipient: current_user, sender: @other_user, read_at: nil).update_all(read_at: Time.now)
  
  erb :messages_conversation
end

# Envoyer un message
post '/messages/:user_id' do
  require_login
  recipient = User.find(params[:user_id])
  
  message = Message.create(
    sender: current_user,
    recipient: recipient,
    content: params[:content]
  )
  
  if message.save
    @success = "Message envoyé!"
  else
    @error = message.errors.full_messages.join(', ')
  end
  
  redirect "/messages/#{recipient.id}"
end

# ----------------------------------------------------------------------------
# Routes pour les profils publics
# ----------------------------------------------------------------------------

# Profil public d'un utilisateur
get '/users/:id' do
  @user = User.find(params[:id])
  @user_books = @user.user_books.includes(:book)
  @reviews = @user.reviews.order(likes: :desc).limit(5)
  erb :user_profile
end

# ----------------------------------------------------------------------------
# Routes pour les défis hebdomadaires
# ----------------------------------------------------------------------------

# Liste des défis hebdomadaires actifs
get '/challenges' do
  require_login
  @active_challenges = WeeklyChallenge.current_week
  @user_challenges = current_user.user_challenges.includes(:weekly_challenge)
  erb :challenges
end

# Rejoindre un défi
post '/challenges/:id/join' do
  require_login
  challenge = WeeklyChallenge.find(params[:id])
  
  # Vérifier que l'utilisateur n'a pas déjà rejoint ce défi
  unless current_user.user_challenges.exists?(weekly_challenge: challenge)
    UserChallenge.create(
      user: current_user,
      weekly_challenge: challenge,
      progress: 0
    )
    @success = "Défi rejoint avec succès!"
  else
    @error = "Vous avez déjà rejoint ce défi."
  end
  
  redirect '/challenges'
end

# ----------------------------------------------------------------------------
# Routes pour l'authentification à deux facteurs (2FA)
# ----------------------------------------------------------------------------

# Page de configuration de la 2FA
get '/settings/two_factor' do
  require_login
  erb :two_factor_setup
end

# Générer le secret 2FA
post '/settings/two_factor/generate' do
  require_login
  current_user.generate_two_factor_secret
  redirect '/settings/two_factor'
end

# Activer la 2FA après vérification du code
post '/settings/two_factor/enable' do
  require_login
  if current_user.verify_two_factor_code(params[:code])
    current_user.enable_two_factor
    @success = "2FA activée avec succès!"
  else
    @error = "Code invalide. Veuillez réessayer."
  end
  redirect '/settings/two_factor'
end

# Désactiver la 2FA
post '/settings/two_factor/disable' do
  require_login
  if current_user.verify_two_factor_code(params[:code])
    current_user.disable_two_factor
    @success = "2FA désactivée avec succès!"
  else
    @error = "Code invalide. Veuillez réessayer."
  end
  redirect '/settings/two_factor'
end

# Page de vérification 2FA lors de la connexion
get '/two_factor/verify' do
  @user_id = session[:pending_user_id]
  unless @user_id
    redirect '/login'
  end
  erb :two_factor_verify
end

# Vérifier le code 2FA lors de la connexion
post '/two_factor/verify' do
  @user_id = session[:pending_user_id]
  user = User.find(@user_id)
  
  if user.verify_two_factor_code(params[:code])
    session[:user_id] = user.id
    session.delete(:pending_user_id)
    redirect '/dashboard'
  else
    @error = "Code invalide. Veuillez réessayer."
    erb :two_factor_verify
  end
end

# ----------------------------------------------------------------------------
# API REST endpoints
# ----------------------------------------------------------------------------

# API: Liste tous les livres (JSON)
get '/api/v1/books' do
  content_type :json
  books = Book.all
  books.map { |b| { id: b.id, title: b.title, author: b.author, genre: b.genre, average_rating: b.average_rating } }.to_json
end

# API: Détails d'un livre (JSON)
get '/api/v1/books/:id' do
  content_type :json
  book = Book.find(params[:id])
  {
    id: book.id,
    title: book.title,
    author: book.author,
    genre: book.genre,
    publication_year: book.publication_year,
    synopsis: book.synopsis,
    average_rating: book.average_rating
  }.to_json
end

# API: Liste des utilisateurs (JSON) - nécessite authentification
get '/api/v1/users' do
  require_login
  content_type :json
  users = User.all.select(:id, :username, :email, :level, :xp)
  users.map { |u| { id: u.id, username: u.username, email: u.email, level: u.level, xp: u.xp } }.to_json
end

# API: Profil utilisateur (JSON)
get '/api/v1/users/:id' do
  content_type :json
  user = User.find(params[:id])
  {
    id: user.id,
    username: user.username,
    level: user.level,
    xp: user.xp,
    level_title: user.level_title,
    books_read: user.user_books.where(status: 'read').count,
    badges_count: user.badges.count
  }.to_json
end

# API: Classement des utilisateurs (JSON)
get '/api/v1/leaderboard' do
  content_type :json
  users = User.order(xp: :desc).limit(10)
  users.map.with_index(1) do |u, index|
    {
      rank: index,
      id: u.id,
      username: u.username,
      level: u.level,
      xp: u.xp,
      level_title: u.level_title
    }
  end.to_json
end

# API: Créer une critique (JSON) - nécessite authentification
post '/api/v1/books/:id/reviews' do
  require_login
  content_type :json
  book = Book.find(params[:id])
  
  review = Review.create(
    user: current_user,
    book: book,
    title: params[:title],
    content: params[:content]
  )
  
  if review.save
    current_user.add_xp(5)
    status 201
    { success: true, review_id: review.id }.to_json
  else
    status 422
    { success: false, errors: review.errors.full_messages }.to_json
  end
end

# ----------------------------------------------------------------------------
# Routes pour les commentaires sur les critiques
# ----------------------------------------------------------------------------

# Ajouter un commentaire sur une critique
post '/reviews/:id/comments' do
  require_login
  review = Review.find(params[:id])
  
  comment = ReviewComment.create(
    review: review,
    user: current_user,
    content: params[:content]
  )
  
  if comment.save
    current_user.add_xp(2)
    redirect back
  else
    @error = comment.errors.full_messages.join(', ')
    redirect back
  end
end

# ----------------------------------------------------------------------------
# Routes pour le système de follow (abonnements)
# ----------------------------------------------------------------------------

# Suivre un utilisateur
post '/users/:id/follow' do
  require_login
  user_to_follow = User.find(params[:id])
  
  if user_to_follow.id == current_user.id
    @error = "Vous ne pouvez pas vous suivre vous-même"
    redirect back
  else
    follow = Follow.find_or_create_by(
      follower: current_user,
      following: user_to_follow
    )
    
    if follow.persisted?
      @success = "Vous suivez maintenant #{user_to_follow.username}"
      current_user.add_xp(1)
    else
      @error = "Erreur lors du follow"
    end
    
    redirect back
  end
end

# Arrêter de suivre un utilisateur
post '/users/:id/unfollow' do
  require_login
  user_to_unfollow = User.find(params[:id])
  
  follow = Follow.find_by(
    follower: current_user,
    following: user_to_unfollow
  )
  
  if follow
    follow.destroy
    @success = "Vous ne suivez plus #{user_to_unfollow.username}"
  else
    @error = "Vous ne suiviez pas cet utilisateur"
  end
  
  redirect back
end

# ----------------------------------------------------------------------------
# Routes pour les bookmarks (marque-pages)
# ----------------------------------------------------------------------------

# Ajouter un bookmark
post '/books/:id/bookmark' do
  require_login
  book = Book.find(params[:id])
  
  bookmark = Bookmark.find_or_create_by(
    user: current_user,
    book: book,
    page_number: params[:page_number],
    note: params[:note]
  )
  
  if bookmark.persisted?
    @success = "Marque-page ajouté"
  else
    @error = bookmark.errors.full_messages.join(', ')
  end
  
  redirect back
end

# Supprimer un bookmark
post '/books/:id/unbookmark' do
  require_login
  book = Book.find(params[:id])
  
  bookmark = Bookmark.find_by(
    user: current_user,
    book: book
  )
  
  if bookmark
    bookmark.destroy
    @success = "Marque-page supprimé"
  else
    @error = "Marque-page non trouvé"
  end
  
  redirect back
end

# Liste des bookmarks de l'utilisateur
get '/bookmarks' do
  require_login
  @bookmarks = current_user.bookmarks.includes(:book).order(created_at: :desc)
  erb :bookmarks
end

# ----------------------------------------------------------------------------
# Routes pour l'édition de profil
# ----------------------------------------------------------------------------

# Formulaire d'édition de profil
get '/profile/edit' do
  require_login
  erb :edit_profile
end

# Mettre à jour le profil
post '/profile/update' do
  require_login
  
  current_user.username = params[:username] if params[:username]
  current_user.email = params[:email] if params[:email]
  
  # Mise à jour du mot de passe si fourni
  if params[:password] && !params[:password].empty?
    current_user.password = params[:password]
  end
  
  if current_user.save
    @success = "Profil mis à jour avec succès"
  else
    @error = current_user.errors.full_messages.join(', ')
  end
  
  redirect '/profile/edit'
end

# ----------------------------------------------------------------------------
# Routes pour les objectifs de lecture
# ----------------------------------------------------------------------------

# Page des objectifs de lecture
get '/reading_goals' do
  require_login
  erb :reading_goals
end

# Mettre à jour les objectifs de lecture
post '/reading_goals/update' do
  require_login
  
  current_user.monthly_reading_goal = params[:monthly_goal].to_i if params[:monthly_goal]
  current_user.yearly_reading_goal = params[:yearly_goal].to_i if params[:yearly_goal]
  
  if current_user.save
    @success = "Objectifs de lecture mis à jour avec succès"
  else
    @error = current_user.errors.full_messages.join(', ')
  end
  
  redirect '/reading_goals'
end

# ----------------------------------------------------------------------------
# Routes pour les rapports mensuels de lecture
# ----------------------------------------------------------------------------

# Page des rapports mensuels
get '/monthly_reports' do
  require_login
  @months = (1..12).to_a.reverse
  @year = params[:year] ? params[:year].to_i : Time.now.year
  erb :monthly_reports
end

# ----------------------------------------------------------------------------
# Routes pour les thèmes personnalisables
# ----------------------------------------------------------------------------

# Page des thèmes personnalisables
get '/themes' do
  require_login
  erb :custom_themes
end

# ----------------------------------------------------------------------------
# API REST publique
# ----------------------------------------------------------------------------

# Documentation de l'API
get '/api/docs' do
  erb :api_docs
end

# API v1 - Liste des livres
get '/api/v1/books' do
  content_type :json
  
  books = Book.all.limit(50).map do |book|
    {
      id: book.id,
      title: book.title,
      author: book.author,
      genre: book.genre,
      publication_year: book.publication_year,
      page_count: book.page_count
    }
  end
  
  { books: books, count: books.length }.to_json
end

# API v1 - Détails d'un livre
get '/api/v1/books/:id' do
  content_type :json
  
  book = Book.find(params[:id])
  
  {
    id: book.id,
    title: book.title,
    author: book.author,
    genre: book.genre,
    publication_year: book.publication_year,
    page_count: book.page_count,
    synopsis: book.synopsis,
    isbn: book.isbn
  }.to_json
rescue ActiveRecord::RecordNotFound
  status 404
  { error: 'Book not found' }.to_json
end

# API v1 - Recherche de livres
get '/api/v1/books/search' do
  content_type :json
  
  query = params[:q]
  return { books: [], count: 0 }.to_json unless query
  
  books = Book.where('title LIKE ? OR author LIKE ?', "%#{query}%", "%#{query}%")
              .limit(20)
              .map do |book|
    {
      id: book.id,
      title: book.title,
      author: book.author,
      genre: book.genre
    }
  end
  
  { books: books, count: books.length }.to_json
end

# API v1 - Statistiques globales (public)
get '/api/v1/stats' do
  content_type :json
  
  {
    total_books: Book.count,
    total_users: User.count,
    total_clubs: BookClub.count,
    total_reviews: Review.count
  }.to_json
end

# ----------------------------------------------------------------------------
# Routes pour le rapport annuel (Spotify Wrapped style)
# ----------------------------------------------------------------------------

# Page du rapport annuel
get '/annual_report' do
  require_login
  @year = params[:year] ? params[:year].to_i : Time.now.year
  erb :annual_report
end

# ----------------------------------------------------------------------------
# Routes pour la heatmap d'activité
# ----------------------------------------------------------------------------

# Page de la heatmap d'activité
get '/activity_heatmap' do
  require_login
  erb :activity_heatmap
end

# API pour les données d'activité
get '/api/activity_data' do
  require_login
  
  content_type :json
  
  # Générer les données d'activité pour les 365 derniers jours
  activity_data = []
  end_date = Date.today
  start_date = end_date - 364.days
  
  (start_date..end_date).each do |date|
    # Compter les livres lus ce jour-là
    books_read = current_user.user_books.where(status: 'read')
                                        .where('DATE(updated_at) = ?', date)
                                        .count
    
    activity_data << {
      date: date.strftime('%Y-%m-%d'),
      count: books_read,
      level: [books_read, 4].min # 0-4 niveaux comme GitHub
    }
  end
  
  activity_data.to_json
end

# ----------------------------------------------------------------------------
# Routes pour le mode lecture immersif
# ----------------------------------------------------------------------------

# Page de lecture immersif pour un livre
get '/books/:id/immersive' do
  require_login
  @book = Book.find(params[:id])
  erb :immersive_reading
end

# ----------------------------------------------------------------------------
# Routes pour les défis quotidiens
# ----------------------------------------------------------------------------

# Page des défis quotidiens
get '/daily_challenges' do
  require_login
  DailyChallenge.generate_daily_challenges
  @challenges = DailyChallenge.where(date: Date.today)
  erb :daily_challenges
end

# ----------------------------------------------------------------------------
# Routes pour le classement hebdomadaire
# ----------------------------------------------------------------------------

# Page du classement hebdomadaire
get '/leaderboard' do
  require_login
  
  # Calculer le classement de la semaine en cours
  start_of_week = Date.today.beginning_of_week
  end_of_week = Date.today.end_of_week
  
  @weekly_readers = User.joins(:user_books)
                        .where(user_books: { status: 'read' })
                        .where('user_books.updated_at >= ? AND user_books.updated_at <= ?', start_of_week, end_of_week)
                        .group('users.id')
                        .select('users.*, COUNT(user_books.id) as books_read')
                        .order('books_read DESC')
                        .limit(20)
  
  erb :leaderboard
end

# ----------------------------------------------------------------------------
# Routes pour les niveaux utilisateur
# ----------------------------------------------------------------------------

# Page des niveaux et avantages
get '/levels' do
  require_login
  erb :user_levels
end

# ----------------------------------------------------------------------------
# Routes pour les défis entre amis
# ----------------------------------------------------------------------------

# Page des défis entre amis
get '/challenges' do
  require_login
  @sent_challenges = current_user.challenges_as_challenger.includes(:challenged).order(created_at: :desc)
  @received_challenges = current_user.challenges_as_challenged.includes(:challenger).order(created_at: :desc)
  erb :friend_challenges
end

# Créer un nouveau défi
post '/challenges' do
  require_login
  friend = User.find(params[:challenged_id])
  
  challenge = FriendChallenge.create(
    challenger: current_user,
    challenged: friend,
    title: params[:title],
    description: params[:description],
    target_books: params[:target_books].to_i,
    end_date: params[:end_date]
  )
  
  if challenge.save
    @success = "Défi envoyé à #{friend.username}!"
  else
    @error = challenge.errors.full_messages.join(', ')
  end
  
  redirect '/challenges'
end

# Accepter un défi
post '/challenges/:id/accept' do
  require_login
  challenge = FriendChallenge.find(params[:id])
  
  if challenge.challenged_id == current_user.id
    challenge.update(status: 'accepted')
    @success = "Défi accepté!"
  else
    @error = "Vous ne pouvez pas accepter ce défi"
  end
  
  redirect '/challenges'
end

# Refuser un défi
post '/challenges/:id/decline' do
  require_login
  challenge = FriendChallenge.find(params[:id])
  
  if challenge.challenged_id == current_user.id
    challenge.update(status: 'declined')
    @success = "Défi refusé"
  else
    @error = "Vous ne pouvez pas refuser ce défi"
  end
  
  redirect '/challenges'
end

# ----------------------------------------------------------------------------
# Routes pour les badges saisonniers
# ----------------------------------------------------------------------------

# Page des badges saisonniers
get '/seasonal_badges' do
  require_login
  
  current_season = get_current_season
  current_year = Time.now.year
  
  @seasonal_badges = Badge.where(is_seasonal: true, season: current_season, year: current_year)
  @user_seasonal_badges = current_user.badges.where(is_seasonal: true, season: current_season, year: current_year)
  
  erb :seasonal_badges
end

# Helper pour déterminer la saison actuelle
def get_current_season
  month = Time.now.month
  case month
  when 3..5 then 'printemps'
  when 6..8 then 'été'
  when 9..11 then 'automne'
  else 'hiver'
  end
end

# ----------------------------------------------------------------------------
# Routes pour l'intégration Goodreads
# ----------------------------------------------------------------------------

# Page d'intégration Goodreads
get '/integrations/goodreads' do
  require_login
  erb :goodreads_integration
end

# Importer depuis Goodreads (simulation)
post '/integrations/goodreads/import' do
  require_login
  
  # Simulation d'import - dans une vraie implémentation, on utiliserait l'API Goodreads
  imported_count = rand(5..15)
  
  # Créer des livres fictifs pour la démo
  imported_count.times do |i|
    Book.create(
      title: "Livre Goodreads #{i + 1}",
      author: "Auteur Importé",
      genre: ["Fiction", "Science-Fiction", "Fantasy", "Mystère", "Romance"].sample,
      publication_year: rand(2000..2024),
      page_count: rand(200..500),
      synopsis: "Livre importé depuis Goodreads via l'intégration API."
    )
  end
  
  @success = "#{imported_count} livres importés depuis Goodreads avec succès!"
  redirect '/integrations/goodreads'
end

# Exporter vers Goodreads (simulation)
post '/integrations/goodreads/export' do
  require_login
  
  # Simulation d'export
  export_count = current_user.books.count
  
  @success = "#{export_count} livres exportés vers Goodreads avec succès!"
  redirect '/integrations/goodreads'
end

# ----------------------------------------------------------------------------
# Routes pour l'intégration Audible
# ----------------------------------------------------------------------------

# Page d'intégration Audible
get '/integrations/audible' do
  require_login
  erb :audible_integration
end

# Importer depuis Audible (simulation)
post '/integrations/audible/import' do
  require_login
  
  # Simulation d'import - dans une vraie implémentation, on utiliserait l'API Audible
  imported_count = rand(3..10)
  
  # Créer des livres fictifs pour la démo
  imported_count.times do |i|
    Book.create(
      title: "Audiobook Audible #{i + 1}",
      author: "Narrateur Importé",
      genre: ["Audiobook", "Fiction", "Non-fiction", "Biographie", "Science-fiction"].sample,
      publication_year: rand(2015..2024),
      page_count: rand(150..400),
      synopsis: "Audiobook importé depuis Audible via l'intégration API."
    )
  end
  
  @success = "#{imported_count} audiobooks importés depuis Audible avec succès!"
  redirect '/integrations/audible'
end

# ----------------------------------------------------------------------------
# Routes pour l'export vers Calibre
# ----------------------------------------------------------------------------

# Exporter la bibliothèque au format Calibre
get '/library/export/calibre' do
  require_login
  
  content_type :json
  
  library = current_user.books.map do |book|
    {
      title: book.title,
      authors: [book.author],
      isbn: book.isbn,
      publication_date: book.publication_year,
      genre: book.genre,
      page_count: book.page_count,
      synopsis: book.synopsis
    }
  end
  
  library.to_json
end

# Page d'export Calibre
get '/integrations/calibre' do
  require_login
  erb :calibre_export
end

# ----------------------------------------------------------------------------
# Routes pour le chat des clubs
# ----------------------------------------------------------------------------

# Page de chat d'un club
get '/book_clubs/:id/chat' do
  require_login
  @book_club = BookClub.find(params[:id])
  @messages = @book_club.club_messages.includes(:user).order(created_at: :desc)
  erb :club_chat
end

# Envoyer un message dans le chat
post '/book_clubs/:id/chat' do
  require_login
  book_club = BookClub.find(params[:id])
  
  unless book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour envoyer des messages"
    redirect back
    return
  end
  
  message = ClubMessage.create(
    user: current_user,
    book_club: book_club,
    content: params[:content]
  )
  
  if message.save
    @success = "Message envoyé"
  else
    @error = message.errors.full_messages.join(', ')
  end
  
  redirect back
end

# ----------------------------------------------------------------------------
# Routes pour la recherche de livres en ligne (Google Books API)
# ----------------------------------------------------------------------------

# Page de recherche de livres en ligne
get '/books/search' do
  require_login
  erb :book_search
end

# Recherche de livres via Google Books API
get '/api/books/search' do
  require_login
  
  query = params[:q]
  return [].to_json unless query
  
  # Utilisation de Google Books API
  require 'net/http'
  require 'json'
  require 'uri'
  
  uri = URI("https://www.googleapis.com/books/v1/volumes?q=#{URI.encode_www_form_component(query)}&maxResults=20")
  response = Net::HTTP.get(uri)
  data = JSON.parse(response)
  
  books = []
  if data['items']
    data['items'].each do |item|
      vol = item['volumeInfo']
      books << {
        id: item['id'],
        title: vol['title'] || '',
        authors: vol['authors'] || [],
        publisher: vol['publisher'] || '',
        published_date: vol['publishedDate'] || '',
        description: vol['description'] || '',
        page_count: vol['pageCount'] || 0,
        categories: vol['categories'] || [],
        image_url: vol['imageLinks']&.[]('thumbnail') || '',
        isbn: (vol['industryIdentifiers'] || []).find { |ii| ii['type'] == 'ISBN_13' }&.[]('identifier') || ''
      }
    end
  end
  
  content_type :json
  books.to_json
end

# Ajouter un livre depuis Google Books API
post '/books/add_from_api' do
  require_login
  
  api_id = params[:api_id]
  title = params[:title]
  authors = params[:authors]
  publisher = params[:publisher]
  published_date = params[:published_date]
  description = params[:description]
  page_count = params[:page_count].to_i
  categories = params[:categories]
  image_url = params[:image_url]
  isbn = params[:isbn]
  
  # Extraire l'année de la date de publication
  year = published_date.match(/\d{4}/).to_s.to_i rescue 0
  
  # Créer le livre
  book = Book.create(
    title: title,
    author: authors.is_a?(Array) ? authors.join(', ') : authors,
    publisher: publisher,
    publication_year: year,
    page_count: page_count,
    synopsis: description,
    genre: categories.is_a?(Array) ? categories.first : categories,
    isbn: isbn,
    cover_image: image_url
  )
  
  if book.save
    @success = "Livre ajouté avec succès!"
    redirect "/books/#{book.id}"
  else
    @error = book.errors.full_messages.join(', ')
    redirect '/books/search'
  end
end

# ----------------------------------------------------------------------------
# Routes pour les succès cachés
# ----------------------------------------------------------------------------

# Liste des succès cachés
get '/achievements' do
  require_login
  @all_achievements = HiddenAchievement.all
  @user_achievements = current_user.hidden_achievements
  erb :achievements
end

# Classements par catégorie
get '/leaderboard/:category' do
  require_login
  @category = params[:category]
  
  case @category
  when 'reading'
    @users = User.joins(:user_books)
      .where(user_books: { status: 'read' })
      .group('users.id')
      .order('COUNT(user_books.id) DESC')
      .limit(10)
    @category_name = "Lecture"
    @category_icon = "📚"
  when 'quiz'
    @users = User.joins(:quiz_attempts)
      .group('users.id')
      .order('SUM(quiz_attempts.score) DESC')
      .limit(10)
    @category_name = "Quiz"
    @category_icon = "🎯"
  when 'social'
    @users = User.joins(:friendships)
      .where(friendships: { status: 'accepted' })
      .group('users.id')
      .order('COUNT(friendships.id) DESC')
      .limit(10)
    @category_name = "Social"
    @category_icon = "👥"
  when 'xp'
    @users = User.order(xp: :desc).limit(10)
    @category_name = "XP Global"
    @category_icon = "⭐"
  else
    redirect '/quiz/leaderboard'
    return
  end
  
  erb :leaderboard_category
end

# ----------------------------------------------------------------------------
# Routes pour les quiz personnalisés
# ----------------------------------------------------------------------------

# Liste des quiz personnalisés
get '/custom_quizzes' do
  require_login
  @custom_quizzes = CustomQuiz.where(is_public: true).or(CustomQuiz.where(user: current_user)).order(created_at: :desc)
  erb :custom_quizzes
end

# Créer un nouveau quiz personnalisé
get '/custom_quizzes/new' do
  require_login
  erb :custom_quiz_new
end

# Créer un quiz personnalisé
post '/custom_quizzes' do
  require_login
  custom_quiz = CustomQuiz.create(
    user: current_user,
    title: params[:title],
    description: params[:description],
    category: params[:category],
    difficulty: params[:difficulty] || 1,
    is_public: params[:is_public] == 'true'
  )
  
  if custom_quiz.save
    @success = "Quiz créé avec succès!"
    redirect "/custom_quizzes/#{custom_quiz.id}/edit"
  else
    @error = custom_quiz.errors.full_messages.join(', ')
    erb :custom_quiz_new
  end
end

# Éditer un quiz personnalisé
get '/custom_quizzes/:id/edit' do
  require_login
  @custom_quiz = CustomQuiz.find(params[:id])
  
  unless @custom_quiz.user_id == current_user.id
    @error = "Vous n'avez pas le droit de modifier ce quiz."
    redirect '/custom_quizzes'
    return
  end
  
  erb :custom_quiz_edit
end

# Ajouter une question à un quiz personnalisé
post '/custom_quizzes/:id/questions' do
  require_login
  custom_quiz = CustomQuiz.find(params[:id])
  
  unless custom_quiz.user_id == current_user.id
    @error = "Vous n'avez pas le droit de modifier ce quiz."
    redirect '/custom_quizzes'
    return
  end
  
  question = CustomQuizQuestion.create(
    custom_quiz: custom_quiz,
    question: params[:question],
    option_a: params[:option_a],
    option_b: params[:option_b],
    option_c: params[:option_c],
    option_d: params[:option_d],
    correct_answer: params[:correct_answer]
  )
  
  if question.save
    @success = "Question ajoutée avec succès!"
  else
    @error = question.errors.full_messages.join(', ')
  end
  
  redirect "/custom_quizzes/#{custom_quiz.id}/edit"
end

# ----------------------------------------------------------------------------
# Routes pour l'intégration Google Books API
# ----------------------------------------------------------------------------

# Recherche de livres via Google Books API
get '/books/search' do
  require_login
  @query = params[:q]
  @books = []
  
  if @query && !@query.empty?
    begin
      require 'faraday'
      conn = Faraday.new(url: 'https://www.googleapis.com/books/v1/volumes')
      response = conn.get('', { q: @query, maxResults: 10 })
      
      if response.success?
        data = JSON.parse(response.body)
        if data['items']
          @books = data['items'].map do |item|
            volume_info = item['volumeInfo']
            {
              id: item['id'],
              title: volume_info['title'] || 'Titre inconnu',
              author: volume_info['authors']&.join(', ') || 'Auteur inconnu',
              genre: volume_info['categories']&.join(', ') || 'Genre inconnu',
              publication_year: volume_info['publishedDate']&.split('-')&.first,
              synopsis: volume_info['description'] || 'Pas de description disponible',
              cover_url: volume_info['imageLinks']&.[]('thumbnail')
            }
          end
        end
      end
    rescue => e
      @error = "Erreur lors de la recherche: #{e.message}"
    end
  end
  
  erb :books_search
end

# ----------------------------------------------------------------------------
# Routes pour la comparaison de livres
# ----------------------------------------------------------------------------

# Comparer deux livres
get '/books/compare' do
  require_login
  @book1 = Book.find_by(id: params[:book1_id])
  @book2 = Book.find_by(id: params[:book2_id])
  
  unless @book1 && @book2
    @error = "Veuillez sélectionner deux livres à comparer."
    redirect '/books'
    return
  end
  
  erb :books_compare
end

# ----------------------------------------------------------------------------
# Routes pour les statistiques de lecture
# ----------------------------------------------------------------------------

# Statistiques de lecture de l'utilisateur
get '/reading_stats' do
  require_login
  @books_read = current_user.user_books.where(status: 'read').includes(:book)
  @books_by_genre = @books_read.joins(:book).group('books.genre').count
  @books_by_year = @books_read.joins(:book).group('books.publication_year').count
  @total_pages = @books_read.sum { |ub| ub.book.page_count || 0 }
  @average_rating = @books_read.average(:average_rating)&.round(2) || 0
  
  # Statistiques supplémentaires
  @total_books_read = @books_read.count
  @average_pages_per_book = @total_books_read > 0 ? (@total_pages / @total_books_read).round : 0
  @favorite_genre = @books_by_genre.max_by { |_, count| count }&.first || "N/A"
  @reading_streak = calculate_reading_streak(current_user)
  
  erb :reading_stats
end

# Helper pour calculer le streak de lecture
def calculate_reading_streak(user)
  # Récupérer les dates de lecture
  read_dates = user.user_books.where(status: 'read')
                     .order(updated_at: :desc)
                     .pluck(:updated_at)
                     .map { |date| date.to_date }
                     .uniq
  
  return 0 if read_dates.empty?
  
  streak = 0
  current_date = Date.today
  
  read_dates.each do |date|
    if date == current_date
      streak += 1
      current_date -= 1.day
    elsif date == current_date - 1.day
      streak += 1
      current_date -= 1.day
    else
      break
    end
  end
  
  streak
end

# ----------------------------------------------------------------------------
# Routes pour l'import/export de bibliothèque
# ----------------------------------------------------------------------------

# Exporter la bibliothèque de l'utilisateur
get '/library/export' do
  require_login
  content_type :json
  
  library = current_user.books.map do |book|
    {
      title: book.title,
      author: book.author,
      genre: book.genre,
      publication_year: book.publication_year,
      synopsis: book.synopsis,
      rating: current_user.user_books.find_by(book: book)&.rating,
      status: current_user.user_books.find_by(book: book)&.status
    }
  end
  
  library.to_json
end

# Importer une bibliothèque
post '/library/import' do
  require_login
  
  begin
    library_data = JSON.parse(params[:library_data])
    imported_count = 0
    
    library_data.each do |book_data|
      book = Book.find_or_create_by(
        title: book_data['title'],
        author: book_data['author']
      ) do |b|
        b.genre = book_data['genre']
        b.publication_year = book_data['publication_year']
        b.synopsis = book_data['synopsis']
      end
      
      user_book = UserBook.find_or_create_by(
        user: current_user,
        book: book
      ) do |ub|
        ub.rating = book_data['rating']
        ub.status = book_data['status'] || 'to_read'
      end
      
      imported_count += 1 if user_book.save
    end
    
    @success = "#{imported_count} livre(s) importé(s) avec succès!"
  rescue => e
    @error = "Erreur lors de l'import: #{e.message}"
  end
  
  redirect '/dashboard'
end

# ----------------------------------------------------------------------------
# Routes pour le partage de citations
# ----------------------------------------------------------------------------

# Partager une citation
get '/books/:id/quote' do
  require_login
  @book = Book.find(params[:id])
  erb :book_quote
end

# ----------------------------------------------------------------------------
# Routes pour l'intégration Goodreads API
# ----------------------------------------------------------------------------

# Recherche via Goodreads API
get '/books/search/goodreads' do
  require_login
  erb :books_search_goodreads
end

# Recherche Goodreads
post '/books/search/goodreads' do
  require_login
  query = params[:query]
  
  begin
    # Goodreads API nécessite une clé API
    # Pour cet exemple, nous utilisons une simulation
    # En production, utilisez une vraie clé API Goodreads
    @results = []
    
    # Simulation de résultats (remplacer par vrai appel API)
    @results << {
      title: "#{query} - Livre 1",
      author: "Auteur Inconnu",
      year: 2020,
      description: "Description du livre..."
    }
    
    erb :books_search_goodreads_results
  rescue => e
    @error = "Erreur lors de la recherche: #{e.message}"
    erb :books_search_goodreads
  end
end

# ----------------------------------------------------------------------------
# Routes pour le mode de lecture simplifié
# ----------------------------------------------------------------------------

# Mode de lecture simplifié pour un livre
get '/books/:id/read' do
  require_login
  @book = Book.find(params[:id])
  erb :book_read
end

# ----------------------------------------------------------------------------
# Routes pour les thèmes personnalisables
# ----------------------------------------------------------------------------

# Page de sélection de thème
get '/settings/theme' do
  require_login
  erb :theme_settings
end

# Sauvegarder le thème préféré
post '/settings/theme' do
  require_login
  theme = params[:theme]
  
  # Sauvegarder dans localStorage via JavaScript
  # Pour persistance côté serveur, on pourrait ajouter une colonne theme_preference au modèle User
  @success = "Thème sélectionné!"
  erb :theme_settings
end

# ----------------------------------------------------------------------------
# Routes pour les saisons compétitions mensuelles
# ----------------------------------------------------------------------------

# Classement de la saison actuelle
get '/competition/season' do
  require_login
  @current_month = Date.today.strftime('%B %Y')
  @top_users = User.order(xp: :desc).limit(10)
  @user_rank = current_user.xp > 0 ? User.where('xp > ?', current_user.xp).count + 1 : nil
  erb :competition_season
end

# ----------------------------------------------------------------------------
# Routes pour l'intégration Google Calendar
# ----------------------------------------------------------------------------

# Ajouter un événement de club à Google Calendar
get '/club_events/:id/add_to_calendar' do
  require_login
  event = ClubEvent.find(params[:id])
  
  # Générer un lien Google Calendar
  start_time = event.event_date.strftime('%Y%m%dT%H%M%S')
  end_time = (event.event_date + 2.hours).strftime('%Y%m%dT%H%M%S')
  
  calendar_url = "https://calendar.google.com/calendar/render?action=TEMPLATE&text=#{CGI.escape(event.title)}&dates=#{start_time}/#{end_time}&details=#{CGI.escape(event.description || '')}&location=#{CGI.escape(event.location || '')}"
  
  redirect calendar_url
end

# ----------------------------------------------------------------------------
# Routes pour l'internationalisation
# ----------------------------------------------------------------------------

# Changer la langue
get '/lang/en' do
  session[:lang] = 'en'
  redirect back
end

get '/lang/fr' do
  session[:lang] = 'fr'
  redirect back
end

get '/lang/es' do
  session[:lang] = 'es'
  redirect back
end

get '/lang/de' do
  session[:lang] = 'de'
  redirect back
end

# ----------------------------------------------------------------------------
# Helpers pour le cache
# ----------------------------------------------------------------------------

helpers do
  # Méthode de cache simple avec expiration
  def cache_get(key, ttl = 300)
    cached = session["cache_#{key}"]
    if cached && cached[:expires_at] > Time.now
      cached[:data]
    else
      nil
    end
  end
  
  def cache_set(key, data, ttl = 300)
    session["cache_#{key}"] = {
      data: data,
      expires_at: Time.now + ttl
    }
  end
  
  def cache_clear(key)
    session.delete("cache_#{key}")
  end
end

# ----------------------------------------------------------------------------
# Routes pour les notifications en temps réel (SSE)
# ----------------------------------------------------------------------------

# Endpoint SSE pour les notifications
get '/notifications/stream' do
  require_login
  content_type 'text/event-stream'
  
  stream do |out|
    # Envoyer un message de connexion
    out << "data: {\"type\": \"connected\", \"message\": \"Connecté aux notifications\"}\n\n"
    
    # Simuler des notifications (en production, utiliser un vrai système de pub/sub)
    loop do
      sleep 30  # Vérifier toutes les 30 secondes
      
      # Vérifier les nouveaux messages
      new_messages = Message.where(recipient_id: current_user.id, read: false).count
      if new_messages > 0
        out << "data: {\"type\": \"message\", \"count\": #{new_messages}, \"message\": \"Vous avez #{new_messages} nouveau(x) message(s)\"}\n\n"
      end
      
      # Vérifier les nouvelles invitations de clubs
      # (simulé pour l'exemple)
    end
  end
end

# ----------------------------------------------------------------------------
# Routes pour les événements de clubs
# ----------------------------------------------------------------------------

# Créer un événement pour un club
get '/book_clubs/:id/events/new' do
  require_login
  @book_club = BookClub.find(params[:id])
  erb :club_event_new
end

# Créer un événement
post '/book_clubs/:id/events' do
  require_login
  book_club = BookClub.find(params[:id])
  
  event = ClubEvent.create(
    book_club: book_club,
    title: params[:title],
    description: params[:description],
    event_date: params[:event_date],
    location: params[:location],
    max_participants: params[:max_participants]
  )
  
  if event.save
    @success = "Événement créé avec succès!"
    redirect "/book_clubs/#{book_club.id}"
  else
    @error = event.errors.full_messages.join(', ')
    erb :club_event_new
  end
end

# Participer à un événement
post '/club_events/:id/participate' do
  require_login
  event = ClubEvent.find(params[:id])
  
  if event.max_participants && event.participants.count >= event.max_participants
    @error = "Cet événement est complet!"
    redirect back
    return
  end
  
  ClubEventParticipant.create(
    club_event: event,
    user: current_user
  )
  
  @success = "Vous êtes inscrit à l'événement!"
  redirect back
end

# Annuler sa participation
post '/club_events/:id/leave' do
  require_login
  event = ClubEvent.find(params[:id])
  participant = ClubEventParticipant.find_by(club_event: event, user: current_user)
  
  if participant
    participant.destroy
    @success = "Vous avez annulé votre participation."
  else
    @error = "Vous n'étiez pas inscrit à cet événement."
  end
  
  redirect back
end

# ----------------------------------------------------------------------------
# Routes pour l'authentification OAuth
# ----------------------------------------------------------------------------

# Redirection vers Google OAuth
get '/auth/google' do
  redirect to('/auth/google_oauth2')
end

# Route Google OAuth (manuelle pour OmniAuth avec Sinatra)
get '/auth/google_oauth2' do
  # Rediriger vers l'URL d'autorisation Google
  client_id = ENV['GOOGLE_CLIENT_ID'] || 'votre_google_client_id'
  redirect_uri = "#{request.base_url}/auth/google_oauth2/callback"
  scope = 'email profile'
  
  auth_url = "https://accounts.google.com/o/oauth2/v2/auth?client_id=#{client_id}&redirect_uri=#{redirect_uri}&scope=#{scope}&response_type=code"
  redirect auth_url
end

# Callback Google OAuth
get '/auth/google_oauth2/callback' do
  # Traiter le callback OAuth
  if params[:code]
    # Échanger le code contre un token
    client_id = ENV['GOOGLE_CLIENT_ID'] || 'votre_google_client_id'
    client_secret = ENV['GOOGLE_CLIENT_SECRET'] || 'votre_google_client_secret'
    redirect_uri = "#{request.base_url}/auth/google_oauth2/callback"
    
    response = Faraday.post('https://oauth2.googleapis.com/token') do |req|
      req.params = {
        code: params[:code],
        client_id: client_id,
        client_secret: client_secret,
        redirect_uri: redirect_uri,
        grant_type: 'authorization_code'
      }
    end
    
    if response.success?
      token_data = JSON.parse(response.body)
      access_token = token_data['access_token']
      
      # Récupérer les informations utilisateur
      user_response = Faraday.get('https://www.googleapis.com/oauth2/v2/userinfo') do |req|
        req.headers['Authorization'] = "Bearer #{access_token}"
      end
      
      if user_response.success?
        user_info = JSON.parse(user_response.body)
        
        user = User.find_by(email: user_info['email'])
        
        if user
          session[:user_id] = user.id
          log_activity(user, 'oauth_login', 'Google OAuth login')
          redirect '/dashboard'
        else
          # Créer un nouvel utilisateur
          user = User.create(
            email: user_info['email'],
            username: user_info['name']&.gsub(' ', '_') || "user_#{Time.now.to_i}",
            password: SecureRandom.hex(16),
            email_confirmed: true
          )
          
          if user.save
            session[:user_id] = user.id
            log_activity(user, 'oauth_register', 'Google OAuth registration')
            redirect '/dashboard'
          else
            flash[:error] = "Erreur lors de la création du compte"
            redirect '/login'
          end
        end
      else
        flash[:error] = "Erreur lors de la récupération des informations utilisateur"
        redirect '/login'
      end
    else
      flash[:error] = "Erreur lors de l'échange du token"
      redirect '/login'
    end
  else
    flash[:error] = "Code d'autorisation manquant"
    redirect '/login'
  end
end

# Redirection vers Facebook OAuth
get '/auth/facebook' do
  redirect to('/auth/facebook_oauth2')
end

# Route Facebook OAuth (manuelle pour OmniAuth avec Sinatra)
get '/auth/facebook_oauth2' do
  # Rediriger vers l'URL d'autorisation Facebook
  app_id = ENV['FACEBOOK_APP_ID']
  redirect_uri = "#{request.base_url}/auth/facebook_oauth2/callback"
  scope = 'email'
  
  if app_id
    auth_url = "https://www.facebook.com/v18.0/dialog/oauth?client_id=#{app_id}&redirect_uri=#{redirect_uri}&scope=#{scope}&response_type=code"
    redirect auth_url
  else
    flash[:error] = "Facebook OAuth n'est pas configuré. Veuillez définir FACEBOOK_APP_ID dans .env"
    redirect '/login'
  end
end

# Callback Facebook OAuth
get '/auth/facebook_oauth2/callback' do
  # Traiter le callback OAuth
  if params[:code]
    # Échanger le code contre un token
    app_id = ENV['FACEBOOK_APP_ID']
    app_secret = ENV['FACEBOOK_APP_SECRET']
    redirect_uri = "#{request.base_url}/auth/facebook_oauth2/callback"
    
    if app_id && app_secret
      response = Faraday.post('https://graph.facebook.com/v18.0/oauth/access_token') do |req|
        req.params = {
          client_id: app_id,
          client_secret: app_secret,
          redirect_uri: redirect_uri,
          code: params[:code]
        }
      end
      
      if response.success?
        token_data = JSON.parse(response.body)
        access_token = token_data['access_token']
        
        # Récupérer les informations utilisateur
        user_response = Faraday.get('https://graph.facebook.com/v18.0/me?fields=email,name') do |req|
          req.params = {
            access_token: access_token
          }
        end
        
        if user_response.success?
          user_info = JSON.parse(user_response.body)
          
          user = User.find_by(email: user_info['email'])
          
          if user
            session[:user_id] = user.id
            log_activity(user, 'oauth_login', 'Facebook OAuth login')
            redirect '/dashboard'
          else
            # Créer un nouvel utilisateur
            user = User.create(
              email: user_info['email'],
              username: user_info['name']&.gsub(' ', '_') || "user_#{Time.now.to_i}",
              password: SecureRandom.hex(16),
              email_confirmed: true
            )
            
            if user.save
              session[:user_id] = user.id
              log_activity(user, 'oauth_register', 'Facebook OAuth registration')
              redirect '/dashboard'
            else
              flash[:error] = "Erreur lors de la création du compte"
              redirect '/login'
            end
          end
        else
          flash[:error] = "Erreur lors de la récupération des informations utilisateur"
          redirect '/login'
        end
      else
        flash[:error] = "Erreur lors de l'échange du token"
        redirect '/login'
      end
    else
      flash[:error] = "Facebook OAuth n'est pas configuré"
      redirect '/login'
    end
  else
    flash[:error] = "Code d'autorisation manquant"
    redirect '/login'
  end
end

# Échec OAuth
get '/auth/failure' do
  flash[:error] = "Échec de l'authentification OAuth"
  redirect '/login'
end

# ----------------------------------------------------------------------------
# Routes pour les discussions par genre
# ----------------------------------------------------------------------------

# Liste des discussions par genre
get '/genre_discussions' do
  require_login
  @genre_discussions = GenreDiscussion.includes(:creator, :genre_discussion_messages).order(created_at: :desc)
  erb :genre_discussions
end

# Créer une nouvelle discussion par genre
get '/genre_discussions/new' do
  require_login
  erb :genre_discussion_new
end

# Créer une discussion par genre
post '/genre_discussions' do
  require_login
  discussion = GenreDiscussion.create(
    genre: params[:genre],
    name: params[:name],
    description: params[:description],
    creator: current_user
  )
  
  if discussion.save
    @success = "Discussion créée avec succès!"
    redirect "/genre_discussions/#{discussion.id}"
  else
    @error = discussion.errors.full_messages.join(', ')
    erb :genre_discussion_new
  end
end

# Voir une discussion par genre
get '/genre_discussions/:id' do
  require_login
  @discussion = GenreDiscussion.find(params[:id])
  @messages = @discussion.genre_discussion_messages.order(created_at: :asc)
  erb :genre_discussion_show
end

# Ajouter un message à une discussion
post '/genre_discussions/:id/messages' do
  require_login
  discussion = GenreDiscussion.find(params[:id])
  
  message = GenreDiscussionMessage.create(
    genre_discussion: discussion,
    user: current_user,
    content: params[:content]
  )
  
  if message.save
    @success = "Message envoyé!"
  else
    @error = message.errors.full_messages.join(', ')
  end
  
  redirect "/genre_discussions/#{discussion.id}"
end

# ----------------------------------------------------------------------------
# Routes pour le mode survie des quiz
# ----------------------------------------------------------------------------

# Mode survie des quiz
get '/quiz/survival' do
  require_login
  @question = Question.order('RANDOM()').first
  
  if @question
    erb :quiz_survival
  else
    @error = "Aucune question disponible."
    erb :quiz
  end
end

# Soumission réponse mode survie
post '/quiz/survival' do
  require_login
  question = Question.find(params[:question_id])
  
  if params[:answer] == question.correct_answer
    @success = "Bonne réponse! Continuez!"
    @question = Question.where.not(id: question.id).order('RANDOM()').first
    @streak = (session[:survival_streak] || 0) + 1
    session[:survival_streak] = @streak
    
    if @streak % 5 == 0
      current_user.add_xp(10)
    end
  else
    @error = "Mauvaise réponse! Game Over."
    @final_streak = session[:survival_streak] || 0
    session[:survival_streak] = 0
    current_user.add_xp(@final_streak)
    erb :quiz_survival_gameover
    return
  end
  
  erb :quiz_survival
end

# Réinitialiser mode survie
get '/quiz/survival/reset' do
  require_login
  session[:survival_streak] = 0
  redirect '/quiz/survival'
end

# ----------------------------------------------------------------------------
# Routes pour les quiz quotidiens
# ----------------------------------------------------------------------------

# Quiz quotidien
get '/quiz/daily' do
  require_login
  
  # Vérifier si l'utilisateur a déjà fait le quiz aujourd'hui
  today = Date.today
  @daily_attempt = current_user.quiz_attempts.where('DATE(created_at) = ?', today).first
  
  if @daily_attempt
    @already_completed = true
    @score = @daily_attempt.score
  else
    @already_completed = false
    @question = Question.order('RANDOM()').first
  end
  
  erb :quiz_daily
end

# Quiz par catégorie
get '/quiz/category/:category' do
  require_login
  @category = params[:category]
  @question = Question.where(genre: @category).order('RANDOM()').first
  
  if @question
    erb :quiz_category
  else
    @error = "Aucune question disponible pour cette catégorie."
    erb :quiz
  end
end

# Soumission quiz par catégorie
post '/quiz/category/:category' do
  require_login
  @category = params[:category]
  question = Question.find(params[:question_id])
  
  if params[:answer] == question.correct_answer
    @success = "Bonne réponse! +5 XP"
    current_user.add_xp(5)
    @question = Question.where(genre: @category).where.not(id: question.id).order('RANDOM()').first
  else
    @error = "Mauvaise réponse!"
  end
  
  erb :quiz_category
end

# Soumission quiz quotidien
post '/quiz/daily' do
  require_login
  
  # Vérifier si l'utilisateur a déjà fait le quiz aujourd'hui
  today = Date.today
  existing_attempt = current_user.quiz_attempts.where('DATE(created_at) = ?', today).first
  
  if existing_attempt
    @error = "Vous avez déjà complété le quiz quotidien aujourd'hui!"
    redirect '/quiz/daily'
    return
  end
  
  question = Question.find(params[:question_id])
  score = params[:answer] == question.correct_answer ? 10 : 0
  
  QuizAttempt.create(
    user: current_user,
    question: question,
    score: score
  )
  
  if score > 0
    current_user.add_xp(20)
    @success = "Bonne réponse! +20 XP"
  else
    @error = "Mauvaise réponse. Réessayez demain!"
  end
  
  redirect '/quiz/daily'
end

# ----------------------------------------------------------------------------
# Routes pour les clubs de lecture
# ----------------------------------------------------------------------------

# Affiche la liste de tous les clubs de lecture
get '/book_clubs' do
  @book_clubs = BookClub.includes(:memberships, :creator).all
  erb :book_clubs_index
end

# Affiche les détails d'un club de lecture spécifique
get '/book_clubs/:id' do
  @book_club = BookClub.find(params[:id])
  # Récupère les membres du club avec leurs informations utilisateur
  @members = @book_club.memberships.includes(:user)
  # Récupère les lectures (livres) du club avec leurs informations
  @readings = @book_club.readings.includes(:book)
  erb :book_clubs_show
end

# Crée un nouveau club de lecture
post '/book_clubs' do
  require_login
  # Crée le club avec les données du formulaire
  book_club = BookClub.create(
    name: params[:name],
    description: params[:description],
    creator: current_user
  )
  # Le créateur devient automatiquement admin du club
  book_club.memberships.create(user: current_user, role: 'admin')
  # Redirige vers la page du nouveau club
  redirect "/book_clubs/#{book_club.id}"
end

# Permet à un utilisateur de rejoindre un club existant
post '/book_clubs/:id/join' do
  require_login
  book_club = BookClub.find(params[:id])
  # Vérifie si l'utilisateur n'est pas déjà membre
  unless book_club.memberships.exists?(user: current_user)
    # Ajoute l'utilisateur comme membre simple
    book_club.memberships.create(user: current_user, role: 'member')
  end
  # Redirige vers la page du club
  redirect "/book_clubs/#{book_club.id}"
end

# ----------------------------------------------------------------------------
# Routes pour le quiz de culture littéraire
# ----------------------------------------------------------------------------

# Affiche une question de quiz aléatoire avec sélection de difficulté et genre
get '/quiz' do
  require_login
  
  # Sélectionner le niveau de difficulté
  @difficulty = params[:difficulty] || 'beginner'
  
  # Sélectionner le genre (optionnel)
  @genre = params[:genre]
  
  # Construire la requête de base pour les citations
  quotes_query = Quote.joins(:book)
  
  # Filtrer par genre si spécifié
  if @genre && !@genre.empty?
    quotes_query = quotes_query.where(books: { genre: @genre })
  end
  
  # Sélectionne les citations selon la difficulté
  case @difficulty
  when 'beginner'
    # Citations de livres populaires (plus de votes positifs)
    @quote = quotes_query.joins(:book => :user_books)
      .where(user_books: { rating: 4..5 })
      .order('RANDOM()')
      .first || quotes_query.order('RANDOM()').first
  when 'intermediate'
    # Citations aléatoires
    @quote = quotes_query.order('RANDOM()').first
  when 'expert'
    # Citations de livres moins populaires (plus difficile)
    @quote = quotes_query.joins(:book => :user_books)
      .where(user_books: { rating: 1..3 })
      .order('RANDOM()')
      .first || quotes_query.order('RANDOM()').first
  else
    @quote = quotes_query.order('RANDOM()').first
  end
  
  unless @quote
    @error = "Aucune citation disponible pour ce genre et cette difficulté."
    redirect '/dashboard'
    return
  end
  
  # Récupère le livre correct associé à cette citation
  @correct_book = @quote.book
  # Sélectionne 3 livres au hasard comme distracteurs (mauvaises réponses)
  # Filtrer par le même genre si spécifié
  if @genre && !@genre.empty?
    @distractors = Book.where.not(id: @correct_book.id)
      .where(genre: @genre)
      .order('RANDOM()')
      .limit(3)
  else
    @distractors = Book.where.not(id: @correct_book.id).order('RANDOM()').limit(3)
  end
  
  # Si pas assez de distracteurs, prendre n'importe quels livres
  if @distractors.count < 3
    additional_distractors = Book.where.not(id: @correct_book.id)
      .where.not(id: @distractors.pluck(:id))
      .order('RANDOM()')
      .limit(3 - @distractors.count)
    @distractors = @distractors + additional_distractors
  end
  
  # Mélange les options (bonne réponse + distracteurs)
  @options = (@distractors + [@correct_book]).shuffle
  
  # Calculer le score total de l'utilisateur
  @total_score = current_user.quiz_attempts.sum(:score)
  @total_attempts = current_user.quiz_attempts.count
  
  # Récupérer tous les genres disponibles
  @genres = Book.distinct.pluck(:genre).compact.sort
  
  erb :quiz
end

# Traite la réponse de l'utilisateur au quiz
post '/quiz/answer' do
  require_login
  # Récupère la citation et le livre sélectionné par l'utilisateur
  quote = Quote.find(params[:quote_id])
  selected_book = Book.find(params[:book_id])
  # Vérifie si la réponse est correcte
  is_correct = selected_book.id == quote.book.id
  
  # Enregistre la tentative de quiz
  attempt = QuizAttempt.create(
    user: current_user,
    score: is_correct ? 1 : 0,  # 1 point si correct, 0 sinon
    total_questions: 1
  )
  
  # Donner de l'XP si la réponse est correcte
  if is_correct
    current_user.add_xp(10)  # 10 XP pour une bonne réponse
  end
  
  # Vérifie si l'utilisateur a débloqué de nouveaux badges
  BadgeService.check_badges(current_user)
  
  # Redirige avec un paramètre indiquant si la réponse était correcte
  if is_correct
    redirect '/quiz?correct=true'
  else
    redirect '/quiz?correct=false'
  end
end

# Classement global (leaderboard)
get '/quiz/leaderboard' do
  require_login
  
  # Récupérer le classement global par score total
  @leaderboard = User.joins(:quiz_attempts)
    .group('users.id')
    .select('users.*, SUM(quiz_attempts.score) as total_score, COUNT(quiz_attempts.id) as total_attempts')
    .order('total_score DESC, total_attempts ASC')
    .limit(50)
  
  # Trouver le rang de l'utilisateur actuel
  user_rank = User.joins(:quiz_attempts)
    .group('users.id')
    .select('users.*, SUM(quiz_attempts.score) as total_score, COUNT(quiz_attempts.id) as total_attempts')
    .order('total_score DESC, total_attempts ASC')
    .to_a
    .index { |u| u.id == current_user.id }
  
  @user_rank = user_rank ? user_rank + 1 : nil
  
  erb :quiz_leaderboard
end

# ----------------------------------------------------------------------------
# Routes pour le système d'amis
# ----------------------------------------------------------------------------

# Liste des amis et demandes d'amitié
get '/friends' do
  require_login
  
  @friends = current_user.friends.where(friendships: { status: 'accepted' })
  @pending_requests = current_user.received_friendships.where(status: 'pending')
  @sent_requests = current_user.friendships.where(status: 'pending')
  
  erb :friends
end

# Envoyer une demande d'amitié
post '/friends/request' do
  require_login
  
  friend = User.find(params[:friend_id])
  
  # Vérifier qu'une demande n'existe pas déjà
  existing = Friendship.find_by(user: current_user, friend: friend)
  if existing
    @error = "Une demande d'amitié existe déjà."
  else
    Friendship.create(user: current_user, friend: friend, status: 'pending')
    @success = "Demande d'amitié envoyée!"
  end
  
  redirect '/friends'
end

# Accepter une demande d'amitié
post '/friends/:id/accept' do
  require_login
  
  friendship = Friendship.find(params[:id])
  
  # Vérifier que l'utilisateur est bien le destinataire
  unless friendship.friend_id == current_user.id
    @error = "Action non autorisée."
    redirect '/friends'
    return
  end
  
  friendship.update(status: 'accepted')
  
  # Créer une relation inverse pour que l'amitié soit bidirectionnelle
  Friendship.create(user: friendship.friend, friend: friendship.user, status: 'accepted')
  
  @success = "Ami ajouté!"
  redirect '/friends'
end

# Rejeter une demande d'amitié
post '/friends/:id/reject' do
  require_login
  
  friendship = Friendship.find(params[:id])
  
  # Vérifier que l'utilisateur est bien le destinataire
  unless friendship.friend_id == current_user.id
    @error = "Action non autorisée."
    redirect '/friends'
    return
  end
  
  friendship.update(status: 'rejected')
  
  @success = "Demande rejetée."
  redirect '/friends'
end

# Supprimer un ami
post '/friends/:id/remove' do
  require_login
  
  friendship = Friendship.find(params[:id])
  
  # Vérifier que l'utilisateur fait partie de la relation
  unless friendship.user_id == current_user.id || friendship.friend_id == current_user.id
    @error = "Action non autorisée."
    redirect '/friends'
    return
  end
  
  # Supprimer les deux relations (bidirectionnelle)
  Friendship.where(user: friendship.user, friend: friendship.friend).destroy_all
  Friendship.where(user: friendship.friend, friend: friendship.user).destroy_all
  
  @success = "Ami supprimé."
  redirect '/friends'
end

# ----------------------------------------------------------------------------
# Route pour les recommandations personnalisées
# ----------------------------------------------------------------------------
get '/recommendations' do
  require_login
  
  # Utiliser le service de recommandations IA
  require_relative 'app/services/recommendation_service'
  recommendation_service = RecommendationService.new(current_user)
  @recommendations = recommendation_service.generate_recommendations(10)
  
  erb :recommendations
end

# ----------------------------------------------------------------------------
# Route pour afficher tous les badges disponibles
# ----------------------------------------------------------------------------
get '/badges' do
  @badges = Badge.includes(:user_badges).all
  erb :badges
end

# ----------------------------------------------------------------------------
# API Routes pour la recherche en temps réel
# ----------------------------------------------------------------------------

# API de recherche de livres (JSON)
get '/api/search/books' do
  content_type :json
  query = params[:q].to_s.strip
  
  if query.length < 2
    return [].to_json
  end
  
  results = Book.where(
    'title LIKE ? OR author LIKE ? OR genre LIKE ?',
    "%#{query}%", "%#{query}%", "%#{query}%"
  ).limit(10)
  
  results.map { |book| 
    { id: book.id, title: book.title, author: book.author, genre: book.genre }
  }.to_json
end

# API de recherche de clubs (JSON)
get '/api/search/clubs' do
  content_type :json
  query = params[:q].to_s.strip
  
  if query.length < 2
    return [].to_json
  end
  
  results = BookClub.where(
    'name LIKE ? OR description LIKE ?',
    "%#{query}%", "%#{query}%"
  ).limit(10)
  
  results.map { |club| 
    { id: club.id, name: club.name, description: club.description[0..100] + '...' }
  }.to_json
end

# ----------------------------------------------------------------------------
# Routes pour les suggestions de livres aux clubs
# ----------------------------------------------------------------------------

# Afficher les suggestions d'un club
get '/book_clubs/:id/suggestions' do
  require_login
  @book_club = BookClub.find(params[:id])
  
  # Vérifier que l'utilisateur est membre du club
  unless @book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour voir les suggestions."
    redirect "/book_clubs/#{@book_club.id}"
    return
  end
  
  @suggestions = @book_club.book_suggestions.includes(:book, :user, :suggestion_votes)
  erb :book_suggestions
end

# Créer une nouvelle suggestion
post '/book_clubs/:id/suggestions' do
  require_login
  @book_club = BookClub.find(params[:id])
  
  # Vérifier que l'utilisateur est membre du club
  unless @book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour suggérer un livre."
    redirect "/book_clubs/#{@book_club.id}"
    return
  end
  
  book = Book.find(params[:book_id])
  
  suggestion = BookSuggestion.create(
    book: book,
    book_club: @book_club,
    user: current_user,
    reason: params[:reason],
    status: 'pending'
  )
  
  @success = "Votre suggestion a été ajoutée avec succès!"
  redirect "/book_clubs/#{@book_club.id}/suggestions"
end

# Voter pour une suggestion
post '/suggestions/:id/vote' do
  require_login
  suggestion = BookSuggestion.find(params[:id])
  
  # Vérifier que l'utilisateur est membre du club
  unless suggestion.book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour voter."
    redirect "/book_clubs/#{suggestion.book_club.id}/suggestions"
    return
  end
  
  # Créer ou mettre à jour le vote
  vote = SuggestionVote.find_or_initialize_by(
    book_suggestion: suggestion,
    user: current_user
  )
  vote.vote_type = params[:vote_type] || 'up'
  vote.save
  
  @success = "Votre vote a été enregistré!"
  redirect "/book_clubs/#{suggestion.book_club.id}/suggestions"
end

# Accepter une suggestion (admin uniquement)
post '/suggestions/:id/accept' do
  require_login
  suggestion = BookSuggestion.find(params[:id])
  
  # Vérifier que l'utilisateur est admin du club
  membership = suggestion.book_club.memberships.find_by(user: current_user)
  unless membership && membership.role == 'admin'
    @error = "Seuls les administrateurs peuvent accepter les suggestions."
    redirect "/book_clubs/#{suggestion.book_club.id}/suggestions"
    return
  end
  
  suggestion.update(status: 'accepted')
  
  # Créer une lecture pour le livre accepté
  Reading.create(
    book: suggestion.book,
    book_club: suggestion.book_club,
    status: 'planned'
  )
  
  @success = "La suggestion a été acceptée et le livre ajouté au club!"
  redirect "/book_clubs/#{suggestion.book_club.id}/suggestions"
end

# Page de vote pour choisir le prochain livre
get '/book_clubs/:id/vote' do
  require_login
  @book_club = BookClub.find(params[:id])
  
  # Vérifier que l'utilisateur est membre du club
  unless @book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour voter."
    redirect "/book_clubs/#{@book_club.id}"
    return
  end
  
  # Récupérer les suggestions en attente
  @suggestions = @book_club.book_suggestions.where(status: 'pending').includes(:book, :user, :suggestion_votes)
  
  # Trier par nombre de votes positifs
  @suggestions = @suggestions.sort_by { |s| s.suggestion_votes.where(vote_type: 'up').count }.reverse
  
  erb :book_club_vote
end

# Calendrier de lecture du club
get '/book_clubs/:id/calendar' do
  require_login
  @book_club = BookClub.find(params[:id])
  
  # Vérifier que l'utilisateur est membre du club
  unless @book_club.members.include?(current_user)
    @error = "Vous devez être membre de ce club pour voir le calendrier."
    redirect "/book_clubs/#{@book_club.id}"
    return
  end
  
  # Récupérer toutes les lectures du club
  @readings = @book_club.readings.includes(:book).order(:start_date)
  
  # Filtrer par mois si spécifié
  if params[:month] && params[:year]
    @month = params[:month].to_i
    @year = params[:year].to_i
  else
    @month = Time.now.month
    @year = Time.now.year
  end
  
  # Filtrer les lectures pour le mois sélectionné
  @month_readings = @readings.select do |reading|
    reading.start_date && (
      (reading.start_date.month == @month && reading.start_date.year == @year) ||
      (reading.end_date && reading.end_date.month == @month && reading.end_date.year == @year) ||
      (reading.start_date <= Date.new(@year, @month, -1) && (!reading.end_date || reading.end_date >= Date.new(@year, @month, 1)))
    )
  end
  
  erb :book_club_calendar
end

# ============================================================================
# Routes pour le système de logging intelligent
# ============================================================================

# Interface de visualisation des logs
get '/admin/logs' do
  require_login
  erb :logs_viewer
end

# API pour récupérer les logs
get '/api/logs/:type' do
  require_login
  
  log_type = params[:type]
  level = params[:level] || 'all'
  search = params[:search] || ''
  lines = (params[:lines] || 100).to_i
  
  # Déterminer le fichier de log approprié
  log_file = case log_type
             when 'application' then 'logs/application.log'
             when 'errors' then 'logs/errors.log'
             when 'api' then 'logs/api.log'
             when 'activities' then 'logs/activities.log'
             else 'logs/application.log'
             end
  
  logs = []
  stats = { info: 0, warning: 0, error: 0, total: 0 }
  
  if File.exist?(log_file)
    # Lire les dernières lignes du fichier
    file_lines = File.readlines(log_file).reverse.first(lines).reverse
    
    file_lines.each do |line|
      # Parser la ligne de log
      if line =~ /\[(.*?)\]\s*(INFO|WARN|ERROR):\s*(.*)/
        timestamp = $1
        log_level = $2
        message = $3
        
        # Filtrer par niveau
        next unless level == 'all' || level.downcase == log_level.downcase
        
        # Filtrer par recherche
        next unless search.empty? || message.downcase.include?(search.downcase)
        
        # Extraire le contexte si présent
        context = nil
        if message =~ /\| Context: (.*)/
          message = message.sub(/\| Context: .*/, '')
          context = $1
        end
        
        # Mettre à jour les stats
        case log_level
        when 'INFO'
          stats[:info] += 1
        when 'WARN'
          stats[:warning] += 1
        when 'ERROR'
          stats[:error] += 1
        end
        stats[:total] += 1
        
        logs << {
          timestamp: timestamp,
          level: log_level,
          message: message.strip,
          context: context
        }
      end
    end
  end
  
  content_type :json
  { logs: logs, stats: stats }.to_json
end

# API pour effacer les logs
delete '/api/logs/:type' do
  require_login
  
  log_type = params[:type]
  log_file = case log_type
             when 'application' then 'logs/application.log'
             when 'errors' then 'logs/errors.log'
             when 'api' then 'logs/api.log'
             when 'activities' then 'logs/activities.log'
             else 'logs/application.log'
             end
  
  if File.exist?(log_file)
    File.write(log_file, '')
    log_info("Logs effacés", { type: log_type, user: current_user.username })
  end
  
  content_type :json
  { success: true }.to_json
end

# API pour télécharger les logs
get '/api/logs/:type/download' do
  require_login
  
  log_type = params[:type]
  log_file = case log_type
             when 'application' then 'logs/application.log'
             when 'errors' then 'logs/errors.log'
             when 'api' then 'logs/api.log'
             when 'activities' then 'logs/activities.log'
             else 'logs/application.log'
             end
  
  if File.exist?(log_file)
    content_type 'text/plain'
    attachment "#{log_type}_logs_#{Time.now.strftime('%Y%m%d_%H%M%S')}.log"
    File.read(log_file)
  else
    content_type :json
    { error: "Fichier de log non trouvé" }.to_json
  end
end

# ============================================================================
# Routes pour le système de traduction
# ============================================================================

# API pour traduire du texte
post '/api/translate' do
  require_login
  
  content_type :json
  
  text = params[:text]
  source_lang = params[:source_lang] || 'auto'
  target_lang = params[:target_lang] || 'fr'
  
  if text.nil? || text.empty?
    return { error: "Texte à traduire requis" }.to_json
  end
  
  # Limiter la longueur du texte pour éviter les abus
  if text.length > 5000
    return { error: "Texte trop long (maximum 5000 caractères)" }.to_json
  end
  
  translated_text = translate_text(text, source_lang, target_lang)
  
  log_api_request('/api/translate', 'POST', { 
    text_length: text.length, 
    source_lang: source_lang, 
    target_lang: target_lang 
  }, { success: translated_text != text })
  
  {
    original_text: text,
    translated_text: translated_text,
    source_lang: source_lang,
    target_lang: target_lang,
    success: translated_text != text
  }.to_json
end

# Interface de traduction
get '/translate' do
  require_login
  erb :translate
end
