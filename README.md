# BookClub Manager 📚

Réseau social de lecteurs avec moteur de recommandation, quiz littéraire et système de gamification.

## 📝 Aperçu du Projet

BookClub Manager est une application web complète développée en Ruby/Sinatra permettant aux passionnés de lecture de:
- Gérer leur bibliothèque personnelle
- Rejoindre des clubs de lecture
- Participer à des quiz littéraires
- Découvrir de nouvelles recommandations
- Gagner des badges et progresser dans des niveaux

## 🎯 Fonctionnalités

### Gestion des Utilisateurs
- Inscription et authentification sécurisée
- Profil utilisateur avec statistiques
- Gestion des lectures personnelles

### Catalogue de Livres
- Recherche et exploration de livres
- Notation et critiques
- Suivi de progression (à lire, en cours, lu)

### Clubs de Lecture
- Création et gestion de clubs
- Rejoindre des clubs existants
- Gestion des rôles (admin, modérateur, membre)
- Sélection de lectures communes

### Moteur de Recommandation
- Algorithm "naïf" basé sur les notes des utilisateurs
- "Les lecteurs qui ont aimé ce livre ont aussi aimé..."
- Recommandations personnalisées

### Quiz de Culture Littéraire
- Questions générées aléatoirement à partir de citations
- Système de scoring
- Historique des quiz joués

### Système de Gamification
- Badges automatiques (Lecteur Débutant, Critique Assidu, Quiz Master, etc.)
- Attribution basée sur les actions des utilisateurs
- Affichage des badges sur le profil

## 🛠️ Stack Technique

- **Backend**: Sinatra (Ruby)
- **Base de données**: SQLite
- **ORM**: ActiveRecord
- **Authentification**: BCrypt
- **Frontend**: ERB templates avec CSS intégré

## � Démarrage Rapide

### Méthode 1: Script de démarrage (Recommandé)
```bash
./start.sh
```

### Méthode 2: Commande manuelle
```bash
# Définir le PATH pour les gems locaux
export PATH="$HOME/.local/share/gem/ruby/3.3.0/bin:$PATH"

# Installer les dépendances
bundle install

# Exécuter les migrations
bundle exec rake db:migrate

# Lancer le serveur
bundle exec rerun rackup -p 4567
```

### Méthode 3: Mode simple (sans rechargement automatique)
```bash
export PATH="$HOME/.local/share/gem/ruby/3.3.0/bin:$PATH"
bundle install
bundle exec rake db:migrate
ruby app.rb
```

L'application sera disponible sur **http://localhost:4567**

## �📦 Installation

### Prérequis
- Ruby 3.0+
- Bundler

### Étapes d'installation

1. Cloner le repository
```bash
cd bookclub_manager
```

2. Installer les dépendances
```bash
bundle install
```

3. Créer et initialiser la base de données
```bash
mkdir -p db
bundle exec rake db:create_migration NAME=create_schema
# Copiez le contenu de db/migrate/001_create_schema.rb dans le fichier de migration créé
bundle exec rake db:migrate
```

4. Charger les données de test
```bash
ruby db/seeds.rb
```

5. Lancer l'application
```bash
ruby app.rb
```

L'application sera disponible sur http://localhost:4567

## 👤 Utilisateur de Test

Un utilisateur de test est créé automatiquement:
- Email: test@example.com
- Mot de passe: password123

## 📚 Structure de la Base de Données

### Tables principales
- **users**: Informations des utilisateurs
- **books**: Catalogue de livres
- **book_clubs**: Clubs de lecture
- **memberships**: Relation users ↔ book_clubs
- **user_books**: Relation users ↔ books avec notes et critiques
- **readings**: Livres lus par les clubs
- **quotes**: Citations pour les quiz
- **badges**: Badges disponibles
- **user_badges**: Badges obtenus par les utilisateurs
- **quiz_attempts**: Historique des quiz

## 🎮 Fonctionnalités Clés

