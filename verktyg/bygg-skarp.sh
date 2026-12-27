#!/usr/bin/env bash
# Bygger den skarpa versionen för Loopia: bygg-skarp.sh <målmapp>
# Repot och GitHub Pages behåller noindex, så att bara omtankensrum.se syns i Google.
set -euo pipefail
cd "$(dirname "$0")/.."
ut="${1:?Ange en målmapp}"
rm -rf "$ut"; mkdir -p "$ut"
cp -R bilder css typsnitt *.html skicka.php sitemap.xml favicon.ico .htaccess "$ut"/

for fil in index tjanster boka villkor; do
  sed -i '/<!-- =\{20,\} -->/d; /TA BORT DE HÄR TVÅ RADERNA/d; /De hindrar Google från att hitta testversionen/d; /<meta name="robots" content="noindex, nofollow">/d' "$ut/$fil.html"
done
# Felsidan kan visas på vilken adress som helst och behöver därför en fast utgångspunkt.
sed -i 's#<meta charset="utf-8">#&\n<base href="/">#' "$ut/404.html"
printf 'User-agent: *\nAllow: /\n\nSitemap: https://omtankensrum.se/sitemap.xml\n' > "$ut/robots.txt"

# Kontroller: avbryt hellre än att publicera något fel.
for fil in index tjanster boka villkor; do
  if grep -qi noindex "$ut/$fil.html"; then echo "noindex finns kvar i $fil.html" >&2; exit 1; fi
done
grep -qi noindex "$ut/tack.html"; grep -qi noindex "$ut/404.html"
grep -q '<base href="/">' "$ut/404.html"
echo "Klart: $(find "$ut" -type f | wc -l) filer i $ut"
