# ============================================================================
# Migration AddMessages - Ajout du système de messagerie privée
# ============================================================================
# Cette migration ajoute la table messages pour la messagerie privée:
# - sender_id: ID de l'expéditeur
# - recipient_id: ID du destinataire
# - content: Contenu du message
# - read_at: Date de lecture du message
# ============================================================================

class AddMessages < ActiveRecord::Migration[7.0]
  def change
    create_table :messages do |t|
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.references :recipient, null: false, foreign_key: { to_table: :users }
      t.text :content, null: false
      t.datetime :read_at
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
