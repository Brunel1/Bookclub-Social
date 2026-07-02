# ============================================================================
# Modèle Quote - Citation pour le quiz littéraire
# ============================================================================
# Représente une citation extraite d'un livre avec:
# - Référence au livre d'origine
# - Contenu de la citation
# - Auteur de la citation (peut différer de l'auteur du livre)
# ============================================================================

class Quote < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :book  # Livre d'où provient la citation

  # ============================================================================
  # Validations
  # ============================================================================
  validates :content, presence: true  # Contenu de la citation obligatoire
end
