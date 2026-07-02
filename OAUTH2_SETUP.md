# Guide de Configuration OAuth2 pour BookClub Manager

## Étape 1: Configuration Google OAuth2

### 1. Créer un projet Google Cloud
1. Allez sur https://console.cloud.google.com/
2. Cliquez sur "Sélectionner un projet" → "Nouveau projet"
3. Nommez le projet "BookClub Manager"
4. Cliquez sur "Créer"

### 2. Activer l'API Google+
1. Dans le menu, allez dans "API et services" → "Bibliothèque"
2. Recherchez "Google+ API" ou "Google Identity"
3. Cliquez sur "Activer"

### 3. Créer des identifiants OAuth 2.0
1. Allez dans "API et services" → "Identifiants"
2. Cliquez sur "Créer des identifiants" → "ID client OAuth"
3. Type d'application: "Application web"
4. Nom: "BookClub Manager Web"
5. URI de redirection autorisés:
   - `http://localhost:9292/auth/google_oauth2/callback`
   - `http://127.0.0.1:9292/auth/google_oauth2/callback`
6. Cliquez sur "Créer"

### 4. Copier les clés
- Copiez l'ID client (GOOGLE_CLIENT_ID)
  votre_google_client_id

- Copiez la clé secrète client (GOOGLE_CLIENT_SECRET)
  votre_google_client_secret

## Étape 2: Configuration Facebook OAuth2

### 1. Créer une application Facebook
1. Allez sur https://developers.facebook.com/
2. Cliquez sur "Démarrer" → "Créer une application"
3. Choisissez "Consommateur" ou "Entreprise"
4. Nommez l'application "BookClub Manager"
5. Cliquez sur "Créer une application"

### 2. Configurer Facebook Login
1. Dans le tableau de bord, cliquez sur "Ajouter un produit" → "Facebook Login"
2. Cliquez sur "Configurer"
3. URI de redirection OAuth valides:
   - `http://localhost:9292/auth/facebook/callback`
   - `http://127.0.0.1:9292/auth/facebook/callback`
4. Cliquez sur "Enregistrer"

### 3. Obtenir les clés
1. Allez dans "Paramètres" → "Basique"
2. Copiez l'ID de l'application (FACEBOOK_APP_ID)
3. Copiez la clé secrète de l'application (FACEBOOK_APP_SECRET)

## Étape 3: Configurer le fichier .env

1. Ouvrez le fichier `.env` dans le dossier du projet
2. Remplacez les valeurs vides par vos clés:

```env
GOOGLE_CLIENT_ID=votre_google_client_id_ici
GOOGLE_CLIENT_SECRET=votre_google_client_secret_ici
FACEBOOK_APP_ID=votre_facebook_app_id_ici
FACEBOOK_APP_SECRET=votre_facebook_app_secret_ici
CALLBACK_URL=http://localhost:9292
```

3. Sauvegardez le fichier

## Étape 4: Redémarrer l'application

```bash
cd ~/Bureau/SGBD/bookclub_manager
./start.sh
```

## Étape 5: Tester la connexion

1. Ouvrez http://localhost:9292 dans votre navigateur
2. Cliquez sur "Connexion" ou "Inscription"
3. Cliquez sur "Se connecter avec Google" ou "Se connecter avec Facebook"
4. Vous serez redirigé vers la page de connexion OAuth2
5. Après authentification, vous serez redirigé vers l'application

## Dépannage

### Erreur: "redirect_uri_mismatch"
- Vérifiez que l'URL de redirection dans la console Google/Facebook correspond exactement à `http://localhost:9292/auth/google_oauth2/callback` ou `http://localhost:9292/auth/facebook/callback`

### Erreur: "invalid_client"
- Vérifiez que GOOGLE_CLIENT_ID et GOOGLE_CLIENT_SECRET sont corrects dans le fichier .env

### Erreur: "access_denied"
- L'utilisateur a refusé l'autorisation. Réessayez et acceptez les permissions.

### Port différent
Si vous utilisez un port différent de 9292, modifiez:
- Le fichier .env: `CALLBACK_URL=http://localhost:VOTRE_PORT`
- Les URI de redirection dans les consoles Google/Facebook

## Sécurité

⚠️ **IMPORTANT:**
- Ne commitez JAMAIS le fichier `.env` dans Git
- Le fichier `.env` est déjà dans `.gitignore`
- Utilisez des clés différentes pour le développement et la production
- En production, utilisez des variables d'environnement du serveur
