# Service de recommandations personnalisées basé sur l'IA
class RecommendationService
  def initialize(user)
    @user = user
  end
  
  # Générer des recommandations basées sur les préférences de l'utilisateur
  def generate_recommendations(limit = 10)
    # Récupérer les livres lus et notés par l'utilisateur
    read_books = @user.user_books.where(status: 'read').includes(:book)
    
    # Si l'utilisateur n'a pas encore lu de livres, retourner les livres populaires
    if read_books.empty?
      return popular_books(limit)
    end
    
    # Analyser les préférences de l'utilisateur
    preferences = analyze_preferences(read_books)
    
    # Trouver des livres similaires basés sur les préférences
    similar_books = find_similar_books(preferences, limit)
    
    # Exclure les livres déjà lus
    similar_books.reject { |book| read_books.any? { |ub| ub.book_id == book.id } }
  end
  
  private
  
  # Analyser les préférences de l'utilisateur
  def analyze_preferences(read_books)
    genres = Hash.new(0)
    authors = Hash.new(0)
    avg_rating = 0
    
    read_books.each do |ub|
      genres[ub.book.genre] += 1 if ub.book.genre
      authors[ub.book.author] += 1 if ub.book.author
      avg_rating += ub.rating || 0
    end
    
    avg_rating = avg_rating / read_books.count if read_books.count > 0
    
    {
      favorite_genres: genres.sort_by { |_, count| -count }.first(3).map(&:first),
      favorite_authors: authors.sort_by { |_, count| -count }.first(3).map(&:first),
      avg_rating: avg_rating,
      preferred_rating_range: [avg_rating - 1, avg_rating + 1]
    }
  end
  
  # Trouver des livres similaires basés sur les préférences
  def find_similar_books(preferences, limit)
    books = Book.all
    
    # Filtrer par genres favoris
    if preferences[:favorite_genres].any?
      books = books.where(genre: preferences[:favorite_genres])
    end
    
    # Exclure les livres déjà lus
    read_book_ids = @user.user_books.where(status: 'read').pluck(:book_id)
    books = books.where.not(id: read_book_ids)
    
    # Trier par popularité (nombre de lectures)
    books = books.left_joins(:user_books)
                 .group(:id)
                 .order('COUNT(user_books.id) DESC')
                 .limit(limit * 2) # Prendre plus de livres pour ensuite filtrer
    
    # Filtrer par auteurs favoris si disponibles
    if preferences[:favorite_authors].any?
      author_books = books.where(author: preferences[:favorite_authors])
      books = author_books.any? ? author_books : books
    end
    
    books.limit(limit)
  end
  
  # Livres populaires pour les nouveaux utilisateurs
  def popular_books(limit)
    Book.left_joins(:user_books)
        .group(:id)
        .order('COUNT(user_books.id) DESC')
        .limit(limit)
  end
  
  # Recommandations basées sur le filtrage collaboratif
  def collaborative_filtering(limit = 10)
    # Trouver des utilisateurs similaires
    similar_users = find_similar_users
    
    return popular_books(limit) if similar_users.empty?
    
    # Récupérer les livres lus par les utilisateurs similaires
    similar_user_ids = similar_users.map(&:id)
    similar_books = UserBook.where(user_id: similar_user_ids, status: 'read')
                           .where.not(book_id: @user.user_books.where(status: 'read').pluck(:book_id))
                           .includes(:book)
                           .group(:book_id)
                           .order('COUNT(book_id) DESC')
                           .limit(limit)
    
    similar_books.map(&:book)
  end
  
  # Trouver des utilisateurs similaires basés sur les lectures
  def find_similar_users
    user_book_ids = @user.user_books.where(status: 'read').pluck(:book_id)
    
    return [] if user_book_ids.empty?
    
    # Trouver les utilisateurs qui ont lu les mêmes livres
    similar_users = User.joins(:user_books)
                       .where(user_books: { book_id: user_book_ids, status: 'read' })
                       .where.not(id: @user.id)
                       .group(:id)
                       .order('COUNT(user_books.id) DESC')
                       .limit(10)
    
    similar_users
  end
end