### Moteur de Recommandation
Le moteur de recommandation utilise une approche collaborative simple:
```sql
SELECT books.*, COUNT(*) as common_readers
FROM books
JOIN user_books ON books.id = user_books.book_id
WHERE user_books.user_id IN (
  SELECT user_id FROM user_books 
  WHERE book_id = ? AND rating >= 4
)
AND user_books.rating >= 4
AND books.id != ?
GROUP BY books.id
ORDER BY common_readers DESC
LIMIT 10
```

### Système de Badges
Les badges sont attribués automatiquement via le service `BadgeService`:
- **books_read**: Nombre de livres lus
- **reviews_written**: Nombre de critiques rédigées
- **clubs_joined**: Nombre de clubs rejoints
- **quiz_score**: Score total aux quiz

### Quiz Littéraire
Les questions sont générées aléatoirement:
1. Sélection d'une citation aléatoire
2. 3 distracteurs (livres différents)
3. L'utilisateur doit identifier le livre d'origine

## 🚀 Développement

### Ajouter de nouvelles fonctionnalités

1. **Créer un modèle**: Ajouter un fichier dans `app/models/`
2. **Créer une migration**: Ajouter un fichier dans `db/migrate/`
3. **Ajouter des routes**: Modifier `app.rb`
4. **Créer des vues**: Ajouter des fichiers dans `views/`

### Tester l'application

```bash
# Lancer en mode développement avec auto-reload
bundle exec rerun ruby app.rb
```

## 📝 Routes Principales

| Route | Description |
|-------|-------------|
| GET / | Page d'accueil |
| GET /login | Formulaire de connexion |
| POST /login | Connexion |
| GET /register | Formulaire d'inscription |
| POST /register | Inscription |
| GET /logout | Déconnexion |
| GET /dashboard | Dashboard utilisateur |
| GET /books | Liste des livres |
| GET /books/:id | Détails d'un livre |
| POST /books/:id/rate | Noter un livre |
| GET /book_clubs | Liste des clubs |
| GET /book_clubs/:id | Détails d'un club |
| POST /book_clubs | Créer un club |
| POST /book_clubs/:id/join | Rejoindre un club |
| GET /quiz | Quiz littéraire |
| POST /quiz/answer | Soumettre une réponse |
| GET /recommendations | Recommandations personnalisées |
| GET /badges | Liste des badges |

## 🎨 Personnalisation

### Modifier le design
Le CSS est intégré dans `views/layout.erb`. Vous pouvez modifier:
- Les couleurs (gradient principal: #667eea → #764ba2)
- Les styles des cartes
- La mise en page

### Ajouter des badges
Modifier `db/seeds.rb` pour ajouter de nouveaux badges:
```ruby
{ name: 'Nouveau Badge', description: 'Description', icon_url: '🎖️', condition_type: 'books_read', condition_value: 100 }
```

## 📊 Statistiques

Après le seeding:
- 15 livres
- 8 citations pour quiz
- 7 badges
- 3 clubs de lecture
- 1 utilisateur de test

## 🔒 Sécurité

- Mots de passe hachés avec BCrypt
- Protection CSRF via sessions
- Validation des entrées utilisateur
- SQL injection prevention via ActiveRecord

## 📄 Licence

Ce projet est créé à des fins éducatives dans le cadre du cours "Base de Données Approfondies".

## 👨‍💻 Auteur

**Développeur**: Hervé Brunel

## 📞 Support et Contact

Pour toute question ou problème concernant le projet:

- **Téléphone**: +261 32 25 410 02
- **GitHub**: https://github.com/Brunel1
- **Issues**: Ouvrez une issue sur le dépôt GitHub pour signaler un bug ou proposer une fonctionnalité

---

**Note**: Pour la production, veuillez:
- Changer le `SESSION_SECRET` dans `app.rb`
- Utiliser une base de données PostgreSQL pour plus de scale
- Ajouter des tests unitaires et d'intégration
- Configurer HTTPS
- Implémenter la validation d'email
