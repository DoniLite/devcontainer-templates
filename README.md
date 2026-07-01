# devcontainer-templates

Modèles de devcontainer réutilisables, pensés pour un usage "sandbox jetable" :
cloner un projet sur une machine peu utilisée pour coder (peu de stockage,
pas toujours de setup natif), travailler dedans, puis tout nettoyer sans
laisser de traces sur le disque.

## Philosophie

- **Copie, pas de dépendance live.** Chaque profil dans `stacks/` est copié
  dans le projet cible (`.devcontainer/`) et personnalisé, pas référencé à
  distance. Ça reste portable même si ce repo et le projet ne sont pas clonés
  au même endroit (utile en déplacement).
- **Un profil = une stack éprouvée.** Le premier profil,
  `node-monorepo-postgres-redis-mailhog`, est extrait et validé depuis le
  devcontainer du projet `obaas-survey` (Nest + Nuxt + Postgres + Redis +
  Mailhog).

## Structure

```
stacks/<nom-du-profil>/       Fichiers .devcontainer prêts à copier (avec placeholders)
scripts/new-project.sh        Scaffold un .devcontainer dans un projet cible
scripts/devcontainer-clean.sh Nettoie un projet précis (containers + volumes + image)
scripts/docker-reclaim-space.sh  Nettoyage global Docker (toutes les stacks de la machine)
```

## Utiliser un profil

```bash
./scripts/new-project.sh ../mon-projet \
  --name "Mon Projet" \
  --frontend-dir web \
  --backend-dir api \
  --db-name mon_projet
```

Ça copie `stacks/node-monorepo-postgres-redis-mailhog/` dans
`../mon-projet/.devcontainer/` et remplace les placeholders
(`__PROJECT_NAME__`, `__PROJECT_SLUG__`, `__FRONTEND_DIR__`,
`__BACKEND_DIR__`, `__DB_NAME__`).

Ensuite :
1. Vérifier `devcontainer.json` / `docker-compose.yml` générés.
2. S'assurer que les dossiers `web/` et `api/` (ou autres noms choisis) existent.
3. Si le projet dépend d'un registre privé (ex: packages GitHub), définir le
   token comme variable d'environnement **utilisateur** persistante sur la
   machine (`setx NOM_VAR "valeur"` sous Windows/PowerShell, ou export dans
   `~/.bashrc`/`~/.zshrc` sous Linux) — jamais dans un fichier du repo.
4. Ouvrir dans VS Code → "Dev Containers: Reopen in Container".

## Nettoyage (usage jetable)

Avant de manquer d'espace ou de ranger le laptop :

```bash
# Nettoyer un seul projet (containers, volumes nommés, image buildée)
./scripts/devcontainer-clean.sh ../mon-projet/.devcontainer

# Nettoyage global Docker Desktop (TOUTES les stacks de la machine)
./scripts/docker-reclaim-space.sh --yes
```

`devcontainer-clean.sh` cible un seul projet. `docker-reclaim-space.sh` est
volontairement plus agressif (équivalent `docker system prune -af
--volumes`) — à utiliser seulement quand on veut repartir de zéro sur toute
la machine.

## Ajouter un nouveau profil de stack

1. Copier un dossier existant sous `stacks/` comme point de départ.
2. Adapter le `Dockerfile` (image de base, outils CLI installés).
3. Adapter `docker-compose.yml` (services d'infra nécessaires : DB, cache,
   message queue...).
4. Adapter `post-create.sh` (commande d'installation des dépendances).
5. Garder les placeholders `__PROJECT_NAME__` / `__PROJECT_SLUG__` /
   `__DB_NAME__` si pertinents, en ajouter d'autres si besoin (et les
   déclarer comme option dans `scripts/new-project.sh`).

### Roadmap (stacks à couvrir plus tard)

D'après les projets existants, les profils suivants seraient utiles à
ajouter quand le besoin se présente (pas de raison de les préconstruire à
l'aveugle) :

- **Go** (backend API / bot / service) — plusieurs projets existants dans ce
  registre.
- **Rust** (CLI / serveur self-hosted, ex. serveur mail) — quelques projets
  existants.
- **Vue/Nuxt seul** (sans backend Nest à côté) pour les sites plus simples.

## Notes machine (laptop Windows peu utilisé pour coder)

- Docker Desktop doit être lancé manuellement s'il n'a pas démarré avec
  Windows (`Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"`
  ou juste le lancer depuis le menu Démarrer).
- Les chemins commençant par `/` passés à `docker compose exec` depuis Git
  Bash peuvent être réécrits en chemin Windows (MSYS path conversion). Si
  une commande échoue avec un chemin bizarre du style
  `C:/Program Files/Git/...`, relancer avec `MSYS_NO_PATHCONV=1` devant la
  commande.
