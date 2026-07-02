# ============================================================================
# Migration AddWeeklyChallenges - Ajout du système de défis hebdomadaires
# ============================================================================
# Cette migration ajoute les tables pour les défis hebdomadaires:
# - weekly_challenges: Défis hebdomadaires avec description et récompense XP
# - user_challenges: Participation des utilisateurs aux défis
# ============================================================================

class AddWeeklyChallenges < ActiveRecord::Migration[7.0]
  def change
    create_table :weekly_challenges do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.integer :xp_reward, default: 50
      t.string :challenge_type, default: 'reading' # reading, quiz, social
      t.integer :target_value, default: 1
      t.date :start_date
      t.date :end_date
      t.boolean :is_active, default: true
      t.timestamps
    end
    
    create_table :user_challenges do |t|
      t.references :user, null: false, foreign_key: true
      t.references :weekly_challenge, null: false, foreign_key: true
      t.integer :progress, default: 0
      t.boolean :completed, default: false
      t.datetime :completed_at
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
