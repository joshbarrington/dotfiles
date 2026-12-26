#!/bin/bash
# Hides the Noctalia owl on the login screen and the CachyOS logo on the boot
# splash. Needs root. Safe to re-run: boot images are only rebuilt on a change.
set -e

greeter=/var/lib/noctalia-greeter
themes=/usr/share/plymouth/themes
theme=cachyos-nologo

[ "$EUID" -eq 0 ] || { echo "Run with sudo" >&2; exit 1; }

# greeter.toml is ours to edit: the greeter and Noctalia Sync write sync.toml
if [ -d "$greeter" ]; then
    python3 -I - "$greeter/greeter.toml" <<'PY'
import os, re, shutil, sys, tomllib

path = sys.argv[1]
exists = os.path.exists(path)
text = open(path).read() if exists else ""
if tomllib.loads(text).get("appearance", {}).get("hide_logo") is True:
    sys.exit()

header = re.search(r"(?m)^[ \t]*\[appearance\][^\n]*(?:\n|\Z)", text)
if header:
    start = header.end()
    following = re.search(r"(?m)^[ \t]*\[", text[start:])
    end = start + following.start() if following else len(text)
    body = re.sub(r"(?m)^[ \t]*hide_logo[ \t]*=.*\n?", "", text[start:end])
    text = text[:start].rstrip("\n") + "\nhide_logo = true\n" + body + text[end:]
else:
    text = (text.rstrip("\n") + "\n\n" if text.strip() else "") + "[appearance]\nhide_logo = true\n"
assert tomllib.loads(text)["appearance"]["hide_logo"] is True

if exists:
    shutil.copy2(path, path + ".bak")
with open(path, "w") as f:
    f.write(text)
if not exists:
    owner = os.stat(os.path.dirname(path))
    os.chown(path, owner.st_uid, owner.st_gid)
    os.chmod(path, 0o644)
PY
fi

# A copy of the theme without its watermark, so package updates can't restore it
if [ -d "$themes/cachyos" ] && command -v limine-mkinitcpio >/dev/null; then
    current=$(plymouth-set-default-theme)
    if [ "$current" != "$theme" ] || [ ! -f "$themes/$theme/$theme.plymouth" ]; then
        mkdir -p "$themes/$theme"
        cp "$themes"/cachyos/*.png "$themes/$theme/"
        rm -f "$themes/$theme/watermark.png"
        sed -e 's/^Name=.*/Name=CachyOS (no logo)/' \
            -e "s#^ImageDir=.*#ImageDir=$themes/$theme#" \
            "$themes/cachyos/cachyos.plymouth" >"$themes/$theme/$theme.plymouth"
        plymouth-set-default-theme "$theme"
        # on failure put the old theme back, so the next run tries again
        limine-mkinitcpio || { plymouth-set-default-theme "$current"; exit 1; }
    fi
fi
