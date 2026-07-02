# ============================================================================
# Rakefile pour BookClub Manager
# ============================================================================
# Ce fichier définit les tâches Rake pour la gestion de la base de données
# Rake est un outil de construction de tâches pour Ruby (similaire à Make)
# ============================================================================

# Charge la gem sinatra-activerecord qui fournit les tâches de base de données
require 'sinatra/activerecord/rake'

# ============================================================================
# Espace de noms db pour les tâches de base de données
# ============================================================================
namespace :db do
  # Tâche de chargement de la configuration
  # Cette tâche charge le fichier principal de l'application avant d'exécuter les migrations
  task :load_config do
    require_relative 'app'  # Charge le fichier principal app.rb (renommé de application.rb)
  end
end
