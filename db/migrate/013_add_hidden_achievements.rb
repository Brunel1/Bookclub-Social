# ============================================================================
# Migration AddHiddenAchievements - Ajout du système de succès cachés
# ============================================================================
# Cette migration ajoute les tables pour les succès cachés:
# - hidden_achievements: Succès cachés avec conditions
# - user_hidden_achievements: Succès débloqués par les utilisateurs
# ============================================================================

class AddHiddenAchievements < ActiveRecord::Migration[7.0]
  def change
    create_table :hidden_achievements do |t|
      t.string :name, null: false
      t.text :description
      t.string :condition_type, null: false # books_read, xp_earned, etc.
      t.integer :condition_value, default: 1
      t.integer :xp_reward, default: 100
      t.string :icon, default: '🏆'
      t.boolean :is_hidden, default: true
      t.timestamps
    end
    
    create_table :user_hidden_achievements do |t|
      t.references :user, null: false, foreign_key: true
      t.references :hidden_achievement, null: false, foreign_key: true
      t.datetime :unlocked_at
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
