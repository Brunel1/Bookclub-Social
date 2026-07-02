# ============================================================================
# Modèle ReadingListItem - Livre dans une liste de lecture
# ============================================================================
# Représente un livre ajouté à une liste de lecture avec:
# - Référence à la liste et au livre
# - Position pour l'ordre d'affichage
# ============================================================================

class ReadingListItem < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :reading_list
  belongs_to :book

  # ============================================================================
  # Validations
  # ============================================================================
  validates :reading_list_id, presence: true
  validates :book_id, presence: true
  validates :position, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
  # Un livre ne peut être qu'une fois dans une liste
  validates :book_id, uniqueness: { scope: :reading_list_id }
end
