# Migration pour créer la table des commentaires sur les critiques
class CreateReviewComments < ActiveRecord::Migration[7.0]
  def change
    create_table :review_comments do |t|
      t.text :content, null: false
      t.references :review, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    
    add_index :review_comments, [:review_id, :created_at]
  end
end
