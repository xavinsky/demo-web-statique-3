# Carte du projet

## Interdits : ne jamais lire

- `.env` : mots de passe et jetons en local
- `data/private/**` : données non publiables

## Règles

- Les données vont dans `data/`, jamais à côté du code.
- Tout fichier ou dossier ajouté est décrit ici.

## Arborescence

- `**/__pycache__/**` : caches de Python
- `.agents/` : ressources des agents
- `.agents/arbo.md` : cette carte
- `.agents/docs/` : connaissance du projet
- `.agents/docs/README.md` : ce qu'on range dans les documents
- `.agents/references/` : sources à consulter
- `.agents/references/README.md` : ce qu'on range dans les références
- `.agents/skills/` : méthodes de travail
- `.agents/skills/README.md` : ce qu'on range dans les skills
- `.agents/skills/verifier/` : skill de vérification
- `.agents/skills/verifier/SKILL.md` : contrôler et tester avant de conclure
- `.claude/` : réglages de Claude Code
- `.claude/settings.json` : mémoire désactivée, interdits et confirmations
- `.claude/skills` : lien vers `.agents/skills`
- `.env.example` : réglages disponibles, sans valeur réelle
- `.git/**` : dépôt git
- `.github/` : réglages GitHub
- `.github/workflows/` : workflows GitHub Actions
- `.github/workflows/ci.yml` : CI : contrôle, tests et image
- `.github/workflows/pages.yml` : publication du site sur GitHub Pages
- `.gitignore` : fichiers non versionnés
- `AGENTS.md` : consignes pour les agents IA
- `CLAUDE.md` : consignes de Claude Code, qui importe AGENTS.md
- `Makefile` : commandes du projet : test, lint, run
- `README.DEV.md` : développement : commandes make, tests, réglages
- `README.md` : installation et utilisation de l'outil
- `demo-web-statique-3/` : site statique, en HTML, CSS et JavaScript
- `demo-web-statique-3/Dockerfile` : image de production : nginx sans droits root
- `demo-web-statique-3/check.py` : contrôle des pages
- `demo-web-statique-3/site/` : ce qui est servi
- `demo-web-statique-3/site/guides/` : catégorie du menu
- `demo-web-statique-3/site/guides/start.html` : page d'exemple
- `demo-web-statique-3/site/health` : contrôle de santé
- `demo-web-statique-3/site/index.html` : page d'accueil
- `demo-web-statique-3/site/script.js` : page affichée mise en évidence dans le menu
- `demo-web-statique-3/site/style.css` : styles
- `demo-web-statique-3/tests/` : tests unitaires
- `demo-web-statique-3/tests/__init__.py` : déclaration du paquet de tests
- `demo-web-statique-3/tests/test_site.py` : pages et liens
- `demo-web-statique-3/tests_func/` : tests fonctionnels
- `demo-web-statique-3/tests_func/__init__.py` : déclaration du paquet des tests fonctionnels
- `demo-web-statique-3/tests_func/test_site_func.py` : site servi et interrogé en HTTP
- `deploy/` : installation et publication
- `deploy/github/` : accès à GitHub
- `deploy/github/access.sh` : vérifie et accorde les droits de gh
- `deploy/publish/` : publication
- `deploy/publish/pages.sh` : activer, voir et retirer le site sur GitHub Pages
- `install.sh` : installe l'application pour l'utilisateur
- `uninstall.sh` : retire ce que install.sh a installé
- `xmdevseed.json` : réponses données à xmdevseed, rejouables
