#!/bin/sh
# Accès de gh à GitHub : se connecter, vérifier les droits dont le projet a besoin, accorder ceux qui manquent.
set -eu

needed="repo"

action=${1-}
case "$action" in
    auth | check | grant) ;;
    *) echo "utilisation : access.sh auth | check | grant" >&2; exit 2 ;;
esac

if [ "$action" = auth ]; then
    gh auth status >/dev/null 2>&1 || gh auth login -h github.com
    exec gh auth status
fi

if ! gh auth status >/dev/null 2>&1; then
    if [ "$action" = check ]; then
        echo "gh n'est pas connecté à GitHub : make gh-access-grant" >&2
        exit 1
    fi
    gh auth login -h github.com
fi

# Droits accordés, lus dans l'en-tête de réponse de GitHub.
headers=$(gh api -i user)
granted=$(printf '%s\n' "$headers" | tr -d '\r' | sed -n 's/^[Xx]-[Oo][Aa]uth-[Ss]copes: *//p' | tr -d ' ')

has() {
    case ",$granted," in
        *",$1,"*) return 0 ;;
    esac
    return 1
}

missing=""
for scope in $needed; do
    # Le droit d'écriture sur les paquets comprend leur lecture.
    if has "$scope" || { [ "$scope" = read:packages ] && has write:packages; }; then
        printf 'accordé   %s\n' "$scope"
    else
        printf 'manquant  %s\n' "$scope"
        missing="${missing:+$missing,}$scope"
    fi
done

if [ -z "$missing" ]; then
    echo "Les droits nécessaires sont accordés."
elif [ "$action" = check ]; then
    echo "Pour les accorder : make gh-access-grant" >&2
    exit 1
else
    gh auth refresh -h github.com -s "$missing"
fi
