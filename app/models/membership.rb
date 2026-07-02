# ============================================================================
# Modèle Membership - Appartenance à un club de lecture
# ============================================================================
# Représente la relation many-to-many entre utilisateurs et clubs de lecture
# avec:
# - Référence à l'utilisateur
# - Référence au club
# - Rôle de l'utilisateur dans le club (admin, moderator, member)
# ============================================================================

class Membership < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user        # Utilisateur membre du club
  belongs_to :book_club   # Club de lecture

  # ============================================================================
  # Validations
  # ============================================================================
  # Un utilisateur ne peut être membre d'un club qu'une seule fois
  validates :user_id, uniqueness: { scope: :book_club_id }
  # Le rôle doit être l'un des trois valeurs autorisées
  validates :role, inclusion: { in: %w[admin moderator member] }
end
