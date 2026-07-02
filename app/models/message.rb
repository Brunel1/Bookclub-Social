# ============================================================================
# Modèle Message - Message privé entre utilisateurs
# ============================================================================
# Représente un message privé avec:
# - Expéditeur et destinataire
# - Contenu du message
# - Statut de lecture
# ============================================================================

class Message < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :sender, class_name: 'User'
  belongs_to :recipient, class_name: 'User'

  # ============================================================================
  # Validations
  # ============================================================================
  validates :sender_id, presence: true
  validates :recipient_id, presence: true
  validates :content, presence: true, length: { minimum: 1, maximum: 1000 }
  
  # Empêcher l'envoi à soi-même
  validate :not_self_message

  private

  def not_self_message
    errors.add(:recipient_id, "ne peut pas être le même que l'expéditeur") if sender_id == recipient_id
  end
end
