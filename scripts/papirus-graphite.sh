#!/bin/bash
# Builds Papirus-Graphite: Papirus-Dark with grey folders instead of blue.
# It only holds links, so it survives papirus-icon-theme updates. Safe to re-run.
set -e

src=/usr/share/icons/Papirus
dest="${XDG_DATA_HOME:-$HOME/.local/share}/icons/Papirus-Graphite"
sizes=(22x22 24x24 32x32 48x48 64x64)

[ -d "$src" ] || { echo "papirus-icon-theme is not installed" >&2; exit 1; }

dirs=$(printf '%s/places,' "${sizes[@]}")
mkdir -p "$dest"
{
    printf '[Icon Theme]\nName=Papirus-Graphite\nComment=Papirus Dark with grey folders\n'
    printf 'Inherits=Papirus-Dark,breeze-dark,Adwaita,hicolor\nDirectories=%s\n' "${dirs%,}"
    for size in "${sizes[@]}"; do
        printf '\n[%s/places]\nContext=Places\nSize=%s\n' "$size" "${size%x*}"
        if [ "$size" = 64x64 ]; then
            printf 'Type=Scalable\nMinSize=64\nMaxSize=256\n'
        else
            printf 'Type=Fixed\n'
        fi
    done
} >"$dest/index.theme"

for size in "${sizes[@]}"; do
    places="$src/$size/places"
    mkdir -p "$dest/$size/places"
    # generic names (folder.svg) link to the blue icons; point them at the grey ones
    find "$places" -type l -lname '*-blue*' ! -name '*-blue*' | while IFS= read -r link; do
        grey=$(readlink "$link")
        grey="$places/${grey/-blue/-grey}"
        [ ! -e "$grey" ] || ln -sf "$grey" "$dest/$size/places/${link##*/}"
    done
done
