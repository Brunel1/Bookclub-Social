# ============================================================================
# Modèle UserChallenge - Participation d'un utilisateur à un défi
# ============================================================================
# Représente la participation d'un utilisateur à un défi hebdomadaire avec:
# - Progression actuelle
# - Statut de complétion
# - Date de complétion
# ============================================================================

class UserChallenge < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user
  belongs_to :weekly_challenge

  # ============================================================================
  # Validations
  # ============================================================================
  validates :user_id, presence: true
  validates :weekly_challenge_id, presence: true
  validates :progress, numericality: { greater_than_or_equal_to: 0 }
  
  # Un utilisateur ne peut participer qu'une fois à un défi
  validates :user_id, uniqueness: { scope: :weekly_challenge_id }
  
  # ============================================================================
  # Méthodes
  # ============================================================================
  
  # Met à jour la progression et vérifie si le défi est complété
  def update_progress(amount)
    self.progress += amount
    check_completion
    save
  end
  
  # Vérifie si le défi est complété
  def check_completion
    if progress >= weekly_challenge.target_value && !completed
      self.completed = true
      self.completed_at = Time.now
      # Donner la récompense en XP
      user.add_xp(weekly_challenge.xp_reward)
    end
  end
  
  # Pourcentage de progression
  def progress_percentage
    return 0 if weekly_challenge.target_value.zero?
    [(progress.to_f / weekly_challenge.target_value * 100).to_i, 100].min
  end
end
