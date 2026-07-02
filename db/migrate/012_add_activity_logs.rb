# ============================================================================
# Migration AddActivityLogs - Ajout des logs d'activité
# ============================================================================
# Cette migration ajoute la table activity_logs pour tracer les actions:
# - user_id: ID de l'utilisateur
# - action: Type d'action (login, logout, etc.)
# - ip_address: Adresse IP
# - user_agent: Navigateur/Device
# ============================================================================

class AddActivityLogs < ActiveRecord::Migration[7.0]
  def change
    create_table :activity_logs do |t|
      t.references :user, null: true, foreign_key: true
      t.string :action, null: false
      t.string :ip_address
      t.string :user_agent
      t.text :details
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
