# ============================================================================
# Modèle CustomQuiz - Quiz personnalisé créé par un utilisateur
# ============================================================================
# Représente un quiz personnalisé avec:
# - Titre et description
# - Catégorie et difficulté
# - Option publique/privée
# ============================================================================

class CustomQuiz < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  has_many :custom_quiz_questions, dependent: :destroy

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :title, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 500 }
  validates :difficulty, numericality: { greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :category, inclusion: { in: %w[littéraire classique contemporain fantasy science-fiction policier], allow_nil: true }
end
