# ============================================================================
# Configuration Rack pour BookClub Manager
# ============================================================================
# Ce fichier configure le serveur web pour l'application Sinatra
# Rack est une interface Ruby pour les serveurs web
# ============================================================================

# Charge Rubygems pour la gestion des gems
require 'rubygems'
# Charge Bundler pour gérer les dépendances du projet
require 'bundler/setup'
# Charge le fichier principal de l'application (app.rb)
require './app'  # Pointe vers le fichier principal de l'application

# Lance l'application Sinatra via Rack
run Sinatra::Application
