require 'rotp'
require 'rqrcode'
# Représente un utilisateur du BookClub Manager avec:
# - Authentification sécurisée (mot de passe haché)
# - Relations avec les livres (lectures, notes)
# - Appartenance aux clubs de lecture
# - Badges obtenus
# - Historique des quiz
# ============================================================================

class User < ActiveRecord::Base
  # ============================================================================
  # Sécurité: Hachage du mot de passe avec bcrypt
  # ============================================================================
  has_secure_password  # Ajoute automatiquement password_digest et authenticate

  # ============================================================================
  # Relations avec les livres
  # ============================================================================
  has_many :user_books           # Relation many-to-many avec les livres via user_books
  has_many :books, through: :user_books  # Accès direct aux livres de l'utilisateur
  has_many :bookmarks            # Marque-pages de l'utilisateur

  # ============================================================================
  # Relations avec les clubs de lecture
  # ============================================================================
  has_many :memberships           # Appartenance aux clubs (table de jonction)
  has_many :book_clubs, through: :memberships  # Accès direct aux clubs
  has_many :created_book_clubs, class_name: 'BookClub', foreign_key: 'creator_id'  # Clubs créés par l'utilisateur
  has_many :club_messages        # Messages de chat dans les clubs

  # ============================================================================
  # Relations avec les badges (gamification)
  # ============================================================================
  has_many :user_badges           # Badges obtenus par l'utilisateur
  has_many :badges, through: :user_badges  # Accès direct aux badges

  # ============================================================================
  # Relations avec les quiz
  # ============================================================================
  has_many :quiz_attempts         # Historique des tentatives de quiz
  has_many :custom_quizzes        # Quiz personnalisés créés par l'utilisateur

  # ============================================================================
  # Relations avec les critiques
  # ============================================================================
  has_many :reviews              # Critiques écrites par l'utilisateur
  has_many :review_comments      # Commentaires sur les critiques

  # ============================================================================
  # Relations avec les discussions par genre
  # ============================================================================
  has_many :genre_discussion_messages  # Messages dans les discussions
  has_many :created_genre_discussions, class_name: 'GenreDiscussion', foreign_key: :creator_id

  # ============================================================================
  # Relations avec les événements de clubs
  # ============================================================================
  has_many :club_event_participants  # Participations aux événements
  has_many :club_events, through: :club_event_participants

  # ============================================================================
  # Relations avec les listes de lecture personnalisées
  # ============================================================================
  has_many :reading_lists        # Listes de lecture créées par l'utilisateur

  # ============================================================================
  # Relations avec les amis
  # ============================================================================
  has_many :friendships, foreign_key: :user_id
  has_many :friends, through: :friendships, source: :friend
  has_many :received_friendships, class_name: 'Friendship', foreign_key: :friend_id
  has_many :friend_requests, through: :received_friendships, source: :user
  
  # ============================================================================
  # Relations avec les abonnements (follows)
  # ============================================================================
  has_many :active_follows, class_name: 'Follow', foreign_key: :follower_id
  has_many :following, through: :active_follows, source: :following
  has_many :passive_follows, class_name: 'Follow', foreign_key: :following_id
  has_many :followers, through: :passive_follows, source: :follower
  
  # ============================================================================
  # Relations avec les défis entre amis
  # ============================================================================
  has_many :challenges_as_challenger, class_name: 'FriendChallenge', foreign_key: :challenger_id
  has_many :challenges_as_challenged, class_name: 'FriendChallenge', foreign_key: :challenged_id

  # ============================================================================
  # Relations avec la messagerie privée
  # ============================================================================
  has_many :sent_messages, class_name: 'Message', foreign_key: :sender_id
  has_many :received_messages, class_name: 'Message', foreign_key: :recipient_id

  # ============================================================================
  # Relations avec les défis hebdomadaires
  # ============================================================================
  has_many :user_challenges
  has_many :weekly_challenges, through: :user_challenges

  # ============================================================================
  # Relations avec les logs d'activité
  # ============================================================================
  has_many :activity_logs

  # ============================================================================
  # Relations avec les succès cachés
  # ============================================================================
  has_many :user_hidden_achievements
  has_many :hidden_achievements, through: :user_hidden_achievements

  # ============================================================================
  # Validations
  # ============================================================================
  validates :email, presence: true, uniqueness: true  # Email obligatoire et unique
  validates :username, presence: true, uniqueness: true  # Nom d'utilisateur obligatoire et unique
  validates :password, presence: true, on: :create  # Mot de passe obligatoire à la création

  # ============================================================================
  # Méthodes pour la confirmation par email
  # ============================================================================

  # Génère un token de confirmation et envoie l'email
  def send_confirmation_email
    self.confirmation_token = SecureRandom.hex(20)
    self.confirmation_sent_at = Time.now
    save
    
    # En environnement de développement, afficher le token dans les logs
    # En production, utiliser un service d'email réel
    puts "=========================================="
    puts "Email de confirmation pour #{self.email}"
    puts "Token: #{self.confirmation_token}"
    puts "URL de confirmation: http://localhost:4567/confirm/#{self.confirmation_token}"
    puts "=========================================="
  end

  # Confirme l'email de l'utilisateur
  def confirm_email(token)
    if self.confirmation_token == token
      self.email_confirmed = true
      self.confirmation_token = nil
      save
      true
    else
      false
    end
  end

  # Vérifie si l'email est confirmé
  def email_confirmed?
    self.email_confirmed == true
  end

  # ============================================================================
  # Méthodes pour la réinitialisation de mot de passe
  # ============================================================================

  # Génère un token de réinitialisation et envoie l'email
  def send_password_reset_email
    self.reset_password_token = SecureRandom.hex(20)
    self.reset_password_sent_at = Time.now
    save
    
    # En environnement de développement, afficher le token dans les logs
    # En production, utiliser un service d'email réel
    puts "=========================================="
    puts "Email de réinitialisation pour #{self.email}"
    puts "Token: #{self.reset_password_token}"
    puts "URL de réinitialisation: http://localhost:4567/reset_password/#{self.reset_password_token}"
    puts "=========================================="
  end

  # Réinitialise le mot de passe avec le token
  def reset_password(token, new_password)
    if self.reset_password_token == token
      self.password = new_password
      self.reset_password_token = nil
      self.reset_password_sent_at = nil
      save
      true
    else
      false
    end
  end

  # ============================================================================
  # Méthodes pour la gamification (XP et niveaux)
  # ============================================================================

  # Ajoute de l'XP à l'utilisateur et vérifie s'il monte de niveau
  def add_xp(amount)
    self.xp += amount
    check_level_up
    save
  end

  # Vérifie si l'utilisateur doit monter de niveau
  def check_level_up
    xp_needed = xp_for_next_level
    
    while self.xp >= xp_needed
      self.xp -= xp_needed
      self.level += 1
      xp_needed = xp_for_next_level
    end
  end

  # Calcule l'XP nécessaire pour le niveau suivant
  def xp_for_next_level
    # Formule: 100 * niveau actuel
    100 * self.level
  end

  # Calcule le pourcentage de progression vers le niveau suivant
  def level_progress
    xp_needed = xp_for_next_level
    return 0 if xp_needed == 0
    ((self.xp.to_f / xp_needed) * 100).round(1)
  end

  # Retourne le titre basé sur le niveau
  def level_title
    case self.level
    when 1..5
      "Lecteur Débutant"
    when 6..10
      "Lecteur Passionné"
    when 11..20
      "Expert Littéraire"
    when 21..30
      "Maître des Livres"
    when 31..50
      "Grand Critique"
    else
      "Légende de la Lecture"
    end
  end

  # ============================================================================
  # Moteur de recommandation personnalisé
  # ============================================================================
  # Retourne des livres recommandés basés sur les lectures de l'utilisateur
  # Algorithme: "Les lecteurs qui ont aimé les mêmes livres que vous ont aussi aimé..."
  def recommendations
    # Récupère les IDs des livres notés 4 ou 5 étoiles par l'utilisateur
    liked_book_ids = user_books.where('rating >= ?', 4).pluck(:book_id)
    
    # Retourne un tableau vide si l'utilisateur n'a pas encore noté de livres
    return [] if liked_book_ids.empty?

    # Requête SQL complexe pour trouver des recommandations:
    # 1. Joint les livres avec les notes des utilisateurs
    # 2. Filtre les livres notés 4-5 étoiles
    # 3. Exclut les livres déjà notés par l'utilisateur
    # 4. Exclut les livres déjà lus par l'utilisateur
    # 5. Groupe par livre et compte le nombre de lecteurs communs
    # 6. Trie par nombre de lecteurs communs décroissant
    # 7. Limite à 10 recommandations
    recommended_books = Book.joins(:user_books)
      .where(user_books: { rating: 4..5 })
      .where.not(id: liked_book_ids)
      .where.not(id: books.pluck(:id))
      .group('books.id')
      .order('COUNT(user_books.id) DESC')
      .limit(10)
      .distinct

    recommended_books
  end

  # ============================================================================
  # Méthodes pour l'authentification à deux facteurs (2FA)
  # ============================================================================
  
  # Génère un secret TOTP pour la 2FA
  def generate_two_factor_secret
    self.two_factor_secret = ROTP::Base32.random_base32
    save
    two_factor_secret
  end
  
  # Génère l'URI QR code pour Google Authenticator
  def two_factor_qr_code_uri
    return nil unless two_factor_secret
    totp = ROTP::TOTP.new(two_factor_secret)
    totp.provisioning_uri(email, issuer: "BookClub Manager")
  end
  
  # Génère le QR code en image base64
  def two_factor_qr_code_image
    return nil unless two_factor_qr_code_uri
    qrcode = RQRCode::QRCode.new(two_factor_qr_code_uri)
    qrcode.as_png(size: 200).to_data_url
  end
  
  # Vérifie un code TOTP
  def verify_two_factor_code(code)
    return false unless two_factor_secret
    totp = ROTP::TOTP.new(two_factor_secret)
    totp.verify(code)
  end
  
  # Active la 2FA
  def enable_two_factor
    self.two_factor_enabled = true
    save
  end
  
  # Désactive la 2FA
  def disable_two_factor
    self.two_factor_enabled = false
    self.two_factor_secret = nil
    save
  end

  # Vérifier si le compte nécessite 2FA obligatoire
  def requires_mandatory_2fa?
    # Comptes sensibles: niveau 20+ ou plus de 5000 XP
    calculate_level >= 20 || xp >= 5000
  end
  
  # Vérifier si le 2FA est activé (obligatoire ou optionnel)
  def has_2fa_enabled?
    two_factor_enabled
  end
  
  # ============================================================================
  # Méthodes pour le temps de lecture estimé
  # ============================================================================
  
  # Temps total de lecture estimé (en heures)
  def estimated_reading_time
    # Vitesse moyenne: 1 page = 1 minute (200-250 mots/min)
    total_pages = user_books.where(status: 'read').includes(:book).sum { |ub| ub.book.page_count || 0 }
    total_pages / 60.0 # Convertir en heures
  end
  
  # Temps de lecture estimé pour un livre spécifique (en minutes)
  def self.estimated_reading_time_for_book(book)
    # Vitesse moyenne: 1 page = 1 minute
    book.page_count || 0
  end
  
  # Vitesse de lecture moyenne (pages par heure)
  def average_reading_speed
    read_books = user_books.where(status: 'read').includes(:book)
    return 0 if read_books.empty?
    
    total_pages = read_books.sum { |ub| ub.book.page_count || 0 }
    # Estimer le temps total en jours (basé sur la date de première lecture à aujourd'hui)
    days_since_first = (Date.today - read_books.minimum(:created_at).to_date).to_i
    days_since_first = 1 if days_since_first < 1
    
    (total_pages / days_since_first.to_f).round(2)
  end
  
  # ============================================================================
  # Méthodes pour le système de niveaux
  # ============================================================================
  
  # Calculer le niveau basé sur l'XP
  def calculate_level
    # Formule: niveau = 1 + (XP total / 1000)
    1 + (self.xp / 1000).to_i
  end
  
  # XP nécessaire pour le prochain niveau
  def xp_for_next_level
    next_level = calculate_level + 1
    (next_level - 1) * 1000
  end
  
  # Progression vers le prochain niveau en pourcentage
  def level_progress
    current_level = calculate_level
    current_level_xp = (current_level - 1) * 1000
    next_level_xp = current_level * 1000
    progress = ((self.xp - current_level_xp).to_f / (next_level_xp - current_level_xp)) * 100
    [progress, 100].min.to_i
  end
  
  # Titre du niveau actuel
  def level_title
    level = calculate_level
    case level
    when 1..5 then "Lecteur Débutant"
    when 6..10 then "Lecteur Passionné"
    when 11..20 then "Lecteur Expert"
    when 21..30 then "Lecteur Maître"
    when 31..50 then "Grand Maître de Lecture"
    when 51..75 then "Légende de la Lecture"
    else "Divinité de la Lecture"
    end
  end
  
  # Avantages débloqués selon le niveau
  def unlocked_perks
    level = calculate_level
    perks = []
    
    perks << "Accès aux statistiques détaillées" if level >= 1
    perks << "Création de clubs de lecture" if level >= 3
    perks << "Recommandations avancées" if level >= 5
    perks << "Badge exclusif" if level >= 10
    perks << "Accès aux défis entre amis" if level >= 15
    perks << "Thèmes personnalisés" if level >= 20
    perks << "Priorité dans les recherches" if level >= 30
    perks << "Accès API" if level >= 50
    
    perks
  end
  
  # Ajouter de l'XP et vérifier le niveau
  def add_xp_with_level_check(amount)
    old_level = calculate_level
    self.xp += amount
    new_level = calculate_level
    
    if new_level > old_level
      # Niveau up!
      save
      return { level_up: true, old_level: old_level, new_level: new_level }
    end
    
    save
    { level_up: false, current_level: new_level }
  end

  # ============================================================================
  # Méthodes pour le système de streak (jours consécutifs de lecture)
  # ============================================================================
  
  # Met à jour le streak de lecture après avoir marqué un livre comme lu
  def update_reading_streak
    today = Date.today
    
    if last_reading_date.nil?
      # Première lecture
      self.current_streak = 1
      self.best_streak = 1
      self.last_reading_date = today
    elsif last_reading_date == today - 1.day
      # Lecture consécutive
      self.current_streak += 1
      self.last_reading_date = today
      
      # Met à jour le meilleur streak si nécessaire
      if current_streak > best_streak
        self.best_streak = current_streak
        add_xp(current_streak * 2)  # Bonus XP pour battre son record
      else
        add_xp(1)  # XP pour maintenir le streak
      end
    elsif last_reading_date == today
      # Déjà lu aujourd'hui, pas de changement
      return
    else
      # Streak brisé
      self.current_streak = 1
      self.last_reading_date = today
    end
    
    save
  end
  
  # Vérifie si le streak est maintenu aujourd'hui
  def streak_active_today?
    last_reading_date == Date.today
  end
  
  # Vérifie et débloque les succès cachés
  def check_hidden_achievements
    HiddenAchievement.all.each do |achievement|
      next if hidden_achievements.include?(achievement)
      
      case achievement.condition_type
      when 'books_read'
        if user_books.where(status: 'read').count >= achievement.condition_value
          unlock_hidden_achievement(achievement)
        end
      when 'xp_earned'
        if xp >= achievement.condition_value
          unlock_hidden_achievement(achievement)
        end
      when 'quiz_score'
        if quiz_attempts.sum(:score) >= achievement.condition_value
          unlock_hidden_achievement(achievement)
        end
      when 'friends_count'
        if friends.count >= achievement.condition_value
          unlock_hidden_achievement(achievement)
        end
      end
    end
  end
  
  # Débloque un succès caché
  def unlock_hidden_achievement(achievement)
    UserHiddenAchievement.create(
      user: self,
      hidden_achievement: achievement,
      unlocked_at: Time.now
    )
    add_xp(achievement.xp_reward)
  end
end
