# ============================================================================
# Migration AddEmailConfirmation - Ajout de la confirmation par email
# ============================================================================
# Cette migration ajoute les champs nécessaires pour la confirmation par email:
# - email_confirmed: booléen indiquant si l'email a été confirmé
# - confirmation_token: token unique pour confirmer l'email
# - confirmation_sent_at: date d'envoi de l'email de confirmation
# ============================================================================

class AddEmailConfirmation < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :email_confirmed, :boolean, default: false
    add_column :users, :confirmation_token, :string
    add_column :users, :confirmation_sent_at, :datetime
    
    # Index pour optimiser les recherches par token
    add_index :users, :confirmation_token
  end
end
