# Migration pour créer la table des défis entre amis
class CreateFriendChallenges < ActiveRecord::Migration[7.0]
  def change
    create_table :friend_challenges do |t|
      t.integer :challenger_id, null: false
      t.integer :challenged_id, null: false
      t.string :title
      t.text :description
      t.integer :target_books
      t.date :end_date
      t.string :status, default: 'pending'
      t.timestamps
    end
    
    add_index :friend_challenges, :challenger_id
    add_index :friend_challenges, :challenged_id
  end
end
