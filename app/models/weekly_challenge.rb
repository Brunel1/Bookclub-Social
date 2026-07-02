# ============================================================================
# Modèle WeeklyChallenge - Défi hebdomadaire
# ============================================================================
# Représente un défi hebdomadaire avec:
# - Titre et description
# - Récompense en XP
# - Type de défi (lecture, quiz, social)
# - Dates de début et fin
# ============================================================================

class WeeklyChallenge < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  has_many :user_challenges, dependent: :destroy
  has_many :users, through: :user_challenges

  # ============================================================================
  # Validations
  # ============================================================================
  validates :title, presence: true, length: { maximum: 100 }
  validates :description, presence: true
  validates :xp_reward, numericality: { greater_than_or_equal_to: 0 }
  validates :challenge_type, inclusion: { in: %w[reading quiz social] }
  validates :target_value, numericality: { greater_than_or_equal_to: 1 }
  
  # Scope pour les défis actifs
  scope :active, -> { where(is_active: true).where('start_date <= ? AND end_date >= ?', Date.current, Date.current) }
  
  # Scope pour les défis de la semaine en cours
  scope :current_week, -> { active.where('start_date >= ?', Date.current.beginning_of_week) }
end
