# ============================================================================
# Modèle ChapterComment - Commentaire sur un chapitre
# ============================================================================
# Représente un commentaire d'un utilisateur sur un chapitre spécifique avec:
# - Référence à l'utilisateur auteur
# - Référence au chapitre commenté
# - Contenu du commentaire
# ============================================================================

class ChapterComment < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user     # Utilisateur qui a écrit le commentaire
  belongs_to :chapter  # Chapitre commenté

  # ============================================================================
  # Validations
  # ============================================================================
  validates :content, presence: true  # Contenu du commentaire obligatoire
end
