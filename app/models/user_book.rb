# ============================================================================
# Modèle UserBook - Relation entre un utilisateur et un livre
# ============================================================================
# Représente la relation many-to-many entre utilisateurs et livres avec:
# - Note de l'utilisateur (1-5 étoiles)
# - Statut de lecture (à lire, en cours, lu)
# - Critique personnelle
# ============================================================================

class UserBook < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :user  # Utilisateur qui a noté/lu le livre
  belongs_to :book  # Livre noté/lu par l'utilisateur

  # ============================================================================
  # Validations
  # ============================================================================
  # La note doit être entre 1 et 5, mais peut être nil (pas encore noté)
  validates :rating, inclusion: { in: 1..5 }, allow_nil: true
  # Le statut doit être l'une des trois valeurs autorisées
  validates :status, inclusion: { in: %w[to_read reading read] }
  # Un utilisateur ne peut avoir qu'une seule relation avec un livre donné
  validates :user_id, uniqueness: { scope: :book_id }
  
  # ============================================================================
  # Méthodes pour la progression par chapitre
  # ============================================================================
  
  # Mettre à jour la progression par chapitre
  def update_chapter_progress(chapter_number, total_chapters)
    self.current_chapter = chapter_number
    self.chapter_progress = total_chapters > 0 ? ((chapter_number.to_f / total_chapters) * 100).round(2) : 0
    save
  end
  
  # Calculer la progression estimée en pourcentage
  def estimated_progress
    return 0 unless page_count && book.page_count
    ((page_count.to_f / book.page_count) * 100).round(2)
  end
end
