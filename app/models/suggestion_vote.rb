# ============================================================================
# Modèle SuggestionVote - Vote pour une suggestion de livre
# ============================================================================
# Représente un vote d'un membre pour une suggestion de livre avec:
# - Référence à la suggestion
# - Référence au membre qui vote
# - Type de vote (up/down)
# ============================================================================

class SuggestionVote < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book_suggestion  # Suggestion concernée
  belongs_to :user              # Membre qui vote

  # ============================================================================
  # Validations
  # ============================================================================
  validates :book_suggestion_id, presence: true
  validates :user_id, presence: true
  validates :vote_type, inclusion: { in: %w[up down] }
  
  # Un utilisateur ne peut voter qu'une fois par suggestion
  validates :user_id, uniqueness: { scope: :book_suggestion_id }
end
