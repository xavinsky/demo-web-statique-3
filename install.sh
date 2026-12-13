#!/bin/sh
# Installe demo-web-statique-3 pour l'utilisateur courant, sans droits root. Après l'installation, ce dossier n'est plus utilisé.
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
bin_dir="$HOME/.local/bin"
launcher="$bin_dir/demo-web-statique-3"
completion_dir="${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion/completions"
completion="$completion_dir/demo-web-statique-3"
zsh_completion_dir="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/completions"
zsh_completion="$zsh_completion_dir/demo-web-statique-3.zsh"
zshrc="${ZDOTDIR:-$HOME}/.zshrc"
zshrc_start="# >>> complétion demo-web-statique-3, ajoutée par demo-web-statique-3 >>>"
# Configuration de shell modulaire, lue par bash et zsh, quand elle existe.
shell_dir="$HOME/.config_shell.d/common"
shell_file="$shell_dir/90-completion-demo-web-statique-3.sh"
marker="# Installé par demo-web-statique-3 (install.sh)"
# Code et fichiers nécessaires au fonctionnement, remplacés à chaque installation. Jamais de données de l'utilisateur.
lib_dir="$HOME/.local/lib/demo-web-statique-3"
lib_marker="$lib_dir/.installed-by-demo-web-statique-3"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/demo-web-statique-3"
config="$config_dir/config.toml"

# Texte à placer entre apostrophes dans un script.
quote() {
    printf '%s' "$1" | sed "s/'/'\\\\''/g"
}

if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>/dev/null; then
    echo "Python 3.11 ou plus récent est nécessaire (commande python3) : rien n'est installé." >&2
    exit 1
fi

# Rien n'est écrit par-dessus ce qu'un autre programme aurait installé.
if [ -e "$launcher" ] || [ -L "$launcher" ]; then
    if ! grep -qxF "$marker" "$launcher" 2>/dev/null; then
        echo "$launcher existe déjà et ne vient pas de demo-web-statique-3 : rien n'est installé." >&2
        exit 1
    fi
fi
for file in "$completion" "$zsh_completion" "$shell_file"; do
    if [ -e "$file" ] && ! grep -qxF "$marker" "$file" 2>/dev/null; then
        echo "$file existe déjà et ne vient pas de demo-web-statique-3 : rien n'est installé." >&2
        exit 1
    fi
done
if [ ! -e "$lib_marker" ] && [ -n "$(ls -A "$lib_dir" 2>/dev/null)" ]; then
    echo "$lib_dir existe déjà et ne vient pas de demo-web-statique-3 : rien n'est installé." >&2
    exit 1
fi

# Les questions sont posées avant de rien installer. Une configuration existante est conservée.
ask() {
    printf '%s [%s] : ' "$1" "$2" >&2
    read -r reply || reply=""
    printf '%s' "${reply:-$2}"
}

new_config=""
if [ -e "$config" ]; then
    echo "Configuration conservée : $config"
else
    new_config=yes
    port=$(ask "Port de l'application" 8000)
    case "$port" in
        "" | *[!0-9]* | 0*) echo "Le port est un nombre." >&2; exit 1 ;;
    esac
fi

mkdir -p "$bin_dir" "$lib_dir"
: > "$lib_marker"
cp "$project_dir/uninstall.sh" "$lib_dir/uninstall.sh"
rm -rf "${lib_dir:?}/demo-web-statique-3"
mkdir -p "$lib_dir/demo-web-statique-3"
cp -R "$project_dir/demo-web-statique-3/site" "$lib_dir/demo-web-statique-3/"

if [ -n "$new_config" ]; then
    mkdir -p "$config_dir"
    {
        echo "# Configuration de demo-web-statique-3. Une variable d'environnement du même nom, en majuscules, l'emporte."
        printf 'port = %s\n' "$port"
    } > "$config"
    echo "Configuration écrite : $config"
fi

{
    printf '%s\n' '#!/bin/sh' "$marker"
    printf "APP_CONFIG_FILE='%s'\nexport APP_CONFIG_FILE\n" "$(quote "$config")"
    printf "config='%s'\n" "$(quote "$config")"
    printf '%s\n' 'PORT="${PORT:-$(sed -n '"'"'s/^port *= *//p'"'"' "$config")}"' 'export PORT'
    printf "exec python3 -m http.server \"\$PORT\" --bind 127.0.0.1 --directory '%s'\n" "$(quote "$lib_dir/demo-web-statique-3/site")"
} > "$launcher"
chmod +x "$launcher"
echo "Commande installée : $launcher"


address_port=$(sed -n 's/^port *= *//p' "$config")
echo "Application : http://127.0.0.1:$address_port"

case ":$PATH:" in
    *":$bin_dir:"*) ;;
    *) echo "Attention : $bin_dir n'est pas dans le PATH." ;;
esac
