# ============================================================================
# Migration AddReadingLists - Ajout du système de listes de lecture personnalisées
# ============================================================================
# Cette migration ajoute les tables pour les listes de lecture personnalisées:
# - reading_lists: Listes créées par les utilisateurs
# - reading_list_items: Livres dans les listes
# ============================================================================

class AddReadingLists < ActiveRecord::Migration[7.0]
  def change
    create_table :reading_lists do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :color, default: '#667eea'
      t.boolean :is_public, default: false
      t.timestamps
    end
    
    create_table :reading_list_items do |t|
      t.references :reading_list, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.integer :position
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
