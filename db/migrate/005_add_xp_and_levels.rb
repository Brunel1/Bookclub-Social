# ============================================================================
# Migration AddXpAndLevels - Ajout du système de niveaux et XP
# ============================================================================
# Cette migration ajoute les champs nécessaires pour la gamification:
# - xp: points d'expérience accumulés
# - level: niveau actuel de l'utilisateur
# ============================================================================

class AddXpAndLevels < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :xp, :integer, default: 0
    add_column :users, :level, :integer, default: 1
  end
end
