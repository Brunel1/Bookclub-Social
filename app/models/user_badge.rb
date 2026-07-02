# ============================================================================
# Modèle UserBadge - Badge obtenu par un utilisateur
# ============================================================================
# Représente l'obtention d'un badge par un utilisateur avec:
# - Référence à l'utilisateur
# - Référence au badge
# - Date d'obtention
# ============================================================================

class UserBadge < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user   # Utilisateur ayant obtenu le badge
  belongs_to :badge  # Badge obtenu

  # ============================================================================
  # Validations
  # ============================================================================
  # Un utilisateur ne peut obtenir le même badge qu'une seule fois
  validates :user_id, uniqueness: { scope: :badge_id }
end
