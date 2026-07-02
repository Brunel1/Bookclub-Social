# ============================================================================
# Modèle Friendship - Relation d'amitié entre utilisateurs
# ============================================================================
# Représente une demande d'amitié ou une amitié confirmée avec:
# - Référence à l'utilisateur qui envoie la demande
# - Référence à l'ami (utilisateur qui reçoit la demande)
# - Statut de la relation (pending, accepted, rejected)
# ============================================================================

class Friendship < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  belongs_to :friend, class_name: 'User'

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :friend_id, presence: true
  validates :status, inclusion: { in: %w[pending accepted rejected] }
  
  # Empêcher l'auto-amitié
  validate :not_self_friendship
  
  # Un utilisateur ne peut avoir qu'une seule demande avec un autre utilisateur
  validates :user_id, uniqueness: { scope: :friend_id }

  private

  def not_self_friendship
    errors.add(:friend_id, "ne peut pas être le même que l'utilisateur") if user_id == friend_id
  end
end
