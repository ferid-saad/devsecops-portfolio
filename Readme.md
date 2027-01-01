# Portfolio & CV DevSecOps — Ferid Saad (Next.js 15)

Ce projet est une réinterprétation moderne et interactive du CV de **Ferid Saad** (initialement réalisé en HTML/CSS/JS dans le cadre du TP1 Déploiement & CI/CD), entièrement reconstruite avec **Next.js 15**, **React 19**, **TypeScript** et un design system **Vanilla CSS** ultra-moderne avec mode sombre/clair, terminal interactif et conteneurisation Docker DevSecOps.

> Suivi du plan complet (étapes 1 à 311) : [docs/SUIVI-PLAN.md](docs/SUIVI-PLAN.md)

---

## 🌟 Points Forts & Fonctionnalités

- ⚡ **Next.js 15 & React 19 (App Router)** : Performance optimale, rendu hybride et architecture composable.
- 🎨 **Design Moderne & Glassmorphism** : Palette soignée inspirée du thème original (Cyan/Teal néon et ardoise sombre), typographies *Space Grotesk* et *Plus Jakarta Sans*.
- 🌓 **Mode Sombre / Clair Instantané** : Détection automatique des préférences système et mémorisation dans le `localStorage`.
- 💻 **Terminal DevSecOps Interactif** :
  - Simulation d'un shell Linux en ligne de commande.
  - Commandes disponibles : `whoami`, `skills`, `projects`, `docker run cv`, `contact`, `clear`.
  - Puces cliquables pour exécuter des commandes en un clic.
- 🗂️ **Filtrage Dynamique des Projets** : Catégories *DevSecOps & CI/CD*, *Robotique & IoT*, *Systèmes & Réseaux*, *Web & Bases de données*.
- ⏱️ **Parcours & Frise Chronologique** :
  - 24 ans d'expérience dans l'enseignement technique (2002 - 2026).
  - Diplômes (Licence ISET Tozeur 2025, CAPES 2002, Sup'Com 2001, Monastir 2000, Bac 1995).
  - Certifications (Robotique 2018, Windows Server & SQL Server 2001).
- 🖨️ **Impression & Export PDF Optimisé** : Feuilles de styles `@media print` dédiées pour générer un CV papier ou PDF net et épuré.
- 📬 **Formulaire de Contact & Copie Rapide** : Copie en un clic des coordonnées (téléphone, email) avec notification toast et animation de confettis.

---

## 🚀 Démarrage Rapide en Local

### Prérequis
- **Node.js** >= 22.x (testé sur v24.x)
- **npm** ou **yarn** / **pnpm**

### Installation et Lancement
```bash
# 1. Cloner le dépôt
git clone https://github.com/ferid-saad/devsecops-portfolio.git
cd devsecops-portfolio

# 2. Installer les dépendances
npm install

# 3. Lancer le serveur de développement
npm run dev
```

Accédez à l'application dans votre navigateur sur [http://localhost:3000](http://localhost:3000).

### Build de Production
```bash
npm run build
npm run start
```

---

## 🐳 Déploiement Conteneurisé avec Docker

Conformément à la philosophie DevSecOps du TP1, le projet comprend un `Dockerfile` multi-stage sécurisé et optimisé pour Next.js (sortie `standalone`) et un fichier `docker-compose.yml`.

### Caractéristiques de Sécurité :
- **Image de base minimale** : Alpine Linux (`node:24-alpine`) pour minimiser la surface d'attaque.
- **Utilisateur non-privilégié** : Exécution sous l'utilisateur système `nextjs` (UID 1001), sans aucun privilège root.
- **Healthcheck actif** : `wget -qO- http://localhost:8080/ || exit 1` testé toutes les 30 secondes.
- **Option no-new-privileges** activée dans Compose.

### 1. Lancement via Docker Compose
```bash
cp .env.example .env   # puis choisir un mot de passe PostgreSQL
docker compose up -d --build
```

Vérifiez le statut du conteneur :
```bash
docker compose ps
```

L'application est accessible sur [http://localhost:3000](http://localhost:3000).

### 2. Lancement manuel avec Docker CLI
```bash
# Construction de l'image
docker build -t portfolio-nextjs .

# Lancement du conteneur en arrière-plan sur le port 8081
docker run -d --name cv-nextjs -p 8081:8080 --restart unless-stopped portfolio-nextjs
```

---

## 📁 Architecture du Projet

```
TP1-Dep-App-CI-CD/
├── app/
│   ├── globals.css          # Design system, variables CSS, glassmorphism, responsive & print
│   ├── layout.tsx           # Layout racine, métadonnées SEO, script anti-flicker thème
│   └── page.tsx             # Page principale assemblant les composants
├── components/
│   ├── Navbar.tsx           # Barre de navigation, bascule de thème, impression
│   ├── Hero.tsx             # Carte profil, statistiques, actions rapides, copie directe
│   ├── DevSecOpsTerminal.tsx# Terminal shell interactif (commandes Docker, whoami, etc.)
│   ├── SkillsMatrix.tsx     # Matrice des compétences avec barres de progression
│   ├── ProjectsSection.tsx  # Galerie de projets avec filtres interactifs
│   ├── TimelineSection.tsx  # Frise chronologique (Expériences, Diplômes, Certifications)
│   ├── ContactSection.tsx   # Canaux de contact, formulaire interactif & confettis
│   └── Footer.tsx           # Pied de page avec badges technologiques
├── data/
│   └── cv-data.ts           # Modèle de données typé et centralisé du CV
├── public/
│   └── images/              # Photo de profil, captures et logos
├── Dockerfile               # Multi-stage build sécurisé (non-root, healthcheck)
├── docker-compose.yml       # Orchestration locale sur le port 8081
├── next.config.mjs          # Configuration Next.js (output standalone)
├── package.json             # Dépendances et scripts du projet
└── tsconfig.json            # Configuration TypeScript stricte
```
![devsecops-portfolio](images/portfolio-nextjs.png)
---

## 🔄 Intégration CI/CD (Jenkins & GitHub)

Ce projet est prêt pour être intégré dans un pipeline Jenkins CI/CD :
1. **Étape 1 : Checkout** : Récupération du code sur la branche `portfilio`.
2. **Étape 2 : Lint & Build** : `npm ci && npm run build`.
3. **Étape 3 : Docker Build** : `docker build -t cv-nextjs:${BUILD_NUMBER} .`.
4. **Étape 4 : Test & Healthcheck** : Lancement en environnement de test et validation de la réponse HTTP 200.
5. **Étape 5 : Déploiement** : Mise à jour du conteneur sur le serveur cible.

---
## VI. Premier pipeline Jenkins
Jenkinsfile
````
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
    }
}
````

![pipeline-success](images/pipeline-devsecops-portfolio.png)

### 23- Ajoutez au pipeline une étape permettant d'installer les dépendances du projet Next.js.

Nouveau Jenkinsfile
````
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'node -v'
                sh 'npm -v'
                sh 'npm ci'
            }
        }
    }
}
````
![pipeline-install-dependecies](images/pipeline-install-dependencies.png)


## Étape 24 : build de l'application

Ajout du stage `Build` :

```groovy
stage('Build') {
    steps {
        sh 'npm run build'
    }
}
```

![Résultat du build](images/pipeline-build.png)

# Activité 3 : Ansible, API Express, variables d'environnement et Docker

## VII. Automatisation avec Ansible
---

# Activité 3 : Ansible, API Express, variables d'environnement et Docker

## VII. Automatisation avec Ansible

### Architecture

| Machine | Rôle | Adresse IP |
|---|---|---|
| `admin-ansible` | VM d'administration (nœud de contrôle, Ansible installé) | réseau 192.168.50.0/24 |
| `server-1` (webserver) | Serveur Ubuntu géré | 192.168.50.89 |
| `server-2` (ftpserver) | Serveur Ubuntu géré | 192.168.50.90 |

Ansible fonctionne sans agent : il est installé uniquement sur `admin-ansible` et se connecte aux serveurs en SSH.

### Étape 25 : installation d'Ansible sur la VM d'administration

```bash
sudo apt update
sudo apt install -y ansible-core
ansible --version
```

