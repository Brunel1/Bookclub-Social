# ============================================================================
# Modèle GenreDiscussionMessage - Message dans une discussion par genre
# ============================================================================
# Représente un message dans une discussion par genre avec:
# - Contenu du message
# - Auteur du message
# - Discussion parente
# ============================================================================

class GenreDiscussionMessage < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :genre_discussion
  belongs_to :user

  # ============================================================================
  # Validations
  # ============================================================================
  validates :genre_discussion_id, presence: true
  validates :user_id, presence: true
  validates :content, presence: true, length: { minimum: 1, maximum: 1000 }
end
