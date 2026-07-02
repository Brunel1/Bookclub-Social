# ============================================================================
# Modèle GenreDiscussion - Groupe de discussion par genre littéraire
# ============================================================================
# Représente un groupe de discussion pour un genre littéraire avec:
# - Genre littéraire
# - Nom et description
# - Créateur du groupe
# - Messages des membres
# ============================================================================

class GenreDiscussion < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :creator, class_name: 'User'
  has_many :genre_discussion_messages, dependent: :destroy
  has_many :participants, through: :genre_discussion_messages, source: :user

  # ============================================================================
  # Validations
  # ============================================================================
  validates :genre, presence: true, inclusion: { in: %w[littéraire classique contemporain fantasy science-fiction policier] }
  validates :name, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 500 }
end
