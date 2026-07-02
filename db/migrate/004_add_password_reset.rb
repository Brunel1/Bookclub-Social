# ============================================================================
# Migration AddPasswordReset - Ajout de la réinitialisation de mot de passe
# ============================================================================
# Cette migration ajoute les champs nécessaires pour la réinitialisation de mot de passe:
# - reset_password_token: token unique pour réinitialiser le mot de passe
# - reset_password_sent_at: date d'envoi de l'email de réinitialisation
# ============================================================================

class AddPasswordReset < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :reset_password_token, :string
    add_column :users, :reset_password_sent_at, :datetime
    
    # Index pour optimiser les recherches par token
    add_index :users, :reset_password_token
  end
end
