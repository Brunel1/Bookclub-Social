# ============================================================================
# Modèle Chapter - Chapitre d'un livre
# ============================================================================
# Représente un chapitre d'un livre avec:
# - Référence au livre parent
# - Numéro du chapitre
# - Titre et contenu du chapitre
# - Commentaires des utilisateurs sur ce chapitre
# ============================================================================

class Chapter < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book              # Livre contenant ce chapitre
  has_many :chapter_comments    # Commentaires des utilisateurs sur ce chapitre

  # ============================================================================
  # Validations
  # ============================================================================
  validates :chapter_number, presence: true  # Numéro de chapitre obligatoire
end
