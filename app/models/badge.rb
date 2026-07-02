# ============================================================================
# Modèle Badge - Badge de gamification
# ============================================================================
# Représente un badge que les utilisateurs peuvent obtenir avec:
# - Nom et description
# - Icône (emoji)
# - Condition d'obtention (type et valeur)
# ============================================================================

class Badge < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  has_many :user_badges           # Badges obtenus par les utilisateurs
  has_many :users, through: :user_badges  # Utilisateurs ayant ce badge

  # ============================================================================
  # Validations
  # ============================================================================
  validates :name, presence: true  # Nom du badge obligatoire
  # Le type de condition doit être l'une des valeurs autorisées
  validates :condition_type, inclusion: { in: %w[books_read reviews_written clubs_joined quiz_score] }
end
