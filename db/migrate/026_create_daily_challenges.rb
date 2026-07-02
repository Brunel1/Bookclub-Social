# Migration pour créer la table des défis quotidiens
class CreateDailyChallenges < ActiveRecord::Migration[7.0]
  def change
    create_table :daily_challenges do |t|
      t.string :title
      t.text :description
      t.integer :xp_reward
      t.string :challenge_type
      t.integer :target_value
      t.date :date
      t.timestamps
    end
    
    add_index :daily_challenges, :date
    add_index :daily_challenges, :challenge_type
  end
end
