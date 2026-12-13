# demo-web-statique-3

**Première instruction** : lire `.agents/arbo.md` et vérifier qu'il couvre le projet. Au début de chaque session, lister
les noms des fichiers et dossiers, fichiers ignorés par git compris, sans les ouvrir. Pour chaque élément non couvert,
demander s'il peut être lu :

- oui : l'ajouter à l'arborescence, avec sa description ;
- non : l'ajouter aux interdits, ainsi qu'au `.gitignore` et aux réglages des harness.

Signaler aussi les entrées qui ne correspondent plus à rien.

## Projet

- `demo-web-statique-3` : site web statique (HTML, CSS et JavaScript).

Identifiants en anglais ; commentaires, documentation, journaux et messages de commit en français ; interface
en français.

Commandes : `make test-all` (ou `test-lint`, `test-unit`, `test-func`), `make run-local`.
Voir `README.DEV.md` ; l'usage de l'outil est dans `README.md`.

## Où chercher, où écrire

| Dossier | Contenu | Quand s'en servir |
|---|---|---|
| `.agents/skills/` | méthodes de travail | avant l'action qu'un skill décrit |
| `.agents/references/` | documentations et conventions externes | avant d'utiliser ce qu'elles décrivent |
| `.agents/docs/` | architecture, choix, contraintes | avant de modifier la conception |

## Règles

- **Ne jamais rien écrire dans la mémoire interne de l'agent.** Ce qui doit être conservé va dans `.agents/`, dans le
  dossier qui convient, et ce fichier le cite.
- Demander confirmation avant `git push` et avant tout déploiement.
- Avant de déclarer un travail terminé, suivre le skill `verifier`.
