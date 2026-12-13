# demo-web-statique-3 : développement

Site web statique en HTML, CSS et JavaScript, contrôlé et testé avec la bibliothèque standard de Python.
L'installation et l'utilisation sont dans [README.md](README.md).

| Dossier | Contenu |
|---|---|
| `demo-web-statique-3/` | site statique, et ses tests |
| `data/` | données de l'utilisateur, séparées du code |

## Prérequis

- `make`
- Python 3.11 ou plus récent
- Docker

## Lancer

Le site répond sur `http://127.0.0.1:8000` ; `PORT` change le port.

| Cible | Lance |
|---|---|
| `make run-local` | le site, en local |
| `make run-docker` | le site, dans un conteneur |

## Autres commandes

`make` seul affiche la liste de toutes les commandes.

| Commande | Effet |
|---|---|
| `make test-all` | tout vérifier : les trois commandes suivantes |
| `make test-lint` | contrôler les pages |
| `make test-unit` | lancer les tests unitaires |
| `make test-func` | lancer les tests fonctionnels : l'application lancée comme par un utilisateur |
| `make image-build` | construire l'image |

## Authentification GitHub

Le dépôt est sur GitHub : `git push` et les commandes `gh` demandent d'être connecté, une fois par poste.

| Commande | Effet |
|---|---|
| `make gh-auth` | se connecter à GitHub, ou montrer le compte connecté et ses droits |
| `make gh-access-check` | dire quels droits sont accordés et lesquels manquent |
| `make gh-access-grant` | se connecter si besoin, puis accorder les droits qui manquent |

La connexion et l'accord des droits affichent un code à saisir sur https://github.com/login/device. `gh auth refresh -h github.com -r <droit>` retire un droit.

## Publication du site

Chaque envoi sur `main` publie le dossier `demo-web-statique-3/site/` sur GitHub Pages, après le contrôle et les tests, par
`.github/workflows/pages.yml`. Le site est **public sur Internet**, même depuis un dépôt privé. GitHub n'ouvre Pages à un
dépôt privé qu'avec une offre payante.

| Commande | Effet |
|---|---|
| `make gh-pages-enable` | activer Pages et publier le site |
| `make gh-pages-status` | donner l'adresse du site |
| `make gh-pages-disable` | retirer le site, après confirmation |

Si l'offre GitHub gratuite refuse Pages au dépôt privé, `gh-pages-enable` propose de le rendre public : son code, son
historique et les adresses des auteurs deviennent alors visibles de tous.

Tant que Pages n'est pas activé, le workflow ne publie rien. L'adresse est en général
`https://<compte>.github.io/demo-web-statique-3/`, ou sous le domaine personnalisé du compte s'il en a un : les liens du site
sont relatifs pour rester valables dans un sous-dossier.

## Données

Ce projet n'enregistre pas de données.

## Installation

`./install.sh` copie l'application chez l'utilisateur et la configure, `./uninstall.sh` la retire. Voir
[README.md](README.md). Après une modification du code, relancer `./install.sh` pour mettre la copie à jour.

## Réglages

Les réglages sont des variables d'environnement, décrites dans `.env.example`. Pour les fixer sur ce poste, copier ce
fichier en `.env`, qui n'est pas versionné.
