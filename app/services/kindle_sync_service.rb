# Service de synchronisation avec Kindle
class KindleSyncService
  def initialize(user)
    @user = user
  end
  
  # Synchroniser les lectures depuis Kindle
  def sync_from_kindle(kindle_data)
    # kindle_data est un hash contenant les lectures Kindle
    # Format attendu: [{ title: "Titre", author: "Auteur", progress: 50, last_read: "2024-01-01" }, ...]
    
    synced_count = 0
    
    kindle_data.each do |kindle_book|
      # Chercher si le livre existe déjà dans la base
      book = Book.find_by(title: kindle_book[:title], author: kindle_book[:author])
      
      if book
        # Mettre à jour la progression de l'utilisateur
        user_book = @user.user_books.find_or_initialize_by(book_id: book.id)
        user_book.status = 'reading'
        user_book.page_count = kindle_book[:progress]
        user_book.save
        
        synced_count += 1
      else
        # Créer un nouveau livre si non existant
        book = Book.create(
          title: kindle_book[:title],
          author: kindle_book[:author],
          genre: 'Non classé',
          page_count: kindle_book[:total_pages] || 300,
          summary: 'Synchronisé depuis Kindle'
        )
        
        user_book = @user.user_books.create(
          book_id: book.id,
          status: 'reading',
          page_count: kindle_book[:progress]
        )
        
        synced_count += 1
      end
    end
    
    synced_count
  end
  
  # Exporter les lectures vers Kindle
  def export_to_kindle
    # Récupérer les livres en cours de lecture
    reading_books = @user.user_books.where(status: 'reading').includes(:book)
    
    kindle_format = reading_books.map do |ub|
      {
        title: ub.book.title,
        author: ub.book.author,
        progress: ub.page_count || 0,
        total_pages: ub.book.page_count || 300,
        last_read: ub.updated_at.strftime('%Y-%m-%d')
      }
    end
    
    kindle_format
  end
  
  # Vérifier si la synchronisation est disponible
  def self.sync_available?
    # Vérifier si les clés API Kindle sont configurées
    ENV['KINDLE_API_KEY'].present? && ENV['KINDLE_API_SECRET'].present?
  end
end
