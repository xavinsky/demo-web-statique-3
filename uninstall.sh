#!/bin/sh
# Retire demo-web-statique-3. --purge supprime aussi les données et la configuration, --no-purge les garde ; sans option, la
# question est posée.
set -eu

purge=ask
case "${1-}" in
    "") ;;
    --purge) purge=yes ;;
    --no-purge) purge=no ;;
    *)
        echo "utilisation : ./uninstall.sh [--purge | --no-purge]" >&2
        exit 2
        ;;
esac

launcher="$HOME/.local/bin/demo-web-statique-3"
completion="${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion/completions/demo-web-statique-3"
zsh_completion="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/completions/demo-web-statique-3.zsh"
zshrc="${ZDOTDIR:-$HOME}/.zshrc"
zshrc_start="# >>> complétion demo-web-statique-3, ajoutée par demo-web-statique-3 >>>"
zshrc_end="# <<< complétion demo-web-statique-3 <<<"
# Configuration de shell modulaire, lue par bash et zsh, quand elle existe.
shell_dir="$HOME/.config_shell.d/common"
shell_file="$shell_dir/90-completion-demo-web-statique-3.sh"
marker="# Installé par demo-web-statique-3 (install.sh)"
lib_dir="$HOME/.local/lib/demo-web-statique-3"
lib_marker="$lib_dir/.installed-by-demo-web-statique-3"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/demo-web-statique-3"
config="$config_dir/config.toml"

# La question est posée avant de rien retirer : Ctrl+C abandonne sans rien changer.
if [ "$purge" = ask ]; then
    purge=no
    if [ -e "$config" ]; then
        printf '%s' "Supprimer aussi la configuration $config ? [o/N] : "
        read -r reply || reply=""
        case "$reply" in
            o | O | oui | y | Y | yes) purge=yes ;;
        esac
    fi
fi

if grep -qxF "$marker" "$launcher" 2>/dev/null; then
    rm -f "${launcher:?}"
    echo "Commande retirée : $launcher"
else
    echo "La commande demo-web-statique-3 n'est pas installée."
fi



for file in "$completion" "$zsh_completion" "$shell_file"; do
    if grep -qxF "$marker" "$file" 2>/dev/null; then
        rm -f "${file:?}"
        echo "Complétion retirée : $file"
    fi
done

# Seul le bloc ajouté par install.sh est retiré, et seulement s'il est entier.
if grep -qxF "$zshrc_start" "$zshrc" 2>/dev/null && grep -qxF "$zshrc_end" "$zshrc"; then
    rewritten=$(mktemp)
    sed "/^$zshrc_start\$/,/^$zshrc_end\$/d" "$zshrc" > "$rewritten"
    # Recopié dans le fichier, qui garde ainsi ses droits et reste un lien s'il en était un.
    cat "$rewritten" > "$zshrc"
    rm -f "${rewritten:?}"
    echo "Lignes de complétion retirées de $zshrc"
fi

# Conteneurs arrêtés, images et réseaux de ce projet, reconnus à leur étiquette.
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    label="xmdevseed.project=demo-web-statique-3"
    # Un conteneur arrêté, laissé par « docker compose up », retiendrait son image.
    for container in $(docker ps -aq --filter "label=$label" --filter status=exited --filter status=created); do
        docker rm "$container" >/dev/null
    done
    for image in $(docker images -q --filter "label=$label" | sort -u); do
        docker image rm "$image" >/dev/null || echo "Image $image conservée." >&2
    done
    for network in $(docker network ls -q --filter "label=$label"); do
        docker network rm "$network" >/dev/null || echo "Réseau $network conservé." >&2
    done
    echo "Images et réseaux Docker du projet retirés."
else
    echo "Docker indisponible : les images du projet restent en place." >&2
fi

if [ -e "$lib_marker" ]; then
    rm -rf "${lib_dir:?}"
    echo "Code retiré : $lib_dir"
fi

if [ "$purge" = yes ]; then
    rm -f "${config:?}"
    rmdir "${config_dir:?}" 2>/dev/null || :
    echo "Configuration et données supprimées."
else
    echo "Configuration et données conservées."
fi
