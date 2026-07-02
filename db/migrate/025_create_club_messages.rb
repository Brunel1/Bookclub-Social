# Migration pour créer la table des messages de club
class CreateClubMessages < ActiveRecord::Migration[7.0]
  def change
    create_table :club_messages do |t|
      t.integer :user_id, null: false
      t.integer :book_club_id, null: false
      t.text :content
      t.timestamps
    end
    
    add_index :club_messages, :user_id
    add_index :club_messages, :book_club_id
    add_index :club_messages, :created_at
  end
end
