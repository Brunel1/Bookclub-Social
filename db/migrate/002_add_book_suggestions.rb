# ============================================================================
# Migration AddBookSuggestions - Ajout du système de suggestions de livres
# ============================================================================
# Cette migration ajoute les tables pour permettre aux membres de suggérer
# des livres pour leur club de lecture et de voter pour ces suggestions.
# ============================================================================

class AddBookSuggestions < ActiveRecord::Migration[7.0]
  def change
    # ============================================================================
    # Table book_suggestions - Suggestions de livres pour les clubs
    # ============================================================================
    create_table :book_suggestions do |t|
      t.references :book, null: false, foreign_key: true      # Livre suggéré
      t.references :book_club, null: false, foreign_key: true # Club concerné
      t.references :user, null: false, foreign_key: true      # Membre qui suggère
      t.string :status, default: 'pending'                     # Statut: pending, accepted, rejected
      t.text :reason                                          # Raison de la suggestion
      t.timestamps
    end

    # ============================================================================
    # Table suggestion_votes - Votes pour les suggestions
    # ============================================================================
    create_table :suggestion_votes do |t|
      t.references :book_suggestion, null: false, foreign_key: true # Suggestion concernée
      t.references :user, null: false, foreign_key: true            # Membre qui vote
      t.string :vote_type, default: 'up'                            # Type de vote: up, down
      t.timestamps
    end
  end
end
