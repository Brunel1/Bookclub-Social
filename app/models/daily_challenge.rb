# Modèle DailyChallenge - Défis quotidiens
class DailyChallenge < ActiveRecord::Base
  validates :title, presence: true
  validates :description, presence: true
  validates :xp_reward, presence: true
  validates :challenge_type, presence: true
  validates :target_value, presence: true
  
  # Types de défis
  TYPES = %w[read_books write_reviews join_clubs complete_quiz reading_streak]
  
  # Générer des défis quotidiens automatiquement
  def self.generate_daily_challenges
    today = Date.today
    
    # Ne pas générer si des défis existent déjà pour aujourd'hui
    return if where(date: today).any?
    
    challenges = [
      {
        title: "Liseur du jour",
        description: "Lisez 1 livre aujourd'hui",
        xp_reward: 30,
        challenge_type: "read_books",
        target_value: 1,
        date: today
      },
      {
        title: "Critique avisée",
        description: "Écrivez 2 critiques aujourd'hui",
        xp_reward: 25,
        challenge_type: "write_reviews",
        target_value: 2,
        date: today
      },
      {
        title: "Social butterfly",
        description: "Rejoignez 1 club de lecture",
        xp_reward: 20,
        challenge_type: "join_clubs",
        target_value: 1,
        date: today
      },
      {
        title: "Quiz Master",
        description: "Complétez 1 quiz",
        xp_reward: 15,
        challenge_type: "complete_quiz",
        target_value: 1,
        date: today
      },
      {
        title: "Streak Keeper",
        description: "Maintenez votre streak de lecture",
        xp_reward: 20,
        challenge_type: "reading_streak",
        target_value: 1,
        date: today
      }
    ]
    
    challenges.each { |challenge| create(challenge) }
  end
end
