# 📋 GUIDE DE DÉPLOIEMENT — Workload Manager
## Supabase + Render — Étape par étape

---

## ÉTAPE 1 — Supabase (base de données)

### 1.1 Créer le projet
1. Allez sur **supabase.com** → Sign Up (gratuit)
2. **New Project** → donnez un nom : `workload-capgemini`
3. Choisissez un mot de passe pour la DB (notez-le)
4. Région : **Europe West** (Frankfurt)
5. Cliquez **Create new project** → attendez 2 min

### 1.2 Créer les tables
1. Dans votre projet Supabase → menu gauche **SQL Editor**
2. Cliquez **New Query**
3. Copiez-collez TOUT le contenu du fichier `supabase_schema.sql`
4. Cliquez **Run** (bouton vert en bas à droite)
5. Vous devez voir : "Success. No rows returned"

### 1.3 Récupérer vos clés API
1. Menu gauche → **Settings** → **API**
2. Notez ces deux valeurs :
   - **Project URL** : `https://xxxxxxxx.supabase.co`
   - **anon / public key** : `eyJhbGci...` (longue chaîne)

---

## ÉTAPE 2 — GitHub (hébergement du code)

### 2.1 Créer le repository
1. Allez sur **github.com** → Sign Up (gratuit)
2. **New repository** → nom : `workload-capgemini`
3. Cochez **Public** → **Create repository**

### 2.2 Uploader les fichiers
Glissez-déposez ces fichiers dans GitHub :
- `server.js`
- `package.json`
- `render.yaml`
- `.gitignore`
- Le dossier `public/` avec `index.html` à l'intérieur

---

## ÉTAPE 3 — Render (hébergement du site)

### 3.1 Créer le service
1. Allez sur **render.com** → Sign Up avec votre compte GitHub
2. **New** → **Web Service**
3. Connectez votre repository GitHub `workload-capgemini`
4. Paramètres :
   - **Name** : `workload-capgemini`
   - **Build Command** : `npm install`
   - **Start Command** : `node server.js`
   - **Plan** : Free

### 3.2 Ajouter les variables d'environnement
Dans Render → votre service → **Environment** → **Add Environment Variable** :

| Key | Value |
|-----|-------|
| `SUPABASE_URL` | `https://VOTRE_ID.supabase.co` |
| `SUPABASE_ANON_KEY` | `eyJhbGci...votre_clé...` |

5. Cliquez **Save Changes** → le déploiement démarre automatiquement

### 3.3 Obtenir votre URL
Après 3-5 min de déploiement, vous obtenez :
```
https://workload-capgemini.onrender.com
```

---

## ÉTAPE 4 — Partager avec l'équipe

Envoyez ce message sur Teams :

> 🚀 Notre outil Workload est en ligne !
> 
> 🔗 Lien : https://workload-capgemini.onrender.com
> 
> Pour vous connecter :
> - Prénom : votre prénom (ex: Salma)
> - Nom : votre nom (ex: BENALI)  
> - Mot de passe : prenom123 (ex: salma123)
>
> Le manager se connecte avec : Manager / CAPGEMINI / manager2026

---

## MOTS DE PASSE PAR DÉFAUT

| Conseiller | Mot de passe |
|-----------|-------------|
| Redouan | redouan123 |
| Hasnaa | hasnaa123 |
| Issa | issa123 |
| Insaf | insaf123 |
| Salma | salma123 |
| Soumia | soumia123 |
| Fatima Ezzahraa | fatima123 |
| Najoua | najoua123 |
| Mouad | mouad123 |
| Kawtar | kawtar123 |
| Chaimaa | chaimaa123 |
| Mohammed | mohammed123 |
| Zineb | zineb123 |
| Mehdi | mehdi123 |
| Loay | loay123 |
| Mouna | mouna123 |
| Zaina | zaina123 |
| Marwane | marwane123 |
| Ahlam | ahlam123 |
| Sara | sara123 |
| Khadija Bennacir | khadija123 |
| Siham | siham123 |
| Houda | houda123 |
| Youssra | youssra123 |
| Khadija Bayrouk | khadijab123 |
| Imane | imane123 |
| Salma (OF) | salmaof123 |
| Doha | doha123 |
| Basma | basma123 |
| Saad | saad123 |
| Ayoub | ayoub123 |
| **Manager** | **manager2026** |

---

## EN CAS DE PROBLÈME

**Le site met du temps à s'ouvrir la première fois ?**
→ Normal sur le plan gratuit Render, le serveur "se réveille" en ~30 sec

**Erreur de connexion ?**
→ Vérifiez que SUPABASE_URL et SUPABASE_ANON_KEY sont bien copiés dans Render

**Pour changer un mot de passe :**
→ Supabase Dashboard → Table Editor → advisors → modifier la ligne
