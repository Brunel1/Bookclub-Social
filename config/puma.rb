# ============================================================================
# Configuration Puma pour BookClub Manager
# ============================================================================
# Puma est un serveur web HTTP concurrent pour Ruby
# Ce fichier configure le serveur pour l'application Sinatra
# ============================================================================

# ============================================================================
# Environnement d'exécution
# ============================================================================
environment 'development'  # Peut être: development, production, test

# ============================================================================
# Configuration de l'écoute (Host et Port)
# ============================================================================
# Utilise uniquement IPv4 pour éviter les problèmes de compatibilité
# Port 9292 est le port par défaut de Puma
bind 'tcp://127.0.0.1:9292'  # Écoute sur localhost, port 9292

# ============================================================================
# Configuration des threads
# ============================================================================
# Mode single-thread pour développement (pas de cluster)
# threads(min, max) - min: threads minimum, max: threads maximum
threads 0, 5  # 0 threads minimum, 5 threads maximum

# ============================================================================
# Configuration des workers
# ============================================================================
# workers 0 = mode single (pas de cluster de processus)
# Pour la production, utilisez workers > 0 pour le mode cluster
workers 0  # Mode single pour développement
