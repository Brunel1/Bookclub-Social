# ============================================================================
# Modèle HiddenAchievement - Succès caché
# ============================================================================
# Représente un succès caché avec:
# - Conditions de débloquage
# - Récompense en XP
# - Statut caché/visible
# ============================================================================

class HiddenAchievement < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  has_many :user_hidden_achievements, dependent: :destroy
  has_many :users, through: :user_hidden_achievements

  # ============================================================================
  # Validations
  # ============================================================================
  validates :name, presence: true, length: { maximum: 100 }
  validates :condition_type, presence: true, inclusion: { in: %w[books_read xp_earned quiz_score friends_count] }
  validates :condition_value, numericality: { greater_than_or_equal_to: 1 }
  validates :xp_reward, numericality: { greater_than_or_equal_to: 0 }
  
  # Scope pour les succès visibles
  scope :visible, -> { where(is_hidden: false) }
end
