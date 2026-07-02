# ============================================================================
# Migration AddTwoFactorAuth - Ajout de l'authentification à deux facteurs
# ============================================================================
# Cette migration ajoute les champs pour la 2FA à la table users:
# - two_factor_enabled: Si la 2FA est activée
# - two_factor_secret: Secret TOTP pour la 2FA
# ============================================================================

class AddTwoFactorAuth < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :two_factor_enabled, :boolean, default: false
    add_column :users, :two_factor_secret, :string
  end
end
