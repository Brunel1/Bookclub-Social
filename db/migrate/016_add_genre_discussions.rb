# ============================================================================
# Migration AddGenreDiscussions - Ajout des groupes de discussion par genre
# ============================================================================
# Cette migration ajoute les tables pour les discussions par genre:
# - genre_discussions: Discussions par genre littéraire
# - genre_discussion_messages: Messages dans les discussions
# ============================================================================

class AddGenreDiscussions < ActiveRecord::Migration[7.0]
  def change
    create_table :genre_discussions do |t|
      t.string :genre, null: false
      t.string :name, null: false
      t.text :description
      t.references :creator, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end
    
    create_table :genre_discussion_messages do |t|
      t.references :genre_discussion, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.timestamps
    end
  end
end
