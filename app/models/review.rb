# ============================================================================
# Modèle Review - Critique détaillée d'un livre
# ============================================================================
# Représente une critique détaillée d'un livre avec:
# - Référence à l'utilisateur et au livre
# - Titre et contenu de la critique
# - Système de likes
# ============================================================================

class Review < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  belongs_to :book
  has_many :review_comments, dependent: :destroy

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :book_id, presence: true
  validates :content, presence: true, length: { minimum: 10 }
  validates :likes, numericality: { greater_than_or_equal_to: 0 }
  
  # Un utilisateur ne peut écrire qu'une critique par livre
  validates :user_id, uniqueness: { scope: :book_id }
end
