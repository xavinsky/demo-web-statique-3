# demo-web-statique-3

Site web statique : `demo-web-statique-3`.

## Installation

Prérequis :

- Python 3.11 ou plus récent
- Docker

Récupérer ce dépôt, puis, à sa racine :

```bash
./install.sh
```

L'installation est pour l'utilisateur courant, sans droits root. Une fois faite, le dépôt n'est plus nécessaire.

| Installé | Emplacement |
|---|---|
| commande `demo-web-statique-3` | `~/.local/bin/` |
| code | `~/.local/lib/demo-web-statique-3/` |
| configuration | `~/.config/demo-web-statique-3/config.toml` |

La première installation pose les questions de configuration ; **Entrée** garde le défaut. Une réinstallation met le code
à jour et conserve la configuration et les données.

| Réglage de `config.toml` | Variable qui l'emporte | Effet |
|---|---|---|
| `port` | `PORT` | port de l'application |

## Désinstallation

```bash
~/.local/lib/demo-web-statique-3/uninstall.sh
```

Les conteneurs arrêtés, les images et les réseaux Docker du projet sont aussi retirés.

La désinstallation demande s'il faut aussi supprimer la configuration et les données. Pour répondre d'avance :

| Option | Configuration et données |
|---|---|
| `--purge` | supprimées |
| `--no-purge` | conservées |

## Utilisation

La commande `demo-web-statique-3` sert le site, à ouvrir dans un navigateur sur `http://127.0.0.1:8000`, ou sur le port choisi à
l'installation.


## Développement

Voir [README.DEV.md](README.DEV.md).
