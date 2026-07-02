# ============================================================================
# Modèle Reading - Lecture collective d'un club
# ============================================================================
# Représente un livre lu collectivement par un club de lecture avec:
# - Référence au livre
# - Référence au club
# - Dates de début et fin de lecture
# - Statut de la lecture (planifié, actif, terminé)
# ============================================================================

class Reading < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book        # Livre lu par le club
  belongs_to :book_club   # Club qui lit ce livre

  # ============================================================================
  # Validations
  # ============================================================================
  # Le statut doit être l'une des trois valeurs autorisées
  validates :status, inclusion: { in: %w[planned active completed] }
end
