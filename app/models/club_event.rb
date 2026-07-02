# ============================================================================
# Modèle ClubEvent - Événement de club de lecture
# ============================================================================
# Représente un événement organisé par un club de lecture avec:
# - Titre et description
# - Date et lieu
# - Participants maximum
# ============================================================================

class ClubEvent < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book_club
  has_many :club_event_participants, dependent: :destroy
  has_many :participants, through: :club_event_participants, source: :user

  # ============================================================================
  # Validations
  # ============================================================================
  validates :title, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 500 }
  validates :event_date, presence: true
  validates :location, length: { maximum: 200 }
  validates :max_participants, numericality: { greater_than: 0 }, allow_nil: true
end
