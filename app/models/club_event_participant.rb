# ============================================================================
# Modèle ClubEventParticipant - Participant à un événement de club
# ============================================================================
# Représente la participation d'un utilisateur à un événement de club avec:
# - Événement parent
# - Utilisateur participant
# ============================================================================

class ClubEventParticipant < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :club_event
  belongs_to :user

  # ============================================================================
  # Validations
  # ============================================================================
  validates :club_event_id, presence: true
  validates :user_id, presence: true
  validates :user_id, uniqueness: { scope: :club_event_id }
end
