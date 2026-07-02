# ============================================================================
# Migration AddClubEvents - Ajout des événements de clubs
# ============================================================================
# Cette migration ajoute la table pour les événements de clubs:
# - club_events: Événements organisés par les clubs
# ============================================================================

class AddClubEvents < ActiveRecord::Migration[7.0]
  def change
    create_table :club_events do |t|
      t.references :book_club, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.datetime :event_date, null: false
      t.string :location
      t.integer :max_participants
      t.timestamps
    end
    
    create_table :club_event_participants do |t|
      t.references :club_event, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
  end
end
