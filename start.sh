#!/bin/bash

# ============================================================================
# Script de démarrage pour BookClub Manager
# ============================================================================
# Ce script automatise le démarrage de l'application:
# - Configure le PATH pour les gems locaux
# - Installe les dépendances si nécessaire
# - Exécute les migrations de base de données
# - Lance le serveur avec rechargement automatique
# ============================================================================

echo "🚀 Démarrage de BookClub Manager..."

# ============================================================================
# Configuration du PATH pour les gems locaux
# ============================================================================
# Ajoute le dossier des gems locaux au PATH pour utiliser les gems installés par l'utilisateur
export PATH="$HOME/.local/share/gem/ruby/3.3.0/bin:$PATH"

# ============================================================================
# Installation des dépendances
# ============================================================================
# Vérifie si les dépendances sont installées, sinon les installe
if ! bundle check > /dev/null 2>&1; then
    echo "📦 Installation des dépendances..."
    bundle install
fi

# ============================================================================
# Migrations de base de données
# ============================================================================
# Exécute les migrations pour mettre à jour le schéma de la base de données
echo "🗄️ Exécution des migrations..."
bundle exec rake db:migrate

# ============================================================================
# Démarrage du serveur
# ============================================================================
# Lance le serveur Puma avec rerun pour le rechargement automatique
# rerun surveille les fichiers .rb, .erb et .yml et redémarre le serveur lors des modifications
# Utilise le fichier de configuration Puma personnalisé (config/puma.rb)
echo "✅ Serveur démarré sur http://127.0.0.1:9292"
bundle exec rerun --pattern "**/*.{rb,erb,yml}" -- bundle exec puma -C config/puma.rb
