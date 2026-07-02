# ============================================================================
# Modèle QuizAttempt - Tentative de quiz
# ============================================================================
# Représente une tentative de quiz par un utilisateur avec:
# - Référence à l'utilisateur
# - Score obtenu
# - Nombre total de questions
# - Date de la tentative
# ============================================================================

class QuizAttempt < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user  # Utilisateur qui a tenté le quiz
end
