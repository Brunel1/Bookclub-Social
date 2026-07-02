# Migration pour ajouter les badges saisonniers
class AddSeasonalBadges < ActiveRecord::Migration[7.0]
  def change
    add_column :badges, :is_seasonal, :boolean, default: false
    add_column :badges, :season, :string
    add_column :badges, :year, :integer
  end
end
