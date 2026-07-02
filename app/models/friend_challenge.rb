# Modèle FriendChallenge - Défis entre amis
class FriendChallenge < ActiveRecord::Base
  belongs_to :challenger, class_name: 'User'
  belongs_to :challenged, class_name: 'User'
  
  validates :challenger_id, presence: true
  validates :challenged_id, presence: true
  validates :title, presence: true
  validates :target_books, presence: true, numericality: { greater_than: 0 }
  validates :end_date, presence: true
  validates :status, inclusion: { in: ['pending', 'accepted', 'declined', 'completed', 'expired'] }
end
