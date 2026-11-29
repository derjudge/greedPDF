#!/bin/sh
# Intègre greedPDF au bureau de l'utilisateur (lanceur, icône système, icône des PDF).
# Usage : assets/install-desktop.sh   (après `cargo install --path crates/greedpdf`)
set -eu

here=$(cd "$(dirname "$0")" && pwd)
data=${XDG_DATA_HOME:-$HOME/.local/share}
bin=$(command -v greedpdf || echo "$HOME/.cargo/bin/greedpdf")

# Icône : le logo 512 px décliné aux tailles standard du thème hicolor.
for s in 16 24 32 48 64 128 256 512; do
    d="$data/icons/hicolor/${s}x${s}/apps"
    mkdir -p "$d"
    convert "$here/greedpdf.png" -resize "${s}x${s}" "$d/greedpdf.png"
done

# Lanceur (.desktop) avec le chemin absolu du binaire.
mkdir -p "$data/applications"
sed "s|^Exec=greedpdf|Exec=$bin|" "$here/greedpdf.desktop" > "$data/applications/greedpdf.desktop"

# Icône des fichiers PDF dans le gestionnaire de fichiers.
mkdir -p "$data/mime/packages"
cp "$here/greedpdf-mime.xml" "$data/mime/packages/greedpdf.xml"

# Rafraîchissement des caches (facultatifs selon le bureau).
touch "$data/icons/hicolor"
gtk-update-icon-cache -f -t "$data/icons/hicolor" 2>/dev/null || true
update-desktop-database "$data/applications" 2>/dev/null || true
update-mime-database "$data/mime" 2>/dev/null || true

echo "greedPDF intégré au bureau ($data)."
