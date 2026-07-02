# ============================================================================
# Modèle BookClub - Club de lecture
# ============================================================================
# Représente un club de lecture avec:
# - Nom et description
# - Créateur du club
# - Membres avec leurs rôles
# - Livres lus collectivement
# ============================================================================

class BookClub < ActiveRecord::Base
  # ============================================================================
  # Relations
  # ============================================================================
  belongs_to :creator, class_name: 'User'  # Créateur du club (référence au modèle User)
  has_many :memberships           # Membres du club (table de jonction)
  has_many :members, through: :memberships, source: :user  # Accès direct aux membres
  has_many :readings             # Lectures organisées par le club
  has_many :books, through: :readings  # Livres lus par le club
  has_many :club_events, dependent: :destroy  # Événements du club
  has_many :club_messages, dependent: :destroy  # Messages de chat du club

  # ============================================================================
  # Validations
  # ============================================================================
  validates :name, presence: true  # Nom du club obligatoire

  # ============================================================================
  # Méthodes pour l'XP collectif du club
  # ============================================================================
  
  # Ajoute de l'XP au club
  def add_club_xp(amount)
    self.club_xp += amount
    check_club_level_up
    save
  end
  
  # Vérifie si le club doit monter de niveau
  def check_club_level_up
    xp_needed = club_xp_for_next_level
    while self.club_xp >= xp_needed && self.club_level < 10
      self.club_xp -= xp_needed
      self.club_level += 1
      xp_needed = club_xp_for_next_level
    end
  end
  
  # XP nécessaire pour le prochain niveau de club
  def club_xp_for_next_level
    500 * self.club_level
  end
  
  # Pourcentage de progression vers le prochain niveau de club
  def club_level_progress
    return 0 if club_level >= 10
    [(self.club_xp.to_f / club_xp_for_next_level) * 100, 100].min.to_i
  end
  
  # Titre du niveau actuel du club
  def club_level_title
    case club_level
    when 1 then "Club Débutant"
    when 2 then "Club Apprivoisé"
    when 3 then "Club Passionné"
    when 4 then "Club Expert"
    when 5 then "Club Maître"
    when 6 then "Club Grand Maître"
    when 7 then "Club Légendaire"
    when 8 then "Club Mythique"
    when 9 then "Club Divin"
    when 10 then "Club Ultime"
    else "Club Débutant"
    end
  end
end