![Version d'Ansible](images/etape-25-ansible-version.png)

### Étape 26 : inventory et test de communication

**1. Authentification SSH par clé** (depuis `admin-ansible`) :

```bash
ssh-keygen -t ed25519 -C "ansible-admin"
ssh-copy-id ferid@192.168.50.89
ssh-copy-id ferid@192.168.50.90
ssh ferid@192.168.50.89 hostname
ssh ferid@192.168.50.90 hostname
```

La clé privée reste sur la VM d'administration, seule la clé publique est copiée sur les serveurs.

**2. Fichier `ansible/ansible.cfg`** :

```ini
[defaults]
inventory = ./inventory
```

**3. Fichier `ansible/inventory`** :

```ini
[servers]
server-1 ansible_host=192.168.50.89 ansible_user=ferid
server-2 ansible_host=192.168.50.90 ansible_user=ferid
```

**4. Test de communication** (depuis le dossier `ansible/`) :

```bash
ansible all -m ping
```

Les deux serveurs répondent `SUCCESS` avec `pong`, ce qui valide en même temps le SSH, l'utilisateur, la clé et Python.

![Résultat de ansible all -m ping](images/etape-26-ping.png)
### Étape 27 : premier playbook, installation de packages

Playbook `ansible/install-packages.yml` :

```yaml
---
- name: Installer des packages de base
  hosts: all
  become: true

  tasks:
    - name: Mettre à jour le cache apt
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600

    - name: Installer git, curl et tree
      ansible.builtin.apt:
        name:
          - git
          - curl
          - tree
        state: present
```

Exécution depuis la VM d'administration :

```bash
ansible-playbook install-packages.yml -K
```

![Exécution du playbook](images/etape-27-packages.png)

Un second lancement ne modifie rien (`changed=0`) : le playbook est idempotent.

![Second lancement](images/etape-27-idempotence.png)
### Étape 28 : installation automatique de Docker

Playbook `ansible/install-docker.yml`, exécuté sur le groupe `docker_hosts` (une VM neuve sans Docker) :

```yaml
---
- name: Installer Docker
  hosts: docker_hosts
  become: true

  tasks:
    - name: Installer les prérequis
      ansible.builtin.apt:
        name:
          - ca-certificates
          - curl
        state: present
        update_cache: true

    - name: Créer le dossier des clés APT
      ansible.builtin.file:
        path: /etc/apt/keyrings
        state: directory
        mode: "0755"

    - name: Télécharger la clé GPG de Docker
      ansible.builtin.get_url:
        url: https://download.docker.com/linux/ubuntu/gpg
        dest: /etc/apt/keyrings/docker.asc
        mode: "0644"

    - name: Ajouter le dépôt Docker
      ansible.builtin.apt_repository:
        repo: "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu {{ ansible_distribution_release }} stable"
        filename: docker
        state: present

    - name: Installer Docker Engine
      ansible.builtin.apt:
        name:
          - docker-ce
          - docker-ce-cli
          - containerd.io
          - docker-buildx-plugin
          - docker-compose-plugin
        state: present
        update_cache: true

    - name: Démarrer et activer Docker
      ansible.builtin.service:
        name: docker
        state: started
        enabled: true

    - name: Autoriser l'utilisateur à utiliser Docker
      ansible.builtin.user:
        name: "{{ ansible_user }}"
        groups: docker
        append: true

    - name: Lire la version de Docker
      ansible.builtin.command: docker --version
      register: docker_version
      changed_when: false

    - name: Afficher la version de Docker
      ansible.builtin.debug:
        msg: "{{ docker_version.stdout }}"
```

Exécution depuis la VM d'administration :

```bash
ansible-playbook install-docker.yml
```

![Exécution du playbook Docker](images/etape-28-docker.png)

Résultat de `docker --version` sur la VM cible :

```bash
ansible docker_hosts -a "docker --version"
```

![Version de Docker](images/etape-28-docker-version.png)

Installation de Docker à partir de playbook sur server-3

![Docker est installé](images/etape-28-valide.png)


## VIII. API Node.js / Express

### Étape 29 : le dossier `api`

L'API est une application Node.js / Express indépendante du frontend, avec son propre `package.json`.

Structure du projet :

```
devsecops-portfolio/
├── api/
│   ├── package.json
│   ├── package-lock.json
│   └── server.js
├── app/
├── components/
├── data/
└── ...
```

Lancement de l'API seule :

```bash
cd api
npm install
npm start
```

![API démarrée](images/etape-29-api-demarree.png)et démarrage
### Étape 30 : route `GET /api/health`

Retourne l'état de l'API.

```js
app.get("/api/health", (req, res) => {
  res.json({
    status: "ok",
    message: "L'API fonctionne",
    uptime: Math.round(process.uptime()),
    timestamp: new Date().toISOString(),
  });
});
```

![Route health](images/etape-30-health.png)

### Étape 31 : route `GET /api/profile`

Retourne les informations principales du Portfolio au format JSON (données dans `api/data/profile.js`).

![Route profile](images/etape-31-profile.png)

### Étape 32 : route `GET /api/projects`

Retourne la liste des projets (données dans `api/data/projects.js`).

![Route projects](images/etape-32-projects.png)

### Étape 33 : route `GET /api/skills`

Retourne la liste des compétences (données dans `api/data/skills.js`).

![Route skills](images/etape-33-skills.png)

## Étape 34 : le frontend récupère les projets depuis l'API

La page d'accueil (`app/page.tsx`) est un composant serveur qui appelle l'API Express via `lib/api.ts`, puis transmet la liste des projets au composant client `HomeClient`. Si l'API est indisponible, le site utilise les données locales de `data/projects.ts` pour rester disponible.

```ts
const res = await fetch(`${API_URL}/api/projects`, { cache: 'no-store' });
```

![Projets affichés depuis l'API](images/etape-34-front-projets.png)

## Étape 35 : le frontend récupère les compétences depuis l'API

Comme pour les projets, la page d'accueil appelle `GET /api/skills` côté serveur (`getSkills()` dans `lib/api.ts`) et transmet la liste au composant `Skills`. Si l'API est indisponible, le site utilise `data/skills.ts`.

![Compétences affichées depuis l'API](images/etape-35-front-competences.png)

## IX. Variables d'environnement et configuration

### Étape 36 : variable `API_URL`

L'URL de l'API est lue dans la variable d'environnement `API_URL` (`lib/api.ts`), définie dans `.env.local` en développement :

```
API_URL=http://localhost:4000
```

**Pourquoi ne pas coder l'URL en dur ?**

- L'adresse change selon l'environnement : `http://localhost:4000` en local, `http://api:4000` dans Docker Compose, une autre adresse en production. Avec une variable, le même code et la même image Docker fonctionnent partout.
- On change la configuration sans modifier le code, sans recompiler et sans nouveau commit.
- La configuration est séparée du code source : les valeurs propres à une machine ou à un secret (clés, mots de passe) ne se retrouvent jamais dans le dépôt Git.
- Le principe est celui des applications « 12 factors », la norme des déploiements conteneurisés.

Si `API_URL` n'est pas défini ou que l'API est injoignable, le site utilise ses données locales et le signale dans les logs.

### Étape 37 : fichier `.env.example`

Le fichier `.env.example` liste les variables nécessaires, sans secret. Pour configurer son environnement :

```bash
cp .env.example .env.local
```

Contenu de `.env.example` :

```
# URL de l'API Express, lue côté serveur par Next.js
# En local : http://localhost:4000
# Dans Docker Compose : http://api:4000
API_URL=http://localhost:4000

# Port d'écoute de l'API Express (utilisé par api/server.js)
PORT=4000
```

Le fichier `.env.local`, qui contient la configuration réelle de chaque machine, n'est jamais versionné.

## X. Dockerisation
## X. Dockerisation frontend + API

### Étape 38 : Dockerfile du frontend

Image multi-stage (dépendances, compilation, exécution) basée sur `node:20-alpine`. Le mode `standalone` de Next.js limite l'image finale aux fichiers nécessaires, et le conteneur s'exécute avec l'utilisateur non privilégié `nextjs` (UID 1001).

```dockerfile
# ==========================================
# Multi-stage Dockerfile pour Next.js 15
# Portfolio DevSecOps - Ferid Saad
# Sécurité : non-root user, image Alpine légère
# ==========================================

# Étape 1 : Dépendances
FROM node:20-alpine AS deps
WORKDIR /app
RUN apk add --no-cache libc6-compat
COPY package.json package-lock.json* ./
RUN npm ci

# Étape 2 : Build de l'application Next.js
FROM node:20-alpine AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
ENV NODE_ENV=production
RUN npm run build

# Étape 3 : Image de production finale (Runner minimal et sécurisé)
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=8080
ENV HOSTNAME="0.0.0.0"

# Sécurité : Création d'un groupe et d'un utilisateur non-root
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

# Copie des fichiers publics et des artefacts standalone
COPY --from=builder /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

# Bascule vers l'utilisateur non-root
USER nextjs

EXPOSE 8080

# Healthcheck Docker conforme aux exigences DevSecOps
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/projects > /dev/null || exit 1
  
CMD ["node", "server.js"]

```

### Étape 39 : Dockerfile de l'API

L'API est une application Node.js simple : seules les dépendances de production sont installées, l'application tourne sous l'utilisateur `node`, et un `HEALTHCHECK` interroge la route `/api/health`.

```dockerfile
FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=4000

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY . .

USER node
EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:4000/api/health || exit 1

CMD ["node", "server.js"]
```

### Étape 40 : construction des images

```bash
docker build -t devsecops-portfolio .
docker build -t devsecops-api ./api
docker images --filter "reference=devsecops-*"
```

![Images Docker](images/etape-40-images.png)

### Étape 41 : Docker Compose

Un seul fichier démarre les deux services, `api` et `frontend`, sur un réseau commun. Le frontend atteint l'API par son nom de service (`http://api:4000`), passé dans la variable `API_URL`, et ne démarre que lorsque l'API est `healthy`.

```yaml
services:
  api:
    build:
      context: ./api
    image: devsecops-api
    ports:
      - "127.0.0.1:4000:4000"
    restart: unless-stopped
    security_opt:
      - no-new-privileges:true

  frontend:
    build:
      context: .
    image: devsecops-portfolio
    ports:
      - "3000:8080"
    environment:
      - API_URL=http://api:4000
    depends_on:
      api:
        condition: service_healthy
    restart: unless-stopped
    security_opt:
      - no-new-privileges:true
```

Démarrage et état des services :

```bash
docker compose up -d --build
docker compose ps
```

![docker compose ps](images/etape-41-compose-ps.png)

### Étape 42 : communication entre le frontend et l'API

Docker Compose crée un réseau commun aux deux services. Le conteneur `frontend` appelle l'API avec le nom du service (`API_URL=http://api:4000`), sans aucune adresse IP.

Vérification depuis le conteneur du frontend :

```bash
docker compose exec frontend printenv API_URL
docker compose exec frontend wget -qO- http://api:4000/api/health
docker compose logs --tail 10 api
```

Preuve que les données viennent de l'API : le titre d'un projet a été modifié dans `api/data/projects.js`, seule l'image de l'API a été reconstruite (`docker compose up -d --build api`), et le nouveau titre s'affiche dans le portfolio sans reconstruire le frontend.

![Portfolio avec les données de l'API](images/etape-42-front-api-docker.png)

## Étape 43 : déploiement automatique du Portfolio avec Ansible

Playbook : `ansible/deploy-portfolio.yml`. Il copie le projet sur la VM cible
(`/opt/devsecops-portfolio`), vérifie que Docker Compose est présent puis lance
`docker compose up --build`.

Commande utilisée depuis la VM d'administration :

    cd ~/devsecops-portfolio/ansible
    ansible-playbook deploy-portfolio.yml --limit server-3 --ask-become-pass

Résultat de l'exécution :

![Playbook exécuté](images/etape-43-playbook.png)

Portfolio accessible sur la VM cible :

![Portfolio déployé](images/etape-43-portfolio.png)

## Étapes 44 et 45 : Vagrant + Ansible — étude théorique (non réalisée)

`vagrant up` échoue dans la VM d'administration : VT-x n'est pas disponible, car la virtualisation
imbriquée n'est pas active. Le principe est le suivant :

- **Étape 44** : le `Vagrantfile` décrit la VM (box, IP, mémoire) et déclare un *provisioner* Ansible.
  `vagrant up` crée la VM, puis lance `ansible/deploy-portfolio.yml`, qui installe Docker et déploie
  le Portfolio.
- **Étape 45** : `vagrant destroy -f` supprime la VM et `vagrant up` la recrée à l'identique. Ce test
  montre que l'environnement dépend uniquement du code versionné, et non de réglages manuels.

Le playbook utilisé par ce scénario est le même que celui testé à l'étape 43 sur `server-3`.

## Étape 46 : route POST /api/contact

Route ajoutée dans `api/server.js` : elle reçoit les données du formulaire de contact
et renvoie une confirmation.


Exemple de requête :

```bash
curl -i -X POST http://localhost:4000/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":"Ferid Saad","email":"ferid@example.com","message":"Bonjour, ceci est un test"}'
```

Exemple de réponse (`201 Created`) :

```json
{
  "success": true,
  "message": "Message reçu, merci de votre contact",
  "receivedAt": "2026-11-23T10:00:00.000Z"
}
```

Une requête incomplète renvoie `400 Bad Request`. La validation stricte sera ajoutée à l'étape 48.

![Test de la route contact](images/etape-46-contact-api.png)

## Étape 47 : formulaire de contact connecté à l'API

Le formulaire (`components/Contact.tsx`) envoie ses données à `POST /api/contact` du frontend.
Une route serveur Next.js (`app/api/contact/route.ts`) transmet la requête à l'API Express
via `API_URL`. L'API reste ainsi privée (publiée uniquement sur 127.0.0.1) et le navigateur
n'a pas à connaître son adresse.

Envoi réussi :

![Formulaire de contact](images/etape-47-formulaire-envoi.png)

## Étape 48 : validation stricte des données avec Zod

La route `POST /api/contact` valide désormais chaque requête avec la bibliothèque
[Zod](https://zod.dev). Le schéma est défini dans `api/validation/contact.js`.
Toute donnée qui ne respecte pas le schéma est refusée par l'API avec une erreur `400 Bad Request`,
quel que soit le client (formulaire du site, `curl`, script…). La validation côté serveur est
indispensable : le formulaire peut être contourné, l'API non.

## Étape 49 : gestion centralisée des erreurs

Toutes les erreurs de l'API passent par un gestionnaire unique (`api/errors.js`),
déclaré en dernier dans `api/server.js`. Il garantit :

- un **format de réponse unique** : `{ "success": false, "error": "...", "details": [...] }` ;
- **aucune fuite d'information** : une erreur inattendue renvoie un `500` générique, le détail
  (pile d'appels) reste dans les logs du serveur ;
- le même traitement quelle que soit l'origine de l'erreur (validation, JSON cassé, route inconnue, bug).

La taille des corps JSON est aussi limitée à 10 Ko (`express.json({ limit: "10kb" })`).

| Situation | Statut | Réponse |
|---|---|---|
| JSON malformé | `400` | `{"success":false,"error":"JSON invalide"}` |
| Route inconnue | `404` | `{"success":false,"error":"Route introuvable"}` |
| Corps trop volumineux | `413` | `{"success":false,"error":"Corps de requête trop volumineux"}` |
| Données invalides (Zod) | `400` | `{"success":false,"error":"Données invalides","details":[...]}` |
| Erreur inattendue | `500` | `{"success":false,"error":"Erreur interne du serveur"}` |

### Exemple : JSON malformé

```bash
curl -i -X POST http://localhost:4000/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":'
```

Réponse (`400 Bad Request`) :

```json
{"success":false,"error":"JSON invalide"}
```

### Exemple : route inconnue

```bash
curl -i http://localhost:4000/api/inconnu
```

Réponse (`404 Not Found`) :

```json
{"success":false,"error":"Route introuvable"}
```

![Réponses d'erreur de l'API](images/etape-49-erreurs.png)

## Étape 50 : en-têtes HTTP de sécurité avec Helmet

Le middleware [Helmet](https://helmetjs.github.io) est activé en premier dans `api/server.js`
(`app.use(helmet())`). Il ajoute des en-têtes de sécurité à toutes les réponses de l'API,
y compris les réponses d'erreur, et supprime `X-Powered-By: Express`, qui révélait la technologie utilisée.

```bash
curl -I http://localhost:4000/api/health
```

```text
(colle ici la sortie réelle de ta commande)
```

![En-têtes de sécurité](images/etape-50-helmet.png)

| En-tête | Rôle |
|---|---|
| `Content-Security-Policy` | limite les ressources que le navigateur peut charger (protection contre le XSS) |
| `X-Content-Type-Options: nosniff` | empêche le navigateur de deviner le type d'un contenu |
| `X-Frame-Options: SAMEORIGIN` | bloque l'affichage dans une iframe d'un autre site (clickjacking) |
| `Referrer-Policy: no-referrer` | n'envoie pas l'adresse de la page d'origine aux autres sites |
| `Cross-Origin-Resource-Policy: same-origin` | interdit à un autre site de charger les réponses de l'API |
| `Cross-Origin-Opener-Policy: same-origin` | isole le contexte de navigation |
| `Strict-Transport-Security` | impose HTTPS (n'a d'effet qu'en HTTPS) |
| `X-XSS-Protection: 0` | désactive l'ancien filtre XSS du navigateur, source de failles |

`X-Powered-By` n'apparaît plus dans les réponses.
### Règles appliquées

| Champ     | Règle                                              |
|-----------|----------------------------------------------------|
| `name`    | texte, 2 à 100 caractères, espaces superflus retirés |
| `email`   | adresse e-mail valide, 254 caractères maximum      |
| `subject` | optionnel, 150 caractères maximum                  |
| `message` | texte, 10 à 2000 caractères                        |
| autres    | **refusés** (schéma strict, protection contre l'ajout de champs inattendus) |

### Exemple de requête refusée

E-mail invalide, message trop court et champ non prévu (`role`) :

```bash
curl -i -X POST http://localhost:4000/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":"F","email":"pas-un-email","message":"court","role":"admin"}'
```

Réponse de l'API (`400 Bad Request`) :

```json
{
  "success": false,
  "error": "Données invalides",
  "details": [
    { "field": "name", "message": "Le nom doit contenir au moins 2 caractères" },
    { "field": "email", "message": "Adresse e-mail invalide" },
    { "field": "message", "message": "Le message doit contenir au moins 10 caractères" },
    { "field": "body", "message": "Unrecognized key: \"role\"" }
  ]
}
```

![Requête refusée par l'API](images/etape-48-requete-refusee.png)

### Une requête valide est toujours acceptée

```bash
curl -i -X POST http://localhost:4000/api/contact \
  -H "Content-Type: application/json" \
  -d '{"name":"Ferid Saad","email":"ferid@example.com","message":"Message de test valide"}'
```

Réponse : `201 Created`.

## Étape 51 : limitation des requêtes avec express-rate-limit

- Limite : 5 requêtes par adresse IP.
- Fenêtre : 15 minutes (900 secondes).
- En-têtes : RateLimit et RateLimit-Policy.
- Dépassement : HTTP 429 Too Many Requests.
- Middleware appliqué à POST /api/contact.

Test effectué : quatre réponses HTTP 201, puis une réponse HTTP 429.

![Test rate limiting](images/etape-51-valide.png)

## Étape 52 : analyse des risques OWASP API Security Top 10

Référence : OWASP API Security Top 10 - 2023.

| Risque | Application à notre API | Mesure mise en place ou prévue |
|---|---|---|
| API1 - Broken Object Level Authorization | Faible actuellement : pas de route manipulant des objets par identifiant utilisateur. | Prévoir des contrôles par propriétaire pour les futures ressources privées. |
| API2 - Broken Authentication | Pas d'authentification actuellement sur les routes publiques. | Prévoir une authentification sécurisée pour les futurs espaces privés. |
| API3 - Broken Object Property Level Authorization | Risque lié aux propriétés envoyées par le client. | Zod, validation stricte et rejet des propriétés inattendues. |
| API4 - Unrestricted Resource Consumption | Risque de requêtes massives et de payloads volumineux. | Rate limiting : 5 requêtes / 15 min et limite JSON de 10 Ko. Prévoir des quotas complémentaires. |
| API5 - Broken Function Level Authorization | Pas de fonctions administratives protégées actuellement. | Prévoir RBAC et middleware d'autorisation pour les fonctions sensibles. |
| API6 - Unrestricted Access to Sensitive Business Flows | Le formulaire Contact peut être utilisé abusivement. | Rate limiting existant ; prévoir CAPTCHA et protections anti-automatisation. |
| API7 - Server Side Request Forgery | Aucun flux de récupération d'URL utilisateur identifié actuellement. | Valider les destinations et bloquer les adresses internes si une récupération distante est ajoutée. |
| API8 - Security Misconfiguration | Risque lié à la configuration Express et Docker. | Helmet, suppression de X-Powered-By et configuration trust proxy. Vérifier CORS et les secrets. |
| API9 - Improper Inventory Management | Risque d'oubli de routes ou de versions exposées. | Documenter les routes, maintenir leur inventaire et prévoir OpenAPI. |
| API10 - Unsafe Consumption of APIs | À surveiller lors de l'intégration de services externes. | Valider les réponses externes, gérer les erreurs et définir des délais d'attente. |

Cette analyse distingue les protections déjà présentes des mesures de sécurité prévues pour les évolutions futures.

Source : https://api-security.owasp.org/editions/2023/fr/0x11-t10/

## Étape 53 : ajout de PostgreSQL avec Docker Compose

Un service PostgreSQL 16 (image postgres:16-alpine) a été ajouté au fichier docker-compose.yml.

Configuration mise en place :

- Base de données : devsecops_portfolio.
- Utilisateur : devsecops_user.
- Mot de passe : généré localement et conservé dans le fichier .env.
- Persistance : volume Docker postgres_data.
- Vérification : healthcheck avec pg_isready.
- Port PostgreSQL : accessible uniquement sur le réseau interne Docker Compose.

Le fichier .env est exclu du dépôt Git grâce au .gitignore.

Vérification avec docker compose ps :

| Service | Image | État |
|---|---|---|
| api | devsecops-api | Up (healthy) |
| frontend | devsecops-portfolio | Up (healthy) |
| postgres | postgres:16-alpine | Up (healthy) |

Le volume devsecops-portfolio_postgres_data a été créé pour assurer la persistance des données.

## Étape 54 : persistance des messages de contact avec PostgreSQL

### Objectif
Enregistrer durablement les messages envoyés depuis le formulaire de contact dans une base PostgreSQL.

### Implémentation
- Utilisation du module `pg` (`Pool`).
- Connexion à PostgreSQL via `DATABASE_URL`.
- Table `contacts` (créée par l'API à cette étape, puis par les migrations Prisma depuis l'étape 55).
- Validation des données avec Zod.
- Insertion SQL paramétrée pour prévenir les injections SQL.
- Vérification de la base avant le démarrage de l'API.

### Structure de la table

| Colonne | Type | Description |
|---|---|---|
| id | BIGSERIAL | Identifiant |
| name | VARCHAR(100) | Nom |
| email | VARCHAR(254) | Adresse email |
| subject | VARCHAR(150) | Sujet facultatif |
| message | VARCHAR(2000) | Message |
| created_at | TIMESTAMPTZ | Date de création |

### Validation

- Requête POST `/api/contact` : HTTP 201 Created.
- Insertion PostgreSQL confirmée.
- Enregistrement de test : `Test PostgreSQL`, ID 1.
- Conteneur API : healthy.
- Conteneur PostgreSQL : healthy.

### Vérification SQL

```sql
SELECT id, name, created_at
FROM contacts
ORDER BY id DESC
LIMIT 5;
```

![Validation de la persistance PostgreSQL](images/etape-54-postgresql.png)

## Étape 55 : migrations de base de données avec Prisma

La table `contacts` était créée par l'API à chaque démarrage. Elle est maintenant décrite dans
`api/prisma/schema.prisma` et créée par une migration versionnée dans Git :

```text
api/
├── prisma.config.mjs
└── prisma/
    ├── schema.prisma
    └── migrations/20261229200000_create_contacts/migration.sql
```

L'API garde le module `pg` pour ses requêtes : Prisma ne gère que le schéma.

Dans Docker Compose, le service `migrate` applique les migrations puis s'arrête. L'API ne démarre
que si `migrate` a réussi (`service_completed_successfully`).

Commande qui exécute les migrations :

```bash
docker compose run --rm migrate
```

Hors de Docker, avec `DATABASE_URL` définie : `npm --prefix api run migrate`.

![Migration appliquée](images/etape-55-migration.png)

*Migration appliquée dans GitHub Actions.*

**Base déjà existante** (table créée avant l'étape 55) : à faire une seule fois, pour indiquer à
Prisma que la première migration est déjà appliquée, sans perdre les messages enregistrés :

```bash
docker compose run --rm migrate node_modules/.bin/prisma migrate resolve --applied 20261229200000_create_contacts
```

## Étape 56 : variables de connexion dans `.env.example`

`.env.example` contient `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` et `DATABASE_URL`, avec
des valeurs fictives. Le vrai fichier `.env` est exclu de Git et des images Docker (`.dockerignore`) :
sans cette exclusion, Next.js le copie dans sa sortie `standalone`, donc dans l'image finale.

# XIV. Tests applicatifs

## Étape 57 : test automatisé du frontend

Outils : Vitest, Testing Library et jsdom. Le fichier `tests/contact.test.tsx` vérifie que le
formulaire de contact envoie les données et confirme l'envoi, et qu'il affiche l'erreur de l'API.

```bash
npm test
```

## Étape 58 : tests des routes de l'API

L'application Express est créée par `createApp()` dans `api/app.js` ; `api/server.js` ne fait que la
démarrer. Les tests lancent ainsi l'API sur un port libre, avec une fausse base de données.

- `api/test/routes.test.js` : health, projects, skills, contact, 404 et en-têtes Helmet.
- `api/validation/contact.test.js` : schéma Zod.

```bash
npm --prefix api test
```

![Tests automatisés de l'API](images/etape-55-tests.png)

*Première série de tests (schéma Zod).*

## Étape 59 : entrées invalides, injections et requêtes malformées

Fichier : `api/test/security.test.js`, lancé avec la même commande.

| Cas testé | Réponse attendue |
|---|---|
| Corps vide, tableau, mauvais type, champ non prévu, message trop long | 400, rien en base |
| Injection NoSQL (`{"$gt": ""}`) ou SQL dans l'e-mail | 400, rien en base |
| Injection SQL dans le message | 201, le texte reste une simple valeur (requête paramétrée) |
| Pollution de prototype (`__proto__`) | Aucun effet sur les objets |
| JSON malformé ou corps qui n'est pas du JSON | 400 |
| Corps de plus de 10 Ko | 413 |
| Trop de requêtes | 429 |
| Panne de la base | 500, sans détail technique |

Résultat pour les étapes 58 et 59 : **28 tests réussis, 0 échec**.

## Étape 60 : test d'intégration frontend -> API -> PostgreSQL

`api/test-integration/chain.test.js` envoie un message au frontend, puis le relit directement dans
PostgreSQL. `docker-compose.test.yml` publie des ports de test (3100, 4100, 5433).

```powershell
docker compose -p portfolio-test -f docker-compose.yml -f docker-compose.test.yml up -d --build
$env:FRONTEND_URL = "http://localhost:3100"
$env:DATABASE_URL = "postgresql://<POSTGRES_USER>:<POSTGRES_PASSWORD>@localhost:5433/<POSTGRES_DB>"
npm --prefix api run test:integration
docker compose -p portfolio-test -f docker-compose.yml -f docker-compose.test.yml down -v
```

Le même test est lancé à chaque exécution du workflow GitHub Actions :

![Test d'intégration réussi](images/etape-60-integration.png)

# XV. Jenkins : tests et images Docker

## Étape 61 : tests exécutés automatiquement par Jenkins

Le `Jenkinsfile` lance les stages `API Tests`, `Frontend Tests` et `Integration Tests` à chaque build.

Première version du pipeline :

Pipeline défini dans le fichier `Jenkinsfile`.

Stages :
1. Checkout SCM.
2. Checkout.
3. Install API Dependencies.
4. API Tests.
5. Install Frontend Dependencies.
6. Frontend Build.

**Résultat : build Jenkins #7 réussi, avec les six stages validés.**
![Pipeline Jenkins](images/etape-58-pipeline-jenkins.png)
*Figure : pipeline Jenkins exécuté avec succès (build #7).*

Correction technique : suppression du BOM UTF-8 au début du Jenkinsfile afin de permettre son interprétation correcte par Jenkins.

### Historique des commits CI/CD

| Commit | Description |
|---|---|
| `c381068` | Ajout des tests API et des pipelines CI |
| `829d1a4` | Correction de l'encodage du Jenkinsfile |

### Bilan de validation

| Élément | Statut |
|---|---|
| Tests API | 7/7 réussis |
| GitHub Actions | Réussi |
| Jenkins | Build #7 réussi |
| Build frontend Next.js | Réussi |

## Étapes 62 et 63 : images Docker avec le Git SHA comme tag

Le stage `Checkout` calcule le SHA court du commit, utilisé comme tag par tous les stages suivants :

```groovy
env.IMAGE_TAG = sh(script: 'git rev-parse --short=7 HEAD', returnStdout: true).trim()
```

```bash
docker build -t "devsecops-api:$IMAGE_TAG" ./api
docker build -t "devsecops-portfolio:$IMAGE_TAG" .
```

Un tag correspond donc à un seul commit, ce que `latest` ou un numéro de build ne garantit pas.

# XVI. Pipeline DevSecOps Jenkins

## Étapes 64 à 69 : contrôles de sécurité

| Étape | Stage | Outil | Le pipeline échoue si |
|---|---|---|---|
| 64 | Secrets | Gitleaks | un secret est trouvé dans l'historique Git |
| 65 | SAST | Semgrep | une alerte de niveau ERROR est trouvée |
| 66 | Dépendances | npm audit | une vulnérabilité critique est trouvée |
| 67 | Dépendances | OWASP Dependency-Check | un score CVSS est supérieur ou égal à 9 |
| 68 | Images | Trivy | une vulnérabilité HIGH ou CRITICAL est trouvée |

Les rapports sont archivés dans Jenkins (`reports/`).

**Prérequis Jenkins :** Node.js 22 ou plus et Docker Compose.

### Étape 67 : OWASP Dependency-Check — étude théorique (stage écrit, non exécuté)

`npm audit` compare les paquets npm aux avis de sécurité publiés pour npm. Dependency-Check identifie
les composants, les rapproche des CVE de la base NVD et attribue à chacun un score CVSS. Les deux
outils se complètent : une faille absente d'une source peut figurer dans l'autre. En contrepartie, le
rapprochement par nom de produit peut produire des faux positifs, à vérifier à la main.

Le stage est présent dans le `Jenkinsfile` mais désactivé par défaut, car le premier téléchargement de
la base NVD est long. Pour l'activer : créer le credential « Secret text » `nvd-api-key`, puis lancer
le build avec le paramètre `RUN_DEPENDENCY_CHECK`.

**Pipeline volontairement échoué (étape 69)** : sur une branche de démonstration jamais fusionnée, on
commite une fausse clé AWS. La clé est construite en deux morceaux pour ne pas figurer dans ce README.

```powershell
git switch -c demo/pipeline-echec
"const cle = '" + "AKIA" + "Q3ERT5YUI7OPAS2D" + "';" | Set-Content demo-secret.js
git add demo-secret.js
git commit -m "test: faux secret pour l'etape 69"
```

Le stage `Secrets - Gitleaks` échoue et aucune image n'est construite ni publiée.

## Étape 68 : scan des images avec Trivy (résultats)

Les images ont été analysées avec Trivy 0.77.0.

| Image | CRITICAL | HIGH | MEDIUM | LOW |
|---|---:|---:|---:|---:|
| API | 0 | 0 | 0 | 0 |
| Frontend | 0 | 0 | 4 | 0 |
| Total | 0 | 0 | 4 | 0 |

Aucune vulnérabilité CRITICAL ou HIGH n'a été détectée. Quatre vulnérabilités MEDIUM restent présentes dans l'image frontend.

Rapports :
- `reports/api-trivy-final.json`
- `reports/frontend-trivy-final.json`

### Bilan

| Élément | Résultat |
|---|---|
| Dockerfiles | Optimisés |
| Utilisateurs non-root | Configurés |
| Healthchecks | Configurés |
| Scan API | 0 vulnérabilité |
| Scan frontend | 4 MEDIUM |
| SBOM API et frontend | Générés et validés |


## Étapes 68 et 73 : Trivy dans Jenkins et GitHub Actions

L'analyse de sécurité des images Docker est intégrée dans les pipelines CI/CD.

### 68.1 Pipeline Jenkins avec Trivy

Le pipeline Jenkins exécute les analyses de vulnérabilités des images API et Frontend.

- Trivy 0.77.0.
- Analyse des vulnérabilités.
- Génération des rapports JSON.
- Contrôle des vulnérabilités HIGH et CRITICAL.
- Cache Trivy persistant avec un volume Docker.
- Timeout de téléchargement de la base augmenté à 15 minutes.

![Pipeline Jenkins avec Trivy](images/etape-60-pipeline-jenkins-trivy.png)

### 68.2 Pipeline GitHub Actions avec Trivy

Intégration de l'analyse de sécurité dans GitHub Actions.

![Pipeline GitHub Actions avec Trivy](images/etape-60-trivy-github-actions.png)

# Activité 5 — GitHub Actions, SBOM et sécurité de la Supply Chain

Les étapes marquées « étude théorique » sont expliquées mais n'ont pas été réalisées.

## Étapes 70 à 73 : workflow GitHub Actions

Fichier : `.github/workflows/ci.yml`, lancé à chaque push et Pull Request sur `activite-*`, `main` et
`develop`.

| Job | Étape | Contrôle | Le job échoue si |
|---|---|---|---|
| `tests` | 70 | Tests de l'API et du frontend | un test échoue |
| `secrets` | 71 | Gitleaks sur tout l'historique Git | un secret est trouvé |
| `sast` | 71, 129 | Semgrep, Trivy sur le code Terraform | une alerte ERROR, HIGH ou CRITICAL est trouvée |
| `dependencies` | 71 | `npm audit` | une vulnérabilité critique est trouvée |
| `images` | 72, 73 | Construction, test d'intégration, SBOM, scan Trivy | une vulnérabilité HIGH ou CRITICAL est trouvée |

Le job `images` attend la réussite des quatre autres. Les rapports Trivy et les SBOM sont conservés
30 jours dans l'artefact `security-reports`.

![Workflow GitHub Actions réussi](images/etape-70-workflow.png)

*Exécution réussie des cinq jobs.*

Un contrôle en échec bloque la livraison. Ici, le premier essai de publication sur GHCR a échoué, puis a
été corrigé dans le commit `1883e97` :

![Workflow en échec](images/etape-81-controle-en-echec.png)

Première version du workflow :

![Pipeline GitHub Actions](images/etape-55-pipeline-github-action.png)

## Étape 74 : CodeQL et comparaison avec Semgrep

CodeQL est activé avec la configuration par défaut de GitHub.

![Alertes CodeQL](images/etape-74-codeql.png)

| Critère | CodeQL | Semgrep |
|---|---|---|
| Alertes trouvées | 0 | 0 de niveau ERROR |
| Code analysé | `main` : JavaScript/TypeScript et workflows | `activite-5` : `app`, `components`, `lib`, `api` |
| Méthode | Suit le trajet des données dans tout le code | Recherche des motifs, fichier par fichier |
| Configuration | Dans l'interface de GitHub | Dans `ci.yml`, avec les règles choisies |
| Résultats | Onglet Security and quality | Logs du job `sast` |
| Usage hors de GitHub | Limité par sa licence | Oui, le même stage existe dans Jenkins |

Les deux outils n'ont pas analysé la même branche : le résultat « 0 alerte » ne permet donc pas de les
départager. Une absence d'alerte ne prouve pas non plus l'absence de faille.

## Étape 76 : permissions du GITHUB_TOKEN

Le workflow n'a que `contents: read` par défaut. Seul le job `images` reçoit deux droits de plus :
`packages: write` pour publier sur GHCR et `id-token: write` pour signer avec Cosign.

## Étape 77 : actions épinglées par SHA

```yaml
- uses: actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4.4.0
```

Un tag comme `v4` peut être déplacé vers un autre code ; un SHA de commit ne le peut pas.

**Pourquoi la CI/CD est une surface d'attaque :** le pipeline exécute du code externe (actions,
paquets npm, images), possède des jetons d'accès et produit ce qui sera déployé. Une action compromise
peut voler un secret ou modifier une image sans toucher au code du dépôt. D'où les permissions
minimales, l'épinglage par SHA, les scans et la signature des images.

## Étape 78 : comparaison entre GitHub Actions et Jenkins

| Critère | GitHub Actions | Jenkins |
|---|---|---|
| Hébergement | Machines temporaires de GitHub | Serveur à installer et à maintenir |
| Configuration | YAML | Groovy (`Jenkinsfile`) |
| Exécution | Quatre contrôles en parallèle | Stages les uns après les autres |
| Environnement | Neuf à chaque exécution | Conservé entre les builds, à nettoyer |
| Secrets | `GITHUB_TOKEN` temporaire | Credentials enregistrés dans Jenkins |
| Registre utilisé | GHCR | Harbor (réseau local) |
| Point fort | Rien à maintenir, rapide à mettre en place | Accès au réseau privé, contrôle complet |

Dans ce projet, le workflow complet dure environ quatre minutes sur GitHub. La construction des images
sur la VM locale a été interrompue après plus d'une heure.

## Étapes 79 et 82 : stratégie Git et Conventional Commits

Une branche par activité (`activite-4`, `activite-5`…), avec une sous-branche pour un lot d'étapes
(`activite-4-etapes-55-69`), puis Pull Request et fusion. Les messages suivent la forme
`type(portée): description` :

```text
feat(activite-4): migrations Prisma, tests et pipeline DevSecOps
fix(ci): publication des images sur GHCR
```

Types utilisés : `feat` (fonctionnalité), `fix` (correction), `docs`, `ci` et `test`.

## Étape 80 : protection de la branche `main`

Une règle GitHub interdit de pousser directement sur `main` : il faut une Pull Request, et les cinq
contrôles doivent être verts avant la fusion.

![Contrôles obligatoires sur main](images/etape-80-protection.png)

## Étape 81 : Pull Request bloquée

Une Pull Request de démonstration ouvre volontairement un bucket S3 au public. Le contrôle `sast` échoue, donc
GitHub interdit la fusion dans `main` :

![Pull Request bloquée](images/etape-81-pr-bloquee.png)

Le détail de l'erreur est montré à l'étape 130. La Pull Request a été fermée sans être fusionnée.

## Étapes 83 et 84 : versions et releases — étude théorique (non réalisée)

- **Semantic Versioning** : dans `MAJOR.MINOR.PATCH`, MAJOR change en cas de rupture de compatibilité,
  MINOR pour une fonctionnalité et PATCH pour une correction.
- **semantic-release** lit les commits depuis la dernière version : `fix` augmente PATCH, `feat`
  augmente MINOR et `BREAKING CHANGE` augmente MAJOR. Il crée ensuite le tag, le changelog et la
  release GitHub. Les Conventional Commits sont donc indispensables à son fonctionnement.

## Étape 86 : optimisation des images Docker

Les images frontend Next.js et API Express ont été optimisées avec Node.js 24 Alpine.

Mesures appliquées :
- Construction multi-stage du frontend.
- Mise à jour des paquets Alpine.
- Utilisateurs non-root.
- Suppression de npm et npx des images finales.
- Healthchecks Docker.
- Correction de la dépendance PostCSS.

![Optimisation Docker](images/etape-58-docker.png)

![Validation Docker](images/etape-58-valide.png)

## Étapes 85 et 87 à 89 : optimisation des images — étude théorique (non réalisée)

- **Mesures (85, 87)** : comparer avant et après la taille (`docker image ls`), la durée du build et le
  nombre de vulnérabilités (Trivy). Un build multi-stage réduit surtout la taille et les
  vulnérabilités, car les outils de construction restent hors de l'image finale.
- **BuildKit / Buildx (88)** : construit les stages indépendants en parallèle et réutilise le cache.
- **Multi-architecture (89)** : `docker buildx build --platform linux/amd64,linux/arm64 --push` publie
  un seul tag pour deux architectures. Docker choisit la bonne image selon la machine.

## Étapes 90 à 92 : installation et intégration de Harbor dans Jenkins

### 90.1. Présentation de Harbor

Harbor v2.16.0 est déployé sur le serveur `admin-ansible` comme registre privé d'images OCI/Docker. Il permet de centraliser les images produites par le pipeline CI/CD et de contrôler leur distribution.

- Registre : `https://harbor.devsecops.local:8443`
- Projet : `devsecops`
- Visibilité : Private
- Serveur : `admin-ansible` (`192.168.50.88`)
- Stockage dédié : `/data/harbor`

![Tableau de bord Harbor](images/etape-61-Harbor-dashboard.png)

*Figure 90.1 — Tableau de bord Harbor et projet privé devsecops.*

### 90.2. Installation et configuration HTTPS

Harbor a été installé avec un espace de stockage dédié monté sur `/data/harbor`.

| Service | Port |
|---|---:|
| HTTP | 8082 |
| HTTPS | 8443 |

Une autorité de certification privée (CA) a été créée afin de sécuriser les communications HTTPS.

Emplacements des certificats :

```text
/data/harbor/certificates/ca/harbor-ca.crt
/data/harbor/certificates/server/harbor.crt
```

Le certificat CA public est installé dans la configuration Docker du serveur :

```text
/etc/docker/certs.d/harbor.devsecops.local:8443/ca.crt
```

Les vérifications TLS ont confirmé :
- Validation du certificat serveur : OK.
- Vérification du nom DNS : OK.
- Réponse HTTPS : HTTP 200.
- Résultat de vérification TLS : 0.

![Installation de Harbor](images/etape-61-Harbor-installation.png)

*Figure 90.2 — Installation et configuration de Harbor.*

![Connexion à Harbor](images/etape-61-Harbor-sign-in.png)

*Figure 90.3 — Interface de connexion sécurisée à Harbor.*

### 90.3. Sécurisation du registre et compte robot

Le projet privé `devsecops` a été créé dans Harbor afin de recevoir les images du projet.

Un compte robot dédié à Jenkins a été configuré :

- Nom : `robot$devsecops+jenkins-push`
- Autorisations : Artifact Create/Read et Repository List/Pull/Push.
- Utilisation : authentification du pipeline Jenkins auprès du registre.

Dans Jenkins, le secret du compte robot est stocké dans un credential de type Username with password :

| Paramètre | Valeur |
|---|---|
| ID | `harbor-robot-devsecops` |
| Scope | Global |
| Username | `robot$devsecops+jenkins-push` |
| Description | Harbor robot - Push DevSecOps images |

Le secret reste stocké dans Jenkins et n'est pas écrit en clair dans le Jenkinsfile.

### 90.4. Vérification de l'intégrité de l'installateur avec Cosign

L'installateur officiel Harbor v2.16.0 a fait l'objet d'une vérification de signature avec Cosign avant son utilisation.

Cette étape contribue à vérifier l'authenticité et l'intégrité de l'artefact téléchargé.

![Vérification Cosign](images/etape-61-cosign.png)

*Figure 90.4 — Vérification de l'installateur Harbor avec Cosign.*

### 90.5. Intégration de Harbor dans le pipeline Jenkins

Une étape `Publish to Harbor` a été intégrée dans le Jenkinsfile.

Elle utilise le credential `harbor-robot-devsecops` pour authentifier Jenkins auprès du registre privé.

Les principales opérations sont :

1. Récupération sécurisée des identifiants avec `withCredentials`.
2. Authentification Docker avec `docker login` et `--password-stdin`.
3. Étiquetage des images avec le numéro du build Jenkins.
4. Publication des images avec `docker push`.
5. Déconnexion du registre avec `docker logout`.

Depuis l'étape 63, le numéro de build est remplacé par le Git SHA du commit.

Images publiées :

```text
harbor.devsecops.local:8443/devsecops/devsecops-api:<GIT_SHA>
harbor.devsecops.local:8443/devsecops/devsecops-portfolio:<GIT_SHA>
```

Les images correspondent respectivement à l'API et au frontend du projet.

![Publication des images dans Harbor](images/etape-61-publication-Harbor.png)

*Figure 90.5 — Publication des images Docker dans le registre Harbor.*
![Publication de l'image API dans Harbor](images/etape-61-publication-devesecops-api.png)

*Figure 90.6 — Vérification complémentaire de la publication de l'image API.*

### 90.6. Validation de l'intégration Jenkins–Harbor

Le build Jenkins numéro **13** a terminé avec succès.

Résultats du pipeline :

| Étape | Résultat |
|---|---|
| Checkout SCM | SUCCESS |
| Install API Dependencies | SUCCESS |
| API Tests | SUCCESS |
| Install Frontend Dependencies | SUCCESS |
| Frontend Build | SUCCESS |
| Build Docker Images | SUCCESS |
| Prepare Security Reports | SUCCESS |
| Trivy API Scan | SUCCESS |
| Trivy Frontend Scan | SUCCESS |
| Publish to Harbor | SUCCESS |
| Post Actions | SUCCESS |

La vérification dans l'interface Harbor confirme la présence des deux dépôts dans le projet privé `devsecops` :

| Dépôt | Artefacts |
|---|---:|
| `devsecops/devsecops-api` | 1 |
| `devsecops/devsecops-portfolio` | 1 |

Le projet Harbor affiche une consommation de stockage de **93,46 MiB**.

**Conclusion :** l'intégration Jenkins–Harbor est opérationnelle. Les images de l'API et du frontend sont publiées dans le registre privé à l'issue du pipeline CI/CD.

## Étapes 93 à 95 : Harbor avancé — étude théorique (non réalisée)

- **Scan automatique (93)** : Harbor peut lancer Trivy à chaque push. Il complète le scan du pipeline,
  car une image déjà publiée peut devenir vulnérable quand une nouvelle CVE est annoncée.
- **Rétention (94)** : une règle garde par exemple les 10 derniers tags et supprime les autres. Le
  *garbage collection* libère ensuite l'espace disque.

| Critère (95) | GHCR | Harbor |
|---|---|---|
| Hébergement | GitHub | Serveur à administrer |
| Droits | Liés au dépôt et au compte GitHub | Projets, rôles et robot accounts |
| Scan et rétention | À ajouter dans la CI | Intégrés |
| Usage adapté | Projet déjà sur GitHub | Entreprise, réseau privé |

## Étapes 96 et 97 : génération et validation des SBOM avec CycloneDX

### 96.1. Présentation du SBOM

Un SBOM (*Software Bill of Materials*) est un inventaire structuré des composants logiciels utilisés par une application.

Il permet notamment de :

- connaître les dépendances directes et transitives ;

- identifier les versions des composants ;

- faciliter la recherche de composants vulnérables ;

- améliorer la traçabilité de la chaîne d'approvisionnement logicielle ;

- contribuer à l'analyse des licences open source.

CycloneDX est un format standard permettant de représenter ces informations.

### 96.2. Génération des SBOM

Les deux fichiers générés par Trivy sont :

```text

api-sbom.cdx.json

frontend-sbom.cdx.json

```

Le format utilisé est CycloneDX JSON.

### 96.3. Validation des résultats

Les fichiers générés ont été contrôlés. Les résultats obtenus sont :

| Propriété | API | Frontend |
|---|---:|---:|
| Format | CycloneDX | CycloneDX |
| Version de spécification | 1.7 | 1.7 |
| Nombre de composants | 108 | 50 |
Le nombre total est de 158 composants, sans déduplication entre les deux applications.

### Première génération des SBOM

Deux inventaires logiciels CycloneDX JSON ont été générés et validés :

- `reports/api-sbom.json`
- `reports/frontend-sbom.json`

![Génération des SBOM](images/etape-59-SBOM.png)

### 96.4. Captures des résultats

![Génération des SBOM](images/etape-71-SBOM.png)

*Figure 96.1 — Génération des SBOM avec CycloneDX.*

![SBOM de l'API](images/etape-71-api-sbom.png)

*Figure 96.2 — Résultat du SBOM de l'API.*

![SBOM du frontend](images/etape-71-frontend-sbom.png)

*Figure 96.3 — Résultat du SBOM du frontend.*

![Validation des SBOM](images/etape-71.png)

*Figure 96.4 — Vérification des fichiers SBOM générés.*

**Conclusion :** les deux applications disposent d'un inventaire logiciel au format CycloneDX 1.7.

---

## Étapes 99 et 100 : signature des images avec Cosign

Après le scan, le job `images` publie les images sur GHCR avec le SHA du commit comme tag, puis signe
leur digest. La signature est « sans clé » : GitHub fournit une identité temporaire au workflow, il n'y
a donc aucune clé privée à stocker.

| Image (tag `1883e97`) | Résultat |
|---|---|
| `ghcr.io/ferid-saad/devsecops-api` | signée et vérifiée |
| `ghcr.io/ferid-saad/devsecops-api-migrate` | signée et vérifiée |
| `ghcr.io/ferid-saad/devsecops-portfolio` | signée et vérifiée |

Commande de vérification :

```bash
cosign verify \
  --certificate-identity https://github.com/ferid-saad/devsecops-portfolio/.github/workflows/ci.yml@refs/heads/activite-5 \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  ghcr.io/ferid-saad/devsecops-api:1883e97
```

Elle contrôle deux choses : l'image n'a pas été modifiée, et elle vient bien de ce workflow. Le
workflow lance cette vérification juste après la signature :

![Images signées et vérifiées](images/etape-100-cosign.png)

## Étapes 98 et 101 à 105 : supply chain — étude théorique (non réalisée)

- **SBOM de release (98)** : joindre le SBOM à chaque release permet de savoir, des mois plus tard, si
  une version livrée contient un composant devenu vulnérable.
- **Provenance (101, 102)** : une attestation signée indique quel dépôt, quel commit et quel workflow
  ont produit l'image. L'action `actions/attest-build-provenance` la génère et
  `gh attestation verify` la contrôle.
- **in-toto (103)** : format qui décrit et signe chaque étape de fabrication d'un artefact.
- **SLSA (103)** : niveaux de confiance du build. Le niveau 1 demande une provenance, le niveau 2 une
  provenance signée par une plateforme hébergée, le niveau 3 un build isolé et difficile à falsifier.
  Ce projet signe ses images sur une plateforme hébergée mais ne publie pas encore de provenance : il
  n'atteint donc formellement aucun de ces niveaux. Ajouter l'attestation permettrait de viser le
  niveau 2.
- **Refus d'une image non signée (104, 105)** : `cosign verify` renvoie une erreur sans signature
  valide, ce qui arrête le pipeline avant le déploiement. Dans Kubernetes, une policy Kyverno
  `verifyImages` applique la même règle à l'entrée du cluster.

## Étape 71 : inventaire des dépendances et audit de sécurité

### 71.1. Objectif

L'inventaire des dépendances permet d'identifier les bibliothèques utilisées par le frontend et l'API, de connaître les versions déclarées dans les fichiers `package.json` et de vérifier les versions verrouillées dans les fichiers `package-lock.json`.

Deux rapports JSON ont été générés à partir des manifestes et des fichiers de verrouillage :

- `frontend-dependencies-clean.json` : inventaire des dépendances directes du frontend.
- `api-dependencies-clean.json` : inventaire des dépendances directes de l'API.

Chaque entrée contient le nom du paquet, la version déclarée et la version verrouillée.

### 71.2. Inventaire des dépendances du frontend

**Dépendances directes :**

| Dépendance | Version déclarée | Version verrouillée |
|---|---|---|
| canvas-confetti | ^1.9.3 | 1.9.4 |
| lucide-react | ^0.468.0 | 0.468.0 |
| next | ^15.1.0 | 15.5.31 |
| react | ^19.0.0 | 19.3.1 |
| react-dom | ^19.0.0 | 19.3.1 |

**Dépendances de développement :**

| Dépendance | Version déclarée | Version verrouillée |
|---|---|---|
| @types/canvas-confetti | ^1.9.0 | 1.9.0 |
| @types/node | ^22.10.1 | 22.20.5 |
| @types/react | ^19.0.1 | 19.3.0 |
| @types/react-dom | ^19.0.1 | 19.3.0 |
| postcss | ^8.5.18 | 8.5.35 |
| typescript | ^5.7.2 | 5.9.3 |

### 71.3. Inventaire des dépendances de l'API

| Dépendance | Version déclarée | Version verrouillée |
|---|---|---|
| cors | ^2.8.6 | 2.8.6 |
| express | ^5.3.0 | 5.3.0 |
| express-rate-limit | ^8.7.6 | 8.7.6 |
| helmet | ^9.0.0 | 9.0.0 |
| pg | ^8.23.1 | 8.23.1 |
| zod | ^4.6.7 | 4.6.7 |

### 71.4. Génération et validation des rapports JSON

Les rapports ont été générés automatiquement avec Node.js à partir de `package.json` et `package-lock.json`.

Résultat de la génération :

| Composant | Dépendances | Dépendances de développement | Versions manquantes |
|---|---:|---:|---:|
| Frontend | 5 | 6 | 0 |
| API | 6 | 0 | 0 |

Les deux fichiers JSON ont été validés avec `JSON.parse()`.

Une vérification complémentaire a confirmé l'absence de chemins locaux Windows dans les rapports.

**Fichiers générés :**

- `frontend-dependencies-clean.json`
- `api-dependencies-clean.json`

Ces rapports présentent les dépendances directes. Les fichiers `package-lock.json` conservent les informations détaillées nécessaires à la résolution de l'arbre complet des dépendances.

### 71.5. Audit de sécurité des dépendances

Les commandes suivantes ont été utilisées :

```powershell
npm audit --prefix api
npm audit
```

Les deux audits ont retourné :

```text
found 0 vulnerabilities
```

Les rapports Trivy précédemment générés indiquaient également zéro vulnérabilité pour l'API et le frontend.

Il faut distinguer les contrôles réalisés :

- **Inventaire des dépendances :** identification des bibliothèques et de leurs versions.
- **npm audit :** recherche de vulnérabilités connues dans les dépendances npm.
- **Trivy :** analyse de sécurité complémentaire des composants et artefacts concernés.

Ces outils apportent des contrôles complémentaires dans la chaîne DevSecOps.

### 71.6. Capture de l'inventaire

![Inventaire des dépendances](images/etape-72-inventaire-des-dependances.png)

*Figure 71.1 — Inventaire des dépendances du projet.*

### 71.7. Conclusion

L'inventaire des dépendances directes du frontend et de l'API a été généré et validé. Les versions déclarées ont été comparées aux versions verrouillées.

Les audits npm réalisés n'ont signalé aucune vulnérabilité. Les résultats Trivy précédemment obtenus complètent cette vérification.

## Complément : analyse des licences open source

### Licences 1 — Objectif et méthode

L'analyse des licences open source permet d'identifier les informations de licence déclarées pour les composants logiciels intégrés au frontend et à l'API.

Cette analyse repose sur les deux rapports SBOM au format CycloneDX 1.7 :

- `reports/api-sbom.json`
- `reports/frontend-sbom.json`

Les métadonnées ont été examinées à partir des propriétés `components` et `licenses` des fichiers JSON.

L'objectif est de dresser un inventaire des licences déclarées et de repérer les composants pour lesquels aucune information de licence exploitable n'est présente dans le SBOM.

### Licences 2 — Résultats de l'API

Le SBOM de l'API contient 108 composants et 112 occurrences de métadonnées de licence.

| Licence | Occurrences |
|---|---:|
| MIT | 84 |
| GPL-2.0-only | 8 |
| ISC | 6 |
| GPL-2.0-or-later | 4 |
| LGPL-2.1-or-later | 3 |
| Apache-2.0 | 2 |
| BSD-2-Clause | 2 |
| BSD-3-Clause | 1 |
| MPL-2.0 | 1 |
| Zlib | 1 |
| **Total** | **112** |

### Licences 3 — Résultats du frontend

Le SBOM du frontend contient 50 composants et 54 occurrences de métadonnées de licence.

| Licence | Occurrences |
|---|---:|
| MIT | 21 |
| Apache-2.0 | 8 |
| GPL-2.0-only | 8 |
| GPL-2.0-or-later | 4 |
| LGPL-2.1-or-later | 3 |
| ISC | 2 |
| BSD-2-Clause | 2 |
| LGPL-3.0-or-later | 2 |
| BSD-3-Clause | 1 |
| CC-BY-4.0 | 1 |
| MPL-2.0 | 1 |
| Zlib | 1 |
| **Total** | **54** |

### Licences 4 — Composants sans licence déclarée

L'analyse a identifié deux composants sans métadonnée de licence exploitable dans chaque SBOM.

| SBOM | Composant | Résultat |
|---|---|---|
| API | alpine | Licence non déclarée |
| API | devsecops-api | Licence non déclarée |
| Frontend | alpine | Licence non déclarée |
| Frontend | portfolio-ferid-saad-nextjs | Licence non déclarée |

L'absence de métadonnée dans un SBOM ne signifie pas que le composant est dépourvu de licence.

Une vérification complémentaire doit être réalisée à partir des fichiers de licence, des métadonnées des paquets npm et des informations officielles des images de conteneurs concernées.

### Licences 5 — Interprétation des licences

Les résultats font apparaître plusieurs familles de licences :

- **MIT et ISC :** licences permissives autorisant une utilisation et une redistribution sous réserve du respect de leurs conditions.
- **Apache-2.0 :** licence permissive comprenant notamment des dispositions relatives aux brevets.
- **BSD-2-Clause et BSD-3-Clause :** licences permissives avec des obligations de conservation des mentions et conditions applicables.
- **GPL-2.0-only et GPL-2.0-or-later :** licences copyleft dont les obligations doivent être examinées selon les modalités de modification et de redistribution.
- **LGPL-2.1-or-later et LGPL-3.0-or-later :** licences copyleft avec des dispositions spécifiques, notamment pour les bibliothèques.
- **MPL-2.0 :** licence copyleft au niveau des fichiers concernés.
- **Zlib :** licence permissive.
- **CC-BY-4.0 :** licence nécessitant notamment une attribution appropriée.

La présence d'une licence dans le SBOM ne constitue pas, à elle seule, une preuve de conformité juridique.

### Licences 6 — Limites et recommandations

Cette analyse repose sur les métadonnées présentes dans les SBOM au moment de leur génération.

Elle ne constitue pas un audit juridique exhaustif et ne vérifie pas automatiquement toutes les obligations de redistribution.

Les recommandations sont les suivantes :

1. Vérifier les licences des quatre composants sans métadonnée exploitable.
2. Examiner les composants déclarant des licences GPL et LGPL.
3. Conserver les notices de licence et les mentions de copyright requises.
4. Actualiser les SBOM après toute modification significative des dépendances.
5. Intégrer progressivement les contrôles de licences dans le pipeline CI/CD.

### Licences 7 — Conclusion

L'analyse automatisée des deux SBOM CycloneDX 1.7 a permis d'identifier 108 composants pour l'API et 50 pour le frontend.

Elle a recensé respectivement 112 et 54 occurrences de métadonnées de licence, ainsi que deux composants sans licence déclarée dans chaque SBOM.

Ces résultats fournissent une première visibilité sur les licences des composants du projet et permettent d'identifier les points nécessitant une vérification complémentaire.

**Bilan de l'activité 5 :** l'intégration de GitHub Actions, la génération des SBOM CycloneDX, l'inventaire des dépendances, les audits npm et l'analyse des métadonnées de licences constituent les éléments documentés de cette activité DevSecOps.

### Licences 8 — Capture d'écran des résultats

![Analyse des licences open source - API et frontend](images/etape-73-analyse-licences.png)

# Activité 6 — Floci, Terraform et Kubernetes

Les étapes marquées « étude théorique » sont expliquées mais n'ont pas été réalisées.

## Étapes 106 et 107 : Floci, un AWS local

Floci est un émulateur AWS open source. Il tourne dans un conteneur sur la VM `admin-ansible` :

```bash
docker run -d --name floci -p 4566:4566 \
  -e FLOCI_BASE_URL=http://192.168.50.88:4566 floci/floci
docker ps --filter name=floci
```

`FLOCI_BASE_URL` indique l'adresse à renvoyer aux clients. Sans elle, Floci répond `localhost`, une
adresse inutilisable depuis le poste Windows.

![Floci démarré](images/etape-106-floci.png)

L'AWS CLI utilise un profil dédié avec des identifiants fictifs (`test`) :

```powershell
aws configure set aws_access_key_id test --profile floci
aws configure set aws_secret_access_key test --profile floci
aws configure set region us-east-1 --profile floci
aws --profile floci --endpoint-url http://192.168.50.88:4566 sts get-caller-identity
```

## Étapes 108 et 109 : bucket S3, envoi et récupération d'un fichier

```powershell
$ep = "http://192.168.50.88:4566"
aws --profile floci --endpoint-url $ep s3 mb s3://demo-portfolio
aws --profile floci --endpoint-url $ep s3 cp test-s3.txt s3://demo-portfolio/
aws --profile floci --endpoint-url $ep s3 cp s3://demo-portfolio/test-s3.txt recu.txt
```

![Envoi et récupération dans S3](images/etape-109-s3.png)

## Étapes 110 à 116 : autres services Floci — étude théorique (non réalisée)

- **SQS (110)** : file d'attente. L'API dépose un message et un autre programme le lit plus tard ; l'API
  n'attend pas la fin du traitement.
- **DynamoDB (111)** : base NoSQL clé-valeur, sans serveur à gérer.
- **Lambda (112)** : fonction exécutée à la demande, sans serveur permanent.
- **Secrets Manager (113)** : stockage de secrets, lus par l'application au démarrage.
- **API Express et Floci (114)** : après l'enregistrement d'un message de contact, l'API enverrait une
  notification dans SQS avec le SDK AWS. Seule l'URL de l'endpoint change entre Floci et le vrai AWS.

```text
POST /api/contact -> API Express -> PostgreSQL (message)
                                 -> SQS (notification)
```

- **Compose et CI (115, 116)** : Floci s'ajoute comme service dans Docker Compose ou comme *service
  container* dans GitHub Actions, pour tester sans compte AWS.

La file SQS et la table DynamoDB sont créées avec Terraform à l'étape 121.

## Étape 117 : Floci, LocalStack et AWS

| Critère | Floci | LocalStack | AWS |
|---|---|---|---|
| Licence | MIT | Compte et jeton obligatoires depuis mars 2026 | Service commercial |
| Coût | Gratuit | Offre gratuite non commerciale, puis payante | À l'usage |
| Services | Une partie d'AWS | Selon l'offre choisie | Tous |
| Fidélité | Émulation, à confirmer sur AWS | Émulation, à confirmer sur AWS | Référence |
| Usage en CI | Sans jeton | Avec un jeton | Avec des identifiants, facturé |

Source pour LocalStack : https://blog.localstack.cloud/localstack-single-image-next-steps/

## Étape 118 : installation de Terraform

```powershell
winget install --id Hashicorp.Terraform -e
terraform version
```

![Version de Terraform](images/etape-118-terraform-version.png)

## Étapes 119 et 120 : premier projet Terraform

```text
infra/terraform/
├── providers.tf   # provider AWS dirigé vers Floci
├── main.tf        # ressources S3, SQS et DynamoDB
├── variables.tf   # adresse de Floci, région, projet, environnement
└── outputs.tf     # noms et URL des ressources créées
```

Chaque service utilisé a son endpoint dans `providers.tf`. S'il en manque un, la requête part vers le
vrai AWS.

| Commande | Rôle |
|---|---|
| `terraform init` | Télécharge le provider AWS |
| `terraform fmt` | Met les fichiers en forme |
| `terraform validate` | Vérifie la cohérence de la configuration |
| `terraform plan` | Montre les changements prévus, sans rien modifier |

![Initialisation et validation](images/etape-120-plan.png)

## Étapes 121 et 122 : création et vérification des ressources

Extrait de `main.tf` :

```hcl
resource "aws_sqs_queue" "notifications" {
  name                      = "${local.prefix}-notifications"
  message_retention_seconds = 86400 # 1 jour
}
```

`terraform apply` crée quatre ressources : un bucket S3, son versionnement, une file SQS et une table
DynamoDB.

![Résultat de terraform apply](images/etape-121-apply.png)

L'AWS CLI confirme leur présence dans Floci. Le bucket `demo-portfolio` est celui de l'étape 108, créé
sans Terraform.

![Vérification avec AWS CLI](images/etape-122-verification.png)

## Étape 123 : destruction des ressources

```powershell
terraform destroy
aws --profile floci --endpoint-url $ep s3 ls
```

Les quatre ressources sont supprimées. Le bucket `demo-portfolio` reste présent : Terraform ne détruit que
les ressources inscrites dans son state.

![Résultat de terraform destroy](images/etape-123-destroy.png)

## Étapes 124 à 133 : Terraform avancé

Toute la partie 124 à 132 s'exécute avec un seul script, sur Floci dans Docker Desktop :

```bash
bash scripts/terraform-avance.sh
```

```text
infra/
├── terraform/                 # premier projet (étapes 119 à 123)
├── terraform-avance/
│   ├── main.tf                # appelle le module
│   ├── backend.tf             # state distant et verrouillage
│   ├── environnements/        # dev.tfvars, staging.tfvars, prod.tfvars
│   └── modules/portfolio/     # bucket S3, file SQS, table DynamoDB
└── terragrunt/
    ├── racine.hcl             # partie commune
    └── dev/ staging/ prod/    # valeurs propres à chaque environnement
```

### Étapes 124 et 125 : module et environnements

Le module `portfolio` est écrit une fois, puis utilisé par les trois environnements. Seules les valeurs
changent :

| | dev | staging | prod |
|---|---|---|---|
| Versionnement du bucket | Non | Oui | Oui |
| Conservation des notifications | 1 jour | 4 jours | 14 jours |

![Trois environnements créés](images/etape-125-environnements.png)

### Étapes 126 et 127 : state distant

`terraform.tfstate` relie le code aux ressources réelles. Terraform le compare au code pour calculer le plan.
Il peut contenir des secrets : il n'est donc jamais envoyé dans Git.

Il est stocké dans le bucket S3 `portfolio-terraform-state` de Floci, avec un fichier par environnement. Une
erreur en DEV ne peut pas toucher PROD. Le versionnement du bucket permet de restaurer un ancien state.

### Étape 128 : verrouillage

Avec `use_lockfile = true`, Terraform crée un fichier `.tflock` dans S3 pendant chaque opération. Une deuxième
exécution simultanée est refusée, ce qui évite de corrompre le state :

![Deuxième exécution bloquée](images/etape-128-verrou.png)

### Étapes 129 et 130 : analyse du code dans le pipeline

Le job `sast` de GitHub Actions analyse `infra/terraform-avance` avec Trivy. Les problèmes `HIGH` et `CRITICAL`
bloquent le pipeline. Une seule règle est ignorée, avec sa justification dans le code : l'utilisation d'une clé
KMS personnelle.

Pour tester ce contrôle, une Pull Request autorise volontairement l'accès public au bucket. Trivy la refuse avec
les règles `AWS-0086` et `AWS-0087` :

![Pipeline échoué](images/etape-130-pipeline-echoue.png)

### Étape 131 : OpenTofu

Le même code fonctionne sans modification avec OpenTofu. Il suffit de remplacer la commande `terraform` par
`tofu`.

![Infrastructure créée avec OpenTofu](images/etape-131-opentofu.png)

### Étape 132 : Terragrunt

Terragrunt évite de répéter la configuration. `racine.hcl` contient la partie commune, et le nom du dossier
donne l'environnement. Une seule commande déploie les trois :

```bash
terragrunt run --all -- apply
```

![Trois environnements avec Terragrunt](images/etape-132-terragrunt.png)

### Étape 133 : Pulumi — étude théorique (non réalisée)

Pulumi décrit l'infrastructure avec un langage de programmation. Exemple en TypeScript :

```ts
import * as aws from '@pulumi/aws';

for (const env of ['dev', 'staging', 'prod']) {
  new aws.s3.Bucket(`portfolio-${env}`);
}
```

| Critère | Terraform | OpenTofu | Pulumi |
|---|---|---|---|
| Langage | HCL | HCL | TypeScript, Python, Go… |
| Licence | BUSL | Open source (MPL 2.0) | Open source (Apache 2.0) |
| Point fort | Le plus répandu | Très proche de Terraform, gouvernance ouverte | Vrai langage de programmation |

## Étapes 134 et 135 : Terraform + Ansible — étude théorique (non réalisée)

```text
Terraform (crée la machine) -> Ansible (la configure) -> Docker / K3s -> application
```

Terraform décrit **ce qui existe** (machines, réseaux, buckets) ; Ansible décrit **comment la machine est
configurée** (paquets, services, fichiers). Le playbook de l'étape 43 couvre la partie Ansible. Tout
supprimer puis tout reconstruire par script prouve que l'environnement est reproductible.

## Étapes 136 et 137 : cluster K3s

K3s a d'abord été installé sur la VM Ubuntu `admin-ansible` :

![Cluster K3s sur la VM Ubuntu](images/etape-137-cluster.png)

Cette VM s'est révélée trop lente pour l'application : PostgreSQL s'arrêtait pendant son initialisation.
L'application est donc déployée sur un second cluster K3s, créé avec **k3d** dans Docker Desktop. k3d
exécute le vrai K3s dans des conteneurs : les manifests et les commandes `kubectl` sont les mêmes.

```powershell
winget install --id k3d.k3d -e
k3d cluster create portfolio --image rancher/k3s:v1.36.8-k3s1 --agents 1 -p "80:80@loadbalancer" -p "443:443@loadbalancer"
kubectl get nodes -o wide
```

![Cluster K3s créé avec k3d](images/etape-137-cluster-k3d.png)

## Étapes 138 à 142 : namespace, Deployments et Services

```text
k8s/
├── 00-namespace.yaml   # namespace portfolio
├── 10-postgres.yaml    # volume, Deployment et Service de PostgreSQL
├── 20-api.yaml         # Deployment et Service de l'API
└── 30-frontend.yaml    # Deployment et Service du frontend
```

Les images viennent de GHCR et portent le SHA du commit. Un *initContainer* applique les migrations
Prisma avant le démarrage de l'API. Le mot de passe de la base est généré au déploiement et placé dans
un Secret : il n'est jamais écrit dans Git.

Le script `scripts/k8s/activite-6.sh` déploie l'application, puis vérifie chaque étape :

```bash
bash scripts/k8s/activite-6.sh
```

![Deployments, Pods et Services](images/etape-140-deploiement.png)

## Étape 143 : communication du frontend avec l'API

Le frontend appelle `http://api:4000`. `api` est le nom du Service Kubernetes, que le DNS du cluster
traduit en adresse IP. Le message envoyé au frontend arrive bien dans PostgreSQL :

![Message relu dans PostgreSQL](images/etape-143-message-en-base.png)

Portfolio ouvert depuis le poste Windows avec
`kubectl port-forward -n portfolio svc/frontend 3200:80` :

![Portfolio sur K3s](images/etape-143-portfolio-k3s.png)

# Activité 7 — Kubernetes : configuration, disponibilité et sécurité

Les étapes marquées « étude théorique » sont expliquées mais n'ont pas été réalisées. Les autres sont
exécutées et vérifiées sur le cluster k3d par un seul script :

```bash
bash scripts/k8s/activite-7.sh
```

## Étapes 144 à 146 : cluster automatisé — étude théorique (non réalisée)

Un rôle Ansible installerait K3s (téléchargement, service, droits du kubeconfig) et Vagrant créerait la VM
avant de lancer ce rôle. `vagrant destroy` puis `vagrant up` prouveraient que le cluster est
reproductible. Vagrant n'a pas pu être utilisé dans la VM (voir les étapes 44 et 45). Avec k3d, le même
principe tient en deux commandes : `k3d cluster delete portfolio`, puis `k3d cluster create portfolio`.

## Étapes 147 à 150 : configuration et persistance

| Ressource | Contenu | Utilisée par |
|---|---|---|
| ConfigMap `api-config` | `NODE_ENV`, `PORT` | API |
| ConfigMap `frontend-config` | `API_URL` | Frontend |
| Secret `portfolio-db` | Identifiants et URL de PostgreSQL | API et PostgreSQL |
| PersistentVolumeClaim `postgres-data` | Données de PostgreSQL (1 Gi) | PostgreSQL |

Test de persistance (150) : un message est enregistré, le Pod PostgreSQL est supprimé, puis le message est
relu dans le nouveau Pod. Les deux messages envoyés sont toujours présents.

## Étapes 151 et 152 : Ingress

`k8s/40-ingress.yaml` dirige `portfolio.local` vers le frontend et `portfolio.local/api` vers l'API.
L'Ingress Controller est Traefik, fourni avec K3s.

![Ingress portfolio.local](images/etape-152-ingress.png)

Pour l'ouvrir dans un navigateur, ajouter `127.0.0.1 portfolio.local` au fichier `hosts` du poste.

## Étapes 153 à 155 : HTTPS avec cert-manager

`k8s/tls/certificat.yaml` crée une autorité de certification locale, puis un certificat pour
`portfolio.local`. cert-manager le renouvelle automatiquement avant son expiration.

![Certificats et accès HTTPS](images/etape-155-https.png)

![Portfolio en HTTPS dans le navigateur](images/etape-155-navigateur.png)

Le code `0` signifie que le certificat est reconnu valide quand on fournit notre autorité à `curl`. Un
navigateur affiche un avertissement, car il ne connaît pas cette autorité locale.

## Étapes 156 à 160 : santé et montée en charge

| Élément | Configuration | Rôle |
|---|---|---|
| `startupProbe` | `/api/health`, 5 minutes au plus | Laisse le temps de démarrer |
| `readinessProbe` | `/api/health` toutes les 10 s | Retire du trafic un Pod qui n'est pas prêt |
| `livenessProbe` | `/api/health` toutes les 20 s | Redémarre un conteneur bloqué |
| `requests` | 50m CPU, 64 Mi | Ressources réservées |
| `limits` | 500m CPU, 256 Mi | Maximum autorisé |

Le HorizontalPodAutoscaler ajoute des réplicas de l'API, jusqu'à 3, quand l'usage moyen du processeur
dépasse 70 % des `requests` :

![HorizontalPodAutoscaler](images/etape-160-hpa.png)

## Étapes 161 à 164 : RBAC

Le ServiceAccount `portfolio-app` n'a qu'un droit : lire la ConfigMap `api-config`.

![Test des permissions](images/etape-164-rbac.png)

Lire les Secrets et supprimer des Pods lui sont refusés.

## Étapes 165 et 166 : conteneurs sans privilèges

```yaml
securityContext:
  runAsNonRoot: true
  seccompProfile:
    type: RuntimeDefault
# pour chaque conteneur
securityContext:
  allowPrivilegeEscalation: false
  capabilities:
    drop: [ALL]
```

Le namespace applique le profil `restricted`, le plus strict. Le profil `baseline` bloque seulement les
réglages dangereux, comme `privileged`. Le Pod privilégié de test est refusé, avec la liste des règles
qu'il ne respecte pas :

![Pod refusé par le profil restricted](images/etape-166-pod-security.png)

## Étapes 167 à 169 : NetworkPolicies

Tout le trafic entrant est interdit par défaut. Seuls ces flux sont autorisés :

```text
Traefik -> frontend -> API -> PostgreSQL
Traefik -> API
```

Le frontend joint l'API, alors que le Pod `intrus`, placé dans le même namespace, est rejeté :

![Pod non autorisé rejeté](images/etape-169-networkpolicy.png)

## Étape 170 : Cilium — étude théorique (non réalisée)

Cilium remplace le réseau du cluster et utilise eBPF, qui exécute des programmes dans le noyau Linux. Il
permet des règles plus fines, par exemple autoriser `GET /api/projects` mais pas `POST`. Hubble affiche les
flux réseau acceptés et refusés.

## Étapes 171 à 176 : Kyverno

| Policy | Règle |
|---|---|
| `interdire-tag-latest` | Version d'image précise obligatoire |
| `interdire-conteneurs-privilegies` | `privileged: true` interdit |
| `imposer-run-as-non-root` | `runAsNonRoot: true` obligatoire |
| `imposer-ressources` | `requests` et `limits` obligatoires |

Elles utilisent le type `ValidatingPolicy`, qui remplace l'ancien `ClusterPolicy` dans les versions
récentes de Kyverno. Le Deployment de test enfreint les quatre règles et il est refusé :

![Deployment refusé par Kyverno](images/etape-176-kyverno.png)

## Étape 177 : OPA Gatekeeper — étude théorique (non réalisée)

| Critère | Kyverno | OPA Gatekeeper |
|---|---|---|
| Langage des règles | YAML et expressions CEL | Principalement Rego |
| Prise en main | Plus simple pour un habitué de Kubernetes | Rego est à apprendre |
| Au-delà de la validation | Modifie et génère des ressources, vérifie les signatures | Surtout validation et modification |
| Usage hors de Kubernetes | Limité | OPA sert aussi à des API et à Terraform |

## Étapes 178 à 184 : gestion des secrets — étude théorique (non réalisée)

- **Vault (178, 179)** stocke les secrets de façon centralisée, chiffrée et avec un journal des accès.
- **External Secrets Operator (180 à 182)** copie un secret de Vault, ou de Secrets Manager dans Floci,
  vers un Secret Kubernetes, et le met à jour régulièrement.
- **Sealed Secrets (183)** chiffre un secret pour pouvoir le mettre dans Git. Seul le cluster possède la
  clé de déchiffrement.
- **Rotation (184)** : une variable d'environnement n'est lue qu'au démarrage. Après la rotation du mot de
  passe, il faut donc redémarrer les Pods.

Dans ce projet, le Secret est généré au déploiement. Il n'est pas dans Git, mais sa rotation est manuelle.

## Étapes 185 à 189 : scan du cluster et détection — étude théorique (non réalisée)

- **Trivy Operator et Kubescape (185 à 187)** analysent en continu les images et la configuration des
  ressources présentes dans le cluster.
- **Falco (188, 189)** surveille les appels système pendant l'exécution et signale par exemple un shell
  ouvert dans un conteneur ou la lecture de `/etc/shadow`.

Ces outils se complètent : Trivy et Kyverno agissent **avant** l'exécution, Falco **pendant**.

# Activité 8 — Helm, GitOps et observabilité

## Étapes 190 à 192 : Helm Chart

```text
charts/portfolio/
├── Chart.yaml
├── values.yaml         # images, tags, réplicas, ressources, Ingress
├── values-scale.yaml   # davantage de réplicas
└── templates/          # frontend, API, PostgreSQL, ConfigMaps, Ingress
```

Les templates remplacent les valeurs fixes des manifests par des variables, par exemple
`{{ .Values.api.replicas }}`. Le mot de passe de la base n'est pas dans le chart : il vient d'un Secret
créé avant l'installation.

![Résultat de helm lint](images/etape-191-helm-lint.png)

## Étape 193 : installation

```bash
helm install portfolio charts/portfolio -n portfolio-helm --wait
```

![Résultat de helm install](images/etape-193-helm-install.png)

## Étape 194 : mise à jour

```bash
helm upgrade portfolio charts/portfolio -n portfolio-helm -f charts/portfolio/values-scale.yaml --wait
```

Le frontend passe à 3 réplicas et l'API à 2 :

![Résultat de helm upgrade](images/etape-194-helm-upgrade.png)

## Étape 195 : retour en arrière

`helm rollback portfolio 1` rétablit la première version. L'historique garde les trois opérations :

![Résultat de helm rollback](images/etape-195-helm-rollback.png)

## Étapes 196 à 198 : Kustomize

```text
kustomize/
├── base/               # ressources communes
└── overlays/
    ├── dev/            # 1 réplica
    ├── staging/        # 2 réplicas
    └── prod/           # 3 réplicas
```

Chaque overlay change le namespace, les réplicas, l'adresse de l'Ingress et `API_URL`. PostgreSQL garde
toujours un seul réplica.

![Différences entre les environnements](images/etape-198-environnements.png)

## Étape 199 : déploiement de DEV

```bash
kubectl apply -k kustomize/overlays/dev
```

![Environnement DEV](images/etape-199-kustomize-dev.png)

## Étape 200 : Helm et Kustomize

| Critère | Helm | Kustomize |
|---|---|---|
| Principe | Templates et variables | YAML de base et modifications par environnement |
| Lisibilité | Les templates se lisent moins bien | Les fichiers restent du YAML valide |
| Historique et rollback | Intégrés | Par Git ou Argo CD |
| Installation | Outil à installer | Inclus dans `kubectl` |
| Usage adapté | Distribuer une application à d'autres | Gérer ses propres environnements |

## Étapes 201 et 202 : images du registre

Les manifests utilisent les images publiées sur GHCR avec le SHA du commit, et non des images construites
localement. Elles sont publiques, donc aucun `imagePullSecret` n'est nécessaire. Avec un registre privé
comme Harbor, il faudrait un Secret de type `docker-registry` contenant un robot account en lecture seule.

## Étapes 203 et 204 : contrôle des signatures — étude théorique (non réalisée)

Une policy Kyverno de type `ImageValidatingPolicy` vérifierait la signature Cosign avant d'accepter un Pod.
Une image non signée, ou signée par un autre workflow, serait refusée. Dans ce projet, la signature est
vérifiée par le workflow GitHub Actions juste après la publication (étape 100).

## Étapes 205 à 207 : GitOps avec Argo CD

```bash
bash scripts/k8s/activite-8-argocd.sh
```

Le dépôt [devsecops-portfolio-gitops](https://github.com/ferid-saad/devsecops-portfolio-gitops) décrit
l'état souhaité du cluster. Argo CD le lit et applique les changements : personne ne déploie à la main.

![Applications Argo CD](images/etape-207-applications.png)

## Étape 209 : self-healing

On passe le frontend de DEV à 4 réplicas avec `kubectl scale`. Argo CD constate l'écart avec Git et rétablit
la valeur d'origine :

![Retour automatique à la valeur de Git](images/etape-209-self-healing.png)

## Étapes 211 à 215 : trois environnements

Un `ApplicationSet` génère une application Argo CD par environnement :

| Environnement | Namespace | Réplicas frontend et API |
|---|---|---|
| dev | `gitops-dev` | 1 |
| staging | `gitops-staging` | 2 |
| production | `gitops-production` | 3 |

Une version est promue de DEV vers STAGING, puis PRODUCTION, en recopiant son tag avec `promouvoir.sh`.
L'image n'est jamais reconstruite. Les trois environnements utilisent la même empreinte `c9d32376…`, celle
qui a été signée avec Cosign à l'étape 99 :

![Même empreinte dans les trois environnements](images/etape-214-digest.png)

![Interface d'Argo CD](images/etape-215-argocd.png)

## Étapes 208, 210 et 213 : livraison et promotion d'une version

Une livraison est un commit dans le dépôt GitOps. Le script `promouvoir.sh` vérifie que l'image existe, change
son tag dans l'environnement demandé, puis pousse le commit :

```bash
bash promouvoir.sh dev 83e2b17
```

La version `83e2b17` ajoute les métriques de l'API et corrige le style du site. Elle est d'abord déployée en
DEV :

![Nouvelle version en DEV](images/etape-210-dev-nouvelle-version.png)

Puis le même tag est promu en STAGING et en PRODUCTION :

![Même version dans les trois environnements](images/etape-213-promotion.png)

![Portfolio en production](images/etape-213-portfolio-production.png)

## Étapes 216 et 217 : pipeline jusqu'au dépôt GitOps

Le workflow GitHub Actions teste, scanne, construit, génère le SBOM, signe et publie les images. La mise à
jour du dépôt GitOps reste volontairement manuelle avec `promouvoir.sh`. Pour l'automatiser, le pipeline
aurait besoin d'un jeton limité à ce seul dépôt. Une fois le commit poussé, Argo CD déploie sans autre action.

## Étape 218 : migrations à la livraison

Dans les environnements GitOps, un *initContainer* applique les migrations Prisma avant chaque démarrage de
l'API. À l'activité 9, elles sont exécutées une seule fois par un Job (`k8s/rollouts/migration.yaml`).
Un hook Argo CD `PreSync` lancerait ce Job automatiquement avant chaque synchronisation.

## Étapes 219 à 223 : Prometheus, Grafana et métriques de l'API

```bash
bash scripts/k8s/activite-8-monitoring.sh
```

Le chart `kube-prometheus-stack` installe Prometheus et Grafana. L'API expose `/metrics` avec `prom-client` :
nombre de requêtes, codes de réponse et durée, par route. Cette adresse n'est pas publiée par l'Ingress. Un
`ServiceMonitor` demande à Prometheus de la lire toutes les 15 secondes.

![API surveillée par Prometheus](images/etape-223-metriques.png)

## Étape 224 : tableau de bord

Le tableau de bord est versionné dans `k8s/monitoring/dashboard.yaml`. Il affiche la disponibilité, les
requêtes, les erreurs, la latence, les Pods disponibles, le processeur, la mémoire et les redémarrages.

![Tableau de bord Grafana](images/etape-224-grafana.png)

## Étape 225 : suppression d'un Pod

Kubernetes recrée aussitôt le Pod supprimé. La disponibilité reste à 100 %, car le second réplica de STAGING
continue de répondre :

![Pod recréé](images/etape-225-pod-recree.png)

## Étapes 226 à 233 : traces et logs — étude théorique (non réalisée)

- **OpenTelemetry (226, 227)** instrumente le frontend et l'API pour enregistrer chaque étape d'une requête.
- **Correlation ID (228)** : le frontend crée un identifiant, l'envoie dans un en-tête et l'API l'écrit dans
  ses logs. On retrouve ainsi tous les messages d'une même requête.
- **Tempo (229, 230)** stocke les traces et montre le temps passé dans Next.js, Express et PostgreSQL.
- **Loki (231, 232)** centralise les logs de tous les Pods, même après leur suppression.
- **Corrélation (233)** : Grafana permet de passer d'un pic d'erreurs (métrique) à la requête concernée
  (trace), puis à son message d'erreur (log).

## Étapes 234 à 237 : SLI, SLO et alerte

| Terme | Définition | Dans ce projet |
|---|---|---|
| SLI | Mesure réelle | Part des requêtes sans erreur 5xx sur 5 minutes |
| SLO | Objectif interne | 99 % |
| SLA | Engagement contractuel envers un client | Aucun |

`k8s/monitoring/regles.yaml` définit deux alertes : `ApiSloNonRespecte`, sous 99 % pendant 2 minutes, et
`ApiIndisponible`, sans aucun Pod disponible pendant 1 minute. Elles renvoient vers le
[runbook](docs/runbooks/api-slo.md).

## Étapes 238 et 239 : OWASP ZAP — étude théorique (non réalisée)

Le DAST teste l'application en cours d'exécution, de l'extérieur, comme le ferait un attaquant. Il complète
Semgrep et CodeQL, qui lisent le code. Un scan de base signale par exemple des en-têtes de sécurité absents.

## Étapes 240 à 242 : test de charge k6

`tests/k6/api.js` simule 10 utilisateurs sur STAGING pendant 70 secondes. Le test échoue si l'un des seuils est
dépassé :

| Seuil | Résultat |
|---|---|
| Moins de 1 % d'erreurs | 0 % sur 3 402 requêtes |
| 95 % des réponses en moins de 500 ms | 6,29 ms |

![Résultat du test k6](images/etape-240-k6.png)

# Activité 9 : livraison progressive, données, identité et réseau

La démonstration est regroupée dans un script, qui utilise l'espace `portfolio-rollouts` :

```bash
bash scripts/k8s/activite-9-rollouts.sh
```

## Étape 243 : Argo Rollouts

Argo Rollouts ajoute à Kubernetes une ressource `Rollout`. Elle remplace le `Deployment` et gère les livraisons
Blue/Green et Canary. La base est migrée par un Job avant le démarrage de l'API.

![Installation d'Argo Rollouts](images/etape-243-argo-rollouts.png)

## Étape 244 : Blue/Green

Les deux versions complètes tournent en même temps. Les visiteurs utilisent `api-active`, pendant que la
nouvelle version est vérifiée sur `api-preview`. Après validation, tout le trafic bascule d'un seul coup.

Seule la nouvelle version possède la page `/metrics` : le script s'en sert pour prouver la bascule.

![Bascule Blue/Green](images/etape-244-blue-green.png)

## Étapes 245 et 246 : Canary

La nouvelle version reçoit le trafic par paliers : 10 %, 25 %, 50 %, puis 100 %. Le trafic est réparti selon le
nombre de Pods. Avec 10 réplicas, le palier de 25 % est donc arrondi à 3 Pods.

![Progression Canary](images/etape-246-canary.png)

| | Blue/Green | Canary |
|---|---|---|
| Bascule | En une fois | Progressive |
| Utilisateurs touchés par une erreur | Tous, après la bascule | Une partie |
| Pods nécessaires | Le double | Presque le même nombre |
| Retour arrière | Immédiat, tant que l'ancienne version tourne | Arrêt de la progression |

## Étape 247 : retour arrière automatique

Pendant la progression, Prometheus mesure toutes les 15 secondes le taux d'erreurs 5xx de la nouvelle version.
Deux mesures à 5 % d'erreurs ou plus annulent la livraison (`k8s/rollouts/analyse.yaml`).

La version défectueuse est simulée : `/api/skills` répond 500, mais `/api/health` reste correct. Les sondes de
Kubernetes ne voient donc pas le problème. L'analyse Prometheus le détecte et annule la livraison, alors que
3 Pods sur 10 étaient touchés :

![Retour arrière automatique](images/etape-247-rollback.png)

L'état `Degraded` signale que la livraison demandée a échoué. Les 10 Pods de la version stable continuent de
servir l'application.

## Étape 248 : Feature Flags — étude théorique (non réalisée)

Un *feature flag* active une fonctionnalité sans redéployer l'application. OpenFeature fournit une interface
commune : le code ne dépend pas du fournisseur choisi. Exemple pour le formulaire de contact :

```js
if (await client.getBooleanValue('formulaire-contact', false)) {
  // afficher le formulaire
}
```

Un flag sépare la livraison du code de son activation. Il faut le supprimer lorsqu'il ne sert plus.

## Étapes 249 à 252 : CloudNativePG — étude théorique (non réalisée)

CloudNativePG est un opérateur Kubernetes spécialisé dans PostgreSQL.

| | Deployment PostgreSQL (ce projet) | CloudNativePG |
|---|---|---|
| Instances | 1 | 1 primaire et des réplicas |
| Panne du primaire | Attente du redémarrage du Pod | Bascule automatique vers un réplica |
| Sauvegarde | À écrire soi-même | Planifiée vers un stockage S3 |
| Restauration à une date précise | Non | Oui, avec les journaux WAL |
| Mise en place | Simple | Opérateur à installer |

La sauvegarde vers Floci utiliserait un bucket S3, comme celui créé avec Terraform à l'activité 6.

## Étapes 253 à 256 : Velero — étude théorique (non réalisée)

Velero sauvegarde les ressources Kubernetes et les volumes dans un bucket S3 :

```bash
velero backup create portfolio --include-namespaces portfolio
kubectl delete namespace portfolio
velero restore create --from-backup portfolio
```

Argo CD recrée l'application depuis Git, mais pas les données. Velero complète donc GitOps en sauvegardant aussi
les volumes. Une sauvegarde n'est fiable que si sa restauration a été testée.

## Étapes 257 à 261 : Keycloak — étude théorique (non réalisée)

Keycloak centralise les comptes et la connexion. L'application ne voit jamais le mot de passe :

1. Le portfolio redirige l'utilisateur vers Keycloak.
2. Après la connexion, Keycloak renvoie un code, échangé contre un jeton JWT signé.
3. Le frontend envoie ce jeton à l'API.
4. L'API vérifie la signature, l'expiration et le rôle.

| Rôle | Droits prévus |
|---|---|
| `user` | Lire le portfolio, envoyer un message |
| `developer` | Consulter les métriques |
| `admin` | Lire les messages de contact |

L'API doit répondre **401** sans jeton valide et **403** si le rôle est insuffisant.

## Étapes 262 à 265 : Service Mesh — étude théorique (non réalisée)

Un *service mesh* ajoute un proxy au réseau de l'application, sans modifier son code.

| | Istio | Linkerd |
|---|---|---|
| Fonctions | Très nombreuses | Essentielles |
| Ressources | Plus importantes | Plus légères |
| Apprentissage | Plus long | Plus simple |

Avec **mTLS**, le frontend et l'API prouvent chacun leur identité et chiffrent leurs échanges. En mode `STRICT`,
une connexion non chiffrée est refusée. Le mesh répartit aussi les requêtes selon un pourcentage exact, sans
dépendre du nombre de Pods comme dans la démonstration Canary ci-dessus.

Dans ce projet, les NetworkPolicy de l'activité 7 limitent déjà qui peut contacter l'API et la base, mais
elles ne chiffrent pas le trafic.

## Étapes 266 à 268 : identité des pipelines

**OIDC (266)** remplace un secret permanent par un jeton temporaire, émis pour chaque exécution. Le projet
l'utilise déjà : Cosign signe les images avec l'identité du workflow GitHub, sans clé privée à conserver. Pour
un fournisseur cloud, AWS échangerait ce même jeton contre des droits temporaires. Cette partie n'est pas
réalisée, car Floci est un émulateur local.

**Runners dans Kubernetes (267, 268) — étude théorique (non réalisée)** : Actions Runner Controller crée un
Pod par job, puis le supprime. Les règles à appliquer sont :

- un namespace réservé aux runners ;
- un ServiceAccount sans droit sur les autres namespaces ;
- des runners éphémères, pour ne rien conserver entre deux jobs ;
- aucun runner personnel sur un dépôt public, car une Pull Request externe pourrait y exécuter du code.

Le moindre privilège est déjà appliqué aux workflows : lecture seule par défaut, et droits de publication
accordés uniquement au job `images`.

## Limite du laboratoire

Le PC dispose de 16 Go de mémoire. Avec tous les outils actifs, le cluster ne répondait plus correctement.
`scripts/k8s/economie.sh pause` arrête les composants non utilisés sans rien supprimer, et
`economie.sh reprise` relance Argo CD, qui rétablit DEV et PRODUCTION depuis Git.

# Activité 10 : plateforme, FinOps et gestion d'incident

Les étapes marquées « étude théorique » sont expliquées mais n'ont pas été réalisées.

## Étapes 269 et 270 : GitLab CI/CD — étude théorique (non réalisée)

Une partie du pipeline, écrite pour GitLab dans `.gitlab-ci.yml` :

```yaml
stages: [test, scan]

tests:
  stage: test
  image: node:24-alpine
  script: [npm ci, npm test]

secrets:
  stage: scan
  image:
    name: zricethezav/gitleaks:v8.30.1
    entrypoint: [""]
  script: [gitleaks git . --redact]
```

| | Jenkins | GitHub Actions | GitLab CI/CD |
|---|---|---|---|
| Configuration | `Jenkinsfile` (Groovy) | YAML dans `.github/workflows` | `.gitlab-ci.yml` |
| Runners | Agents à gérer soi-même | Fournis, ou personnels | Fournis, ou personnels |
| Secrets | Credentials Jenkins | Secrets du dépôt, OIDC | Variables protégées, OIDC |
| Sécurité | Dépend des plugins installés | Permissions par job | Permissions par projet, scans intégrés |
| Maintenance | Serveur et plugins à mettre à jour | Aucune | Aucune sur gitlab.com |
| Intégration Git | Par plugin et webhook | Native avec GitHub | Native avec GitLab |

## Étapes 271 à 273 : Flux CD — étude théorique (non réalisée)

Flux surveille aussi un dépôt Git et synchronise le cluster. Il pourrait lire le même dépôt
`devsecops-portfolio-gitops`, car il sait appliquer un dossier Kustomize.

| | Argo CD (ce projet) | Flux CD |
|---|---|---|
| Interface web | Oui, intégrée | Non, ligne de commande |
| Organisation | Une ressource `Application` par déploiement | Plusieurs contrôleurs spécialisés |
| Ressources consommées | Plus élevées | Plus faibles |
| Point fort | Visualiser l'état des applications | Léger, entièrement géré par Git |

Il ne faut pas laisser les deux outils gérer les mêmes ressources : ils annuleraient leurs changements.

## Étapes 274 à 277 : plusieurs clusters — étude théorique (non réalisée)

Un second cluster serait créé avec `k3d cluster create`, puis ajouté à Argo CD. Le PC de 16 Go ne permet pas de
faire tourner deux clusters complets.

| | ApplicationSet | Karmada |
|---|---|---|
| Rôle | Crée une application Argo CD par cluster | Répartit une application entre plusieurs clusters |
| Panne d'un cluster | Pas de bascule automatique | Peut déplacer les réplicas vers un autre cluster |
| Complexité | Faible, déjà utilisé ici pour trois environnements | Élevée, avec son propre plan de contrôle |

## Étapes 278 à 284 : Crossplane — étude théorique (non réalisée)

Crossplane crée l'infrastructure depuis Kubernetes. La plateforme définit une ressource simple, et le développeur
donne seulement quelques valeurs :

```yaml
apiVersion: plateforme.example.org/v1alpha1
kind: WebApplication
metadata:
  name: portfolio
spec:
  frontend: ghcr.io/ferid-saad/devsecops-portfolio:83e2b17
  api: ghcr.io/ferid-saad/devsecops-api:83e2b17
  environment: dev
  replicas: 1
```

- La **XRD** définit les champs acceptés par `WebApplication`.
- La **Composition** décrit ce qui est créé : Namespace, Deployments, Services, Ingress, ConfigMap et base.

| | Terraform | Crossplane |
|---|---|---|
| Exécution | À la demande, avec `apply` | En continu, dans le cluster |
| État | Fichier `terraform.tfstate` | Ressources Kubernetes |
| Modification manuelle | Vue au prochain `plan` | Corrigée automatiquement |
| Prérequis | Un exécutable | Un cluster Kubernetes |

## Étapes 285 à 287 : kro — étude théorique (non réalisée)

kro regroupe plusieurs ressources Kubernetes en une seule, décrite dans un `ResourceGraphDefinition`. Il déduit
l'ordre de création à partir des liens entre les ressources.

| | Helm | Kustomize | Crossplane | kro |
|---|---|---|---|---|
| Principe | Modèles et valeurs | Base et modifications | Infrastructure et API sur mesure | API sur mesure |
| Exécution | Sur le poste ou par Argo CD | Sur le poste ou par Argo CD | Dans le cluster | Dans le cluster |
| Ressources cloud | Non | Non | Oui | Avec un autre opérateur |
| Usage conseillé | Distribuer une application | Adapter par environnement | Offrir de l'infrastructure en libre-service | Simplifier un groupe de ressources |

Ce projet utilise Helm et Kustomize (activité 8).

## Étapes 293 et 294 : architecture en couches

```text
Applications     Next.js, API Express, PostgreSQL
      ^
Platform         GitHub Actions, GHCR, Argo CD, Argo Rollouts, Kyverno, Prometheus, Grafana
      ^
Infrastructure   Docker, K3s (k3d), Traefik, cert-manager, Terraform, Floci, Ansible
```

Chaque couche utilise seulement les services de la couche inférieure. Un développeur modifie l'application sans
avoir à connaître les détails du cluster.

## Étape 295 : métriques DORA

`scripts/dora.sh` les calcule depuis l'historique du dépôt GitOps :

![Livraisons enregistrées dans Git](images/etape-295-dora.png)

| Métrique | Question | Résultat |
|---|---|---|
| Deployment Frequency | À quelle fréquence livre-t-on ? | 1 livraison en production, 3 au total |
| Lead Time for Changes | Combien de temps entre le commit et la production ? | 13 minutes |
| Change Failure Rate | Quelle part des livraisons échoue ? | 0 sur 3 |
| Mean Time to Recovery | Combien de temps pour rétablir le service ? | 224 secondes, lors de la panne simulée |

Ces chiffres portent sur une seule journée. Ils montrent la méthode, mais ne permettent pas encore de juger les
performances du projet.

## Étapes 297, 299 et 300 : FinOps

`scripts/k8s/activite-10-finops.sh` compare les ressources demandées au maximum consommé sur 24 heures, test de
charge compris :

![Ressources demandées et consommées](images/etape-297-finops.png)

Le CPU est surdimensionné partout, ainsi que la mémoire du frontend. La mémoire de l'API est au contraire trop
juste : 59 Mi utilisés pour 64 Mi demandés.

| Conteneur | CPU avant | CPU après | RAM avant | RAM après |
|---|---|---|---|---|
| api | 50m | 25m | 64Mi | 96Mi |
| frontend | 50m | 25m | 128Mi | 96Mi |
| postgres | 50m | 25m | 64Mi | 64Mi |

Le conteneur `migrate` demande 128 Mi au démarrage. Kubernetes réserve cette valeur pour tout le Pod de l'API :
augmenter sa mémoire à 96 Mi ne réserve donc rien de plus.

## Étape 301 : effet sur les coûts

Sur un cloud, le coût des nœuds dépend surtout des ressources réservées. Pour STAGING, avec deux réplicas :

| | Avant | Après | Différence |
|---|---|---|---|
| CPU réservé | 250m | 125m | −50 % |
| Mémoire réservée | 576 Mi | 512 Mi | −11 % |

L'économie n'est réelle que si elle permet d'utiliser moins de nœuds ou des nœuds plus petits. **OpenCost (298)**,
non installé, convertirait ces ressources en coût par application.

## Étapes 302 à 306 : Chaos Engineering

Chaos Mesh (302) et la latence réseau (304) n'ont pas été réalisés. Les deux autres pannes ont été provoquées avec
`kubectl` :

| Panne | Réaction observée |
|---|---|
| Suppression d'un Pod (303, voir étape 225) | Pod recréé, disponibilité de 100 % |
| Arrêt complet de l'API (305) | Alerte `ApiIndisponible`, puis retour à la normale |

![Indisponibilité détectée](images/etape-305-indisponibilite.png)

Prometheus et ses alertes ont identifié chaque panne (306). Loki et Tempo ne sont pas installés : les logs sont lus
avec `kubectl logs`.

## Étapes 307 à 311 : gestion d'incident

```bash
bash scripts/k8s/economie.sh pause
bash scripts/k8s/activite-10-incident.sh
```

Une version défectueuse est livrée sur STAGING. L'alerte se déclenche après 196 secondes :

![Alerte active](images/etape-308-alerte.png)

Le [runbook](docs/runbooks/api-slo.md) conduit aux logs, qui donnent la cause. Le retour arrière rétablit ensuite
le service :

![Retour arrière et chronologie](images/etape-310-rollback.png)

L'analyse complète est dans le [post-mortem](docs/post-mortems/2027-01-01-api-staging.md).

## 👤 Auteur

**Ferid Saad**
- 📧 Email : [fersd2018@gmail.com](mailto:fersd2018@gmail.com)
- 📞 Téléphone : [+216 97 460 346](tel:+21697460346)
- 📍 Localisation : Tozeur, Tunisie
- 🐙 GitHub : [github.com/ferid-saad](https://github.com/ferid-saad)
