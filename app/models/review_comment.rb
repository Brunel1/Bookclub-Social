# Modèle ReviewComment - Commentaires sur les critiques
class ReviewComment < ActiveRecord::Base
  belongs_to :review
  belongs_to :user
  
  validates :content, presence: true
  validates :review, presence: true
  validates :user, presence: true
end
