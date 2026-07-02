# ============================================================================
# Modèle Book - Livre du catalogue
# ============================================================================
# Représente un livre dans le catalogue avec:
# - Informations bibliographiques (titre, auteur, ISBN, etc.)
# - Notes et critiques des utilisateurs
# - Appartenance aux clubs de lecture
# - Chapitres et citations pour le quiz
# ============================================================================

class Book < ActiveRecord::Base
  # ============================================================================
  # Relations avec les utilisateurs
  # ============================================================================
  has_many :user_books           # Relation many-to-many avec les utilisateurs
  has_many :users, through: :user_books  # Accès direct aux lecteurs de ce livre

  # ============================================================================
  # Relations avec les clubs de lecture
  # ============================================================================
  has_many :readings             # Lectures de ce livre dans les clubs
  has_many :book_clubs, through: :readings  # Clubs qui ont lu ce livre

  # ============================================================================
  # Relations avec le contenu du livre
  # ============================================================================
  has_many :chapters             # Chapitres du livre
  has_many :quotes               # Citations pour le quiz littéraire

  # ============================================================================
  # Relations avec les critiques
  # ============================================================================
  has_many :reviews              # Critiques détaillées du livre
  has_many :bookmarks           # Marque-pages sur ce livre

  # ============================================================================
  # Validations
  # ============================================================================
  validates :title, presence: true  # Titre obligatoire
  validates :author, presence: true  # Auteur obligatoire

  # ============================================================================
  # Calcul de la note moyenne
  # ============================================================================
  # Retourne la note moyenne de tous les utilisateurs pour ce livre
  # Arrondie à 2 décimales, ou 0 si aucune note
  def average_rating
    user_books.where.not(rating: nil).average(:rating)&.round(2) || 0
  end

  # ============================================================================
  # Moteur de recommandation basé sur ce livre
  # ============================================================================
  # Retourne des livres similaires recommandés
  # Algorithme: "Les lecteurs qui ont aimé ce livre ont aussi aimé..."
  def recommendations
    # Requête SQL pour trouver des livres similaires:
    # 1. Joint les livres avec les notes des utilisateurs
    # 2. Filtre les utilisateurs qui ont noté ce livre 4+ étoiles
    # 3. Filtre les livres notés 4-5 étoiles par ces utilisateurs
    # 4. Exclut le livre actuel
    # 5. Groupe par livre et compte le nombre de lecteurs communs
    # 6. Trie par popularité décroissante
    # 7. Limite à 10 recommandations
    Book.joins(:user_books)
      .where(user_books: { 
        user_id: user_books.where('rating >= ?', 4).select(:user_id),
        rating: 4..5
      })
      .where.not(id: id)
      .group('books.id')
      .order('COUNT(user_books.id) DESC')
      .limit(10)
  end
end
