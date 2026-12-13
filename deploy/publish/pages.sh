#!/bin/sh
# Publication du site sur GitHub Pages : l'activer, donner son adresse, la retirer.
set -eu

project_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$project_dir"

confirm() {
    printf '%s [o/N] : ' "$1" >&2
    read -r reply || reply=""
    case "$reply" in
        o | O | oui) ;;
        *)
            echo "Abandon." >&2
            exit 1
            ;;
    esac
}

# gh remplace {owner} et {repo} par ceux du dépôt courant.
pages="repos/{owner}/{repo}/pages"

# Adresse du site sur la sortie ; échoue, avec la réponse de GitHub, si Pages n'est pas activé.
address() {
    gh api "$pages" --jq .html_url 2>&1
}

# Étapes horodatées, sur la sortie d'erreur.
say() {
    printf '[%s] %s\n' "$(date +%H:%M:%S)" "$1" >&2
}

# GitHub prend en compte un changement de réglage avec du retard ; PAGES_DELAY change l'attente, en secondes.
delay=${PAGES_DELAY:-30}

pause() {
    say "Attente de $delay s : $1"
    sleep "$delay"
}

# Active Pages, avec le workflow pour source ; la réponse de GitHub reste dans « refusal ».
activate() {
    refusal=$(gh api --method POST "$pages" -f build_type=workflow 2>&1)
}

refused() {
    printf '%s\n' "$refusal" >&2
    echo "GitHub a refusé d'activer Pages." >&2
    exit 1
}

# Attend la fin des publications en cours, dont celle que lance un envoi sur main.
wait_runs() {
    tries=0
    while [ "$tries" -lt 60 ]; do
        running=$(gh run list --workflow pages.yml --json status --jq '[.[] | select(.status != "completed")] | length')
        [ "${running:-0}" != 0 ] || return 0
        say "Une publication est déjà en cours : attente de sa fin."
        sleep 10
        tries=$((tries + 1))
    done
}

# Lance la publication et attend son résultat ; en cas d'échec, montre la fin du journal de GitHub Actions.
deploy() {
    started=$(gh workflow run pages.yml) || return 1
    run=$(printf '%s\n' "$started" | sed -n 's|.*/actions/runs/\([0-9]*\).*|\1|p' | head -n 1)
    if [ -z "$run" ]; then
        pause "apparition de la publication."
        run=$(gh run list --workflow pages.yml --event workflow_dispatch --limit 1 --json databaseId --jq '.[0].databaseId')
    fi
    say "Publication lancée, journal complet : gh run view $run --log"
    gh run watch "$run" --interval 10 >/dev/null 2>&1 || true
    result=$(gh run view "$run" --json conclusion --jq .conclusion)
    say "Résultat de la publication : $result"
    [ "$result" != success ] || return 0
    gh run view "$run" --log-failed 2>/dev/null | tail -n 15 >&2 || true
    return 1
}

# Interroge le site publié, si curl est présent.
check_site() {
    command -v curl >/dev/null 2>&1 || return 0
    for attempt in 1 2 3 4 5 6; do
        code=$(curl -s -o /dev/null -L -w '%{http_code}' "$1") || code=000
        say "Le site répond $code (essai $attempt sur 6)."
        [ "$code" != 200 ] || return 0
        [ "$attempt" = 6 ] || sleep "$delay"
    done
    say "Le site ne répond pas encore ; son adresse peut mettre quelques minutes à suivre."
}

case "${1-}" in
    enable)
        activated=false
        if current=$(address); then
            say "Pages est déjà activé : $current"
        else
            say "Activation de Pages."
            if ! activate; then
                # Seul le refus lié à l'offre se règle en rendant le dépôt public.
                case "$refusal" in
                    *"plan does not support"*) ;;
                    *) refused ;;
                esac
                echo "Votre compte GitHub free ne permet pas de publier sur github.io avec un dépôt privé." >&2
                confirm "Voulez-vous rendre le dépôt public pour pouvoir publier sur github.io ? Code, historique et adresses des auteurs seront visibles de tous."
                gh repo edit --visibility public --accept-visibility-change-consequences
                pause "prise en compte du dépôt public."
                activate || refused
            fi
            activated=true
            pause "prise en compte de l'activation."
        fi
        wait_runs
        if ! deploy; then
            if [ "$activated" = false ]; then
                echo "La publication a échoué. Pour repartir de zéro : make gh-pages-disable puis make gh-pages-enable" >&2
                exit 1
            fi
            say "Pages est désactivé puis réactivé, avant un second essai."
            gh api --method DELETE "$pages" >/dev/null
            pause "prise en compte du retrait."
            activate || refused
            pause "prise en compte de l'activation."
            deploy || {
                echo "La publication a échoué. Pour repartir de zéro : make gh-pages-disable puis make gh-pages-enable" >&2
                exit 1
            }
        fi
        site=$(address)
        echo "Adresse du site : $site"
        check_site "$site"
        ;;
    status)
        if reply=$(address); then
            echo "$reply"
        else
            case "$reply" in
                *"HTTP 404"*) echo "Le site n'est pas publié : make gh-pages-enable" ;;
                *)
                    echo "$reply" >&2
                    exit 1
                    ;;
            esac
        fi
        ;;
    disable)
        confirm "Retirer le site de GitHub Pages ?"
        gh api --method DELETE "$pages"
        echo "Site retiré."
        ;;
    *)
        echo "utilisation : pages.sh enable | status | disable" >&2
        exit 2
        ;;
esac
