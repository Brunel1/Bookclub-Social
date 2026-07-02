# Guide de Contribution - BookClub Manager

Merci de votre intérêt pour contribuer au projet BookClub Manager !

## 📋 Comment Contribuer

### Signaler un Bug
1. Vérifiez que le bug n'a pas déjà été signalé
2. Créez une nouvelle issue avec:
   - Un titre descriptif
   - Les étapes pour reproduire le bug
   - Le comportement attendu vs le comportement observé
   - Votre environnement (Ruby version, OS, etc.)

### Proposer une Fonctionnalité
1. Vérifiez que la fonctionnalité n'a pas déjà été proposée
2. Créez une nouvelle issue avec:
   - Une description détaillée de la fonctionnalité
   - Le cas d'usage
   - Des maquettes ou exemples si applicable

### Soumettre du Code
1. Fork le repository
2. Créez une branche pour votre fonctionnalité (`git checkout -b feature/ma-fonctionnalite`)
3. Commitez vos changements (`git commit -m 'Ajout de ma fonctionnalité'`)
4. Pushez vers la branche (`git push origin feature/ma-fonctionnalite`)
5. Ouvrez une Pull Request

## 🎯 Normes de Code

### Style de Code
- Utilisez des commentaires en français pour chaque ligne de code
- Suivez le style de code existant (indentation, espacement)
- Nommez vos variables et méthodes de manière descriptive en anglais
- Ajoutez des commentaires de bloc pour les sections importantes

### Structure des Fichiers
- **Modèles**: `app/models/` - Un fichier par modèle
- **Contrôleurs**: `app/controllers/` - Un fichier par contrôleur
- **Vues**: `views/` - Organisées par ressource)
- **Migrations**: `db/migrate/` - Avec timestamp
- **Services**: `app/services/` - Pour la logique métier complexe

### Commentaires
Chaque ligne de code doit être commentée en français:
```ruby
# Charge la gem sinatra pour le framework web
require 'sinatra'

# Définit la route pour la page d'accueil
get '/' do
  erb :home  # Affiche le template home.erb
end
```

## 🧪 Tests

### Exécuter les Tests
```bash
bundle exec rspec
```

### Ajouter des Tests
- Chaque nouvelle fonctionnalité doit inclure des tests
- Utilisez RSpec pour les tests unitaires
- Visez une couverture de code > 80%

## 📝 Documentation

### Mise à jour du README
Si vous ajoutez une fonctionnalité majeure, mettez à jour le README.md avec:
- Une description de la fonctionnalité
- Des exemples d'utilisation
- Les routes API concernées

### Commentaires de Code
- Commentez chaque méthode avec son but
- Expliquez les algorithmes complexes
- Documentez les paramètres et valeurs de retour

## 🔄 Processus de Review

### Critères d'Acceptation
- Le code suit les normes de style
- Les commentaires sont en français et clairs
- Les tests passent
- La documentation est mise à jour
- Pas de données sensibles dans le code

### Feedback
Soyez constructif dans vos reviews. Respectez les opinions des autres contributeurs.

## 🚀 Développement Local

### Configuration
1. Clonez le repository
2. Copiez `.env.example` en `.env` et configurez les variables
3. Installez les dépendances: `bundle install`
4. Exécutez les migrations: `bundle exec rake db:migrate`
5. Lancez le serveur: `./start.sh`

### Débogage
- Utilisez les logs dans `logs/` pour le débogage
- Le système de logging enregistre les erreurs dans `logs/errors.log`
- Les activités utilisateur sont dans `logs/activities.log`

## 📧 Contact

Pour toute question, contactez l'équipe du projet via les issues du repository.

---

**Merci de contribuer à BookClub Manager !** 📚
