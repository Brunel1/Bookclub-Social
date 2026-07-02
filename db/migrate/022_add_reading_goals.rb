# Migration pour ajouter les objectifs de lecture
class AddReadingGoals < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :monthly_reading_goal, :integer, default: 2
    add_column :users, :yearly_reading_goal, :integer, default: 24
  end
end
