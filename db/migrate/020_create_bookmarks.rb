# Migration pour créer la table des bookmarks (marque-pages)
class CreateBookmarks < ActiveRecord::Migration[7.0]
  def change
    create_table :bookmarks do |t|
      t.integer :user_id, null: false
      t.integer :book_id, null: false
      t.integer :page_number
      t.text :note
      t.timestamps
    end
    
    add_index :bookmarks, :user_id
    add_index :bookmarks, :book_id
    add_index :bookmarks, [:user_id, :book_id]
  end
end
