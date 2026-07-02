# ============================================================================
# Modèle ReadingList - Liste de lecture personnalisée
# ============================================================================
# Représente une liste de lecture créée par un utilisateur avec:
# - Nom et description de la liste
# - Couleur personnalisée
# - Option publique/privée
# ============================================================================

class ReadingList < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  has_many :reading_list_items, dependent: :destroy
  has_many :books, through: :reading_list_items

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :name, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 500 }
  validates :color, format: { with: /\A#[0-9A-Fa-f]{6}\z/, message: "doit être un code couleur hexadécimal" }
end
