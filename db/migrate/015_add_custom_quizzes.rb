# ============================================================================
# Migration AddCustomQuizzes - Ajout du système de quiz personnalisés
# ============================================================================
# Cette migration ajoute les tables pour les quiz personnalisés:
# - custom_quizzes: Quiz créés par les utilisateurs
# - custom_quiz_questions: Questions des quiz personnalisés
# ============================================================================

class AddCustomQuizzes < ActiveRecord::Migration[7.0]
  def change
    create_table :custom_quizzes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.string :category
      t.integer :difficulty, default: 1
      t.boolean :is_public, default: false
      t.timestamps
    end
    
    create_table :custom_quiz_questions do |t|
      t.references :custom_quiz, null: false, foreign_key: true
      t.text :question, null: false
      t.string :option_a, null: false
      t.string :option_b, null: false
      t.string :option_c, null: false
      t.string :option_d, null: false
      t.string :correct_answer, null: false
      t.timestamps
    end
    
    # Pas d'index pour éviter les problèmes SQLite
  end
end
