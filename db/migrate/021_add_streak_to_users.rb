# Migration pour ajouter les champs de streak aux utilisateurs
class AddStreakToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :current_streak, :integer, default: 0
    add_column :users, :best_streak, :integer, default: 0
    add_column :users, :last_reading_date, :date
  end
end
