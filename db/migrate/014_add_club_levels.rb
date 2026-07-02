# ============================================================================
# Migration AddClubLevels - Ajout des niveaux de club XP collectif
# ============================================================================
# Cette migration ajoute les champs pour les niveaux de club:
# - club_xp: XP collectif du club
# - club_level: Niveau du club
# ============================================================================

class AddClubLevels < ActiveRecord::Migration[7.0]
  def change
    add_column :book_clubs, :club_xp, :integer, default: 0
    add_column :book_clubs, :club_level, :integer, default: 1
  end
end
