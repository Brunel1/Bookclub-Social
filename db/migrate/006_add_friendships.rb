# ============================================================================
# Migration AddFriendships - Ajout du système d'amis
# ============================================================================
# Cette migration ajoute la table friendships pour gérer les relations d'amitié:
# - user_id: ID de l'utilisateur qui envoie la demande
# - friend_id: ID de l'utilisateur qui reçoit la demande
# - status: statut de la demande (pending, accepted, rejected)
# ============================================================================

class AddFriendships < ActiveRecord::Migration[7.0]
  def change
    create_table :friendships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :friend, null: false, foreign_key: { to_table: :users }
      t.string :status, default: 'pending'
      t.timestamps
    end
    
    # Index pour éviter les doublons et optimiser les requêtes
    add_index :friendships, [:user_id, :friend_id], unique: true
    add_index :friendships, :status
  end
end
