# Modèle Bookmark - Marque-pages pour les livres
class Bookmark < ActiveRecord::Base
  belongs_to :user
  belongs_to :book
  
  validates :user_id, presence: true
  validates :book_id, presence: true
  validates :user_id, uniqueness: { scope: :book_id }
end
