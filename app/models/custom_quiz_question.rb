# ============================================================================
# Modèle CustomQuizQuestion - Question de quiz personnalisé
# ============================================================================
# Représente une question de quiz personnalisé avec:
# - Question et 4 options
# - Réponse correcte
# ============================================================================

class CustomQuizQuestion < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :custom_quiz

  # ============================================================================
  # Validations
  # ============================================================================
  validates :custom_quiz_id, presence: true
  validates :question, presence: true, length: { minimum: 10 }
  validates :option_a, :option_b, :option_c, :option_d, presence: true
  validates :correct_answer, inclusion: { in: %w[option_a option_b option_c option_d] }
end
