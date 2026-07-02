# ============================================================================
# Modèle ActivityLog - Log d'activité utilisateur
# ============================================================================
# Représente une action effectuée par un utilisateur avec:
# - Type d'action (login, logout, etc.)
# - Adresse IP et user agent
# - Détails supplémentaires
# ============================================================================

class ActivityLog < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user

  # ============================================================================
  # Validations
  # ============================================================================
  validates :action, presence: true
  
  # Scope pour les actions récentes
  scope :recent, -> { order(created_at: :desc).limit(100) }
  
  # Scope pour un utilisateur spécifique
  scope :for_user, ->(user) { where(user: user) }
end
