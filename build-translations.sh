#!/bin/bash
# Extract translatable strings and compile .po files into the package.
set -euo pipefail
cd "$(dirname "$0")"
DOMAIN=plasma_applet_org.rapha.trash
xgettext --from-code=UTF-8 -C --kde -ci18n \
    -ki18n:1 -ki18nc:1c,2 -ki18np:1,2 -ki18ncp:1c,2,3 \
    --package-name=org.rapha.trash -o "po/$DOMAIN.pot" \
    $(find package/contents -name "*.qml" | sort)
for po in po/*.po; do
    lang=$(basename "$po" .po)
    msgmerge -q -U --backup=none "$po" "po/$DOMAIN.pot"
    mkdir -p "package/contents/locale/$lang/LC_MESSAGES"
    msgfmt -o "package/contents/locale/$lang/LC_MESSAGES/$DOMAIN.mo" "$po"
done
