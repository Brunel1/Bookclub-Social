# ============================================================================
# Modèle UserHiddenAchievement - Succès caché débloqué par un utilisateur
# ============================================================================
# Représente un succès caché débloqué par un utilisateur avec:
# - Date de déblocage
# ============================================================================

class UserHiddenAchievement < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  belongs_to :hidden_achievement

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :hidden_achievement_id, presence: true
  
  # Un utilisateur ne peut débloquer un succès qu'une seule fois
  validates :user_id, uniqueness: { scope: :hidden_achievement_id }
end
