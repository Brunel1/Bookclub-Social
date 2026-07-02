# Modèle Follow - Abonnements entre utilisateurs
class Follow < ActiveRecord::Base
  belongs_to :follower, class_name: 'User'
  belongs_to :following, class_name: 'User'
  
  validates :follower_id, presence: true
  validates :following_id, presence: true
  validates :follower_id, uniqueness: { scope: :following_id }
  
  validate :not_self_follow
  
  private
  
  def not_self_follow
    errors.add(:following_id, "ne peut pas s'abonner à soi-même") if follower_id == following_id
  end
end
