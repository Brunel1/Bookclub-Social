# ============================================================================
# Migration AddReviews - Ajout du système de critiques détaillées
# ============================================================================
# Cette migration ajoute la table reviews pour les critiques détaillées:
# - user_id: ID de l'utilisateur qui a écrit la critique
# - book_id: ID du livre critiqué
# - title: Titre de la critique
# - content: Contenu détaillé de la critique
# - likes: Nombre de likes sur la critique
# ============================================================================

class AddReviews < ActiveRecord::Migration[7.0]
  def change
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.string :title
      t.text :content
      t.integer :likes, default: 0
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
    # Les indexes seront ajoutés manuellement si nécessaire
  end
end
