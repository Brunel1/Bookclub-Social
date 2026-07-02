# ============================================================================
# Modèle BookSuggestion - Suggestion de livre pour un club
# ============================================================================
# Représente une suggestion de livre faite par un membre pour son club avec:
# - Référence au livre suggéré
# - Référence au club
# - Référence au membre qui suggère
# - Statut de la suggestion (pending, accepted, rejected)
# - Votes des autres membres
# ============================================================================

class BookSuggestion < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book          # Livre suggéré
  belongs_to :book_club     # Club concerné
  belongs_to :user          # Membre qui a fait la suggestion
  has_many :suggestion_votes  # Votes pour cette suggestion

  # ============================================================================
  # Validations
  # ============================================================================
  validates :book_id, presence: true
  validates :book_club_id, presence: true
  validates :user_id, presence: true
  validates :status, inclusion: { in: %w[pending accepted rejected] }
  
  # Un utilisateur ne peut suggérer le même livre qu'une fois par club
  validates :book_id, uniqueness: { scope: [:book_club_id, :user_id] }
end
