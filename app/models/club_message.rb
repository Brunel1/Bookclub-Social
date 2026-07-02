# Modèle ClubMessage - Messages de chat pour les clubs
class ClubMessage < ActiveRecord::Base
  belongs_to :user
  belongs_to :book_club
  
  validates :content, presence: true
  validates :user_id, presence: true
  validates :book_club_id, presence: true
end
