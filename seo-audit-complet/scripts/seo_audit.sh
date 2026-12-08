#!/usr/bin/env bash
# seo_audit.sh — relevé technique + on-page rapide d'un site, en LECTURE SEULE (curl uniquement).
#
# Usage : bash seo_audit.sh https://exemple.com [page1 page2 ...] [--images] [--psi] [--hn] [--maillage]
#   pages : chemins (/suite/) ou URL complètes ; sinon accueil + 4 pages tirées du sitemap
#   --images   : mesure le poids (Content-Length) des images des pages auditées
#   --psi      : interroge l'API PageSpeed Insights (mobile) — données terrain CrUX + Lighthouse
#   --hn       : plan complet des titres H1-H6 de chaque page auditée (sauts de niveau, titres vides, gabarits répétés)
#   --maillage : explore les pages du sitemap (60 max) : liens entrants dans le CORPS (<main>), ancres, pages orphelines
#
# Sortie : tableaux Markdown prêts à coller dans le rapport. Tout est MESURÉ : rien n'est estimé.
# Dépendances : bash, curl, sed, awk, grep (Git Bash sous Windows, natif sous macOS/Linux).

set -u
export LC_ALL=C.UTF-8 2>/dev/null || true
UA="Mozilla/5.0 (compatible; seo-audit-skill/1.0)"
TMP="$(mktemp -d 2>/dev/null || echo /tmp/seo_audit_$$)"; mkdir -p "$TMP"
trap 'rm -rf "$TMP"' EXIT

BASE=""; PAGES=(); IMAGES=0; PSI=0; HN=0; MAILLAGE=0
for a in "$@"; do
  case "$a" in
    --images) IMAGES=1 ;;
    --psi) PSI=1 ;;
    --hn) HN=1 ;;
    --maillage) MAILLAGE=1 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) if [ -z "$BASE" ]; then BASE="${a%/}"; else PAGES+=("$a"); fi ;;
  esac
done
[ -z "$BASE" ] && { echo "Usage : bash seo_audit.sh https://exemple.com [pages] [--images] [--psi] [--hn] [--maillage]"; exit 1; }
case "$BASE" in http*) ;; *) BASE="https://$BASE" ;; esac
HOST="$(echo "$BASE" | sed -E 's#^https?://##; s#/.*##; s#^www\.##')"
NOW="$(date '+%d/%m/%Y %H:%M')"

# ---------- utilitaires ----------
decode() { sed -e 's/&#0*39;/'"'"'/g; s/&#[xX]27;/'"'"'/g; s/&#8217;/'"'"'/g; s/&amp;/\&/g; s/&quot;/"/g; s/&nbsp;/ /g; s/&#038;/\&/g; s/&lt;/</g; s/&gt;/>/g'; }
len() { printf '%s' "$1" | wc -m | tr -d ' '; }
tags() { tr -s '\r\n\t' ' ' < "$1" | sed 's/</\n</g'; }                 # une balise par ligne
attr() { sed -nE "s/.*[ ]$2=[\"']([^\"']*)[\"'].*/\1/p" | head -1; }     # attr <ligne> <nom>
fetch() { curl -sL -A "$UA" --max-time 30 -o "$2" -w '%{http_code}|%{time_starttransfer}|%{size_download}|%{url_effective}|%{num_redirects}' "$1" 2>/dev/null || echo "000|0|0|$1|0"; }
hostof() { echo "$1" | sed -E 's#^https?://##; s#/.*##; s#^www\.##'; }
# Titres Hn d'un fichier HTML, un par ligne : "niveau|texte" (awk portable : GNU, BSD/macOS, Git Bash)
hn_list() {
  tr -s '\r\n\t' ' ' < "$1" | awk '{gsub(/<[Hh][1-6][ >]/,"\n&"); gsub(/<\/[Hh][1-6]>/,"&\n"); print}' \
  | grep -E '^<[Hh][1-6][ >]' | awk '{l=substr($0,3,1); t=$0; gsub(/<[^>]*>/," ",t); gsub(/  +/," ",t); gsub(/ \./,".",t); gsub(/ ,/,",",t); gsub(/ \)/,")",t); sub(/^ /,"",t); sub(/ $/,"",t); print l "|" t}' | decode
}
# Partie <main> d'une page aplatie (page entière si pas de <main>), puis liens : "href<TAB>ancre"
body_links() {
  tr -s '\r\n\t' ' ' < "$1" | awk '{s=$0; i=index(tolower(s),"<main"); if(i>0){s=substr(s,i); e=index(tolower(s),"</main>"); if(e>0) s=substr(s,1,e)}
    n=split(s,p,/<[aA][ ]/); for(k=2;k<=n;k++){q=p[k]; if(!match(q,/href=["'"'"'][^"'"'"']*["'"'"']/)) continue; h=substr(q,RSTART+6,RLENGTH-7);
    g=index(q,">"); e=index(q,"</a>"); if(e==0) e=index(q,"</A>"); t=(e>g)?substr(q,g+1,e-g-1):""; gsub(/<[^>]*>/," ",t); gsub(/  +/," ",t); gsub(/ \./,".",t); gsub(/ ,/,",",t); sub(/^ /,"",t); sub(/ $/,"",t); if(length(t)>60){u=substr(t,1,57); if(u ~ / /){sub(/ [^ ]*$/,"",u); t=u "..."}}; print h "\t" t}}' | decode
}

echo "# Audit SEO automatisé — $BASE"
echo "_Relevé du $NOW · curl uniquement · lecture seule_"
echo

# ---------- 1. Protocole et redirections ----------
echo "## 1. HTTPS et redirections (variantes de l'adresse)"
echo "| Variante testée | Code final | Redirections | URL finale |"
echo "|---|---|---|---|"
for v in "http://$HOST/" "http://www.$HOST/" "https://www.$HOST/" "https://$HOST/"; do
  r="$(fetch "$v" "$TMP/v.html")"; IFS='|' read -r code t sz fin nr <<<"$r"
  echo "| $v | $code | $nr | $fin |"
done
echo

# ---------- 2. robots.txt ----------
echo "## 2. robots.txt"
rc="$(curl -s -A "$UA" --max-time 20 -o "$TMP/robots.txt" -w '%{http_code}' "$BASE/robots.txt")"
echo "Code HTTP : **$rc**"
if [ "$rc" = "200" ]; then
  echo '```'; head -25 "$TMP/robots.txt"; echo '```'
  if grep -Eiq '^[[:space:]]*Disallow:[[:space:]]*/[[:space:]]*$' "$TMP/robots.txt"; then echo "⚠️ **Disallow: / détecté : tout le site est bloqué pour au moins un robot.**"; fi
  grep -Ei '^[[:space:]]*Disallow:[[:space:]]*/' "$TMP/robots.txt" | grep -Eiv 'Disallow:[[:space:]]*/[[:space:]]*$' | sed 's/^/Blocage partiel : /' | head -10
fi
echo

# ---------- 3. Sitemaps ----------
echo "## 3. Sitemaps"
SM="$(grep -i '^sitemap:' "$TMP/robots.txt" 2>/dev/null | head -1 | sed -E 's/^[Ss]itemap:[[:space:]]*//; s/[[:space:]\r]+$//')"
[ -z "$SM" ] && SM="$BASE/sitemap.xml"
if [ "$(hostof "$SM")" != "$HOST" ]; then
  echo "⚠️ **Le sitemap déclaré dans robots.txt est sur un autre domaine** ($SM) : à corriger, et risque de copie du site sur ce domaine (le tester à part)."
  if [ "$(curl -sL -A "$UA" --max-time 20 -o /dev/null -w '%{http_code}' "$BASE/sitemap.xml")" = "200" ]; then SM="$BASE/sitemap.xml"; echo "Le relevé utilise à la place : $SM"; fi
fi
echo "Sitemap de départ : $SM"
sc="$(curl -sL -A "$UA" --max-time 30 -o "$TMP/sm.xml" -w '%{http_code}' "$SM")"
ALLURLS="$TMP/allurls.txt"; : > "$ALLURLS"
if [ "$sc" = "200" ]; then
  if grep -q '<sitemapindex' "$TMP/sm.xml"; then
    grep -o '<loc>[^<]*</loc>' "$TMP/sm.xml" | sed 's/<[^>]*>//g' > "$TMP/subs.txt"
  else
    echo "$SM" > "$TMP/subs.txt"
  fi
  echo "| Sitemap | Balises url | URL uniques | Doublons |"; echo "|---|---|---|---|"
  while read -r s; do
    [ -z "$s" ] && continue
    curl -sL -A "$UA" --max-time 30 "$s" -o "$TMP/one.xml" 2>/dev/null
    grep -o '<loc>[^<]*</loc>' "$TMP/one.xml" | sed 's/<[^>]*>//g' > "$TMP/one.txt"
    n=$(wc -l < "$TMP/one.txt" | tr -d ' '); u=$(sort -u "$TMP/one.txt" | wc -l | tr -d ' ')
    echo "| $s | $n | $u | $((n-u)) |"
    cat "$TMP/one.txt" >> "$ALLURLS"
  done < "$TMP/subs.txt"
  echo
  dup=$(sort "$ALLURLS" | uniq -d | head -5)
  [ -n "$dup" ] && { echo "Exemples d'URL listées plusieurs fois :"; echo "$dup" | sed 's/^/- /'; }
  lang=$(grep -E "^$BASE/(en|es|de|it|nl)/" "$ALLURLS" | head -3)
  [ -n "$lang" ] && { echo "URL d'une autre langue dans un sitemap (à vérifier avec hreflang) :"; echo "$lang" | sed 's/^/- /'; }
else
  echo "⚠️ Sitemap introuvable (code $sc)."
fi
echo

# ---------- 4. Pages ----------
if [ ${#PAGES[@]} -eq 0 ]; then
  PAGES=("$BASE/")
  while read -r u; do
    case "$u" in */feed*|*.jpg|*.png|*.pdf|*.webp|*/category/*|*/author/*|*/tag/*|*/wp-content/*) continue ;; esac
    [ "$u" = "$BASE/" ] && continue
    [ "$(hostof "$u")" != "$HOST" ] && continue          # n'auditer que le domaine demandé
    PAGES+=("$u")
    [ ${#PAGES[@]} -ge 5 ] && break
  done < <(sort -u "$ALLURLS" 2>/dev/null)
fi

echo "## 4. Pages auditées"
echo "| Page | HTTP | TTFB (s) | Title (car.) | Meta (car.) | H1 | H2 | Images sans alt | Mots (page entière) | Liens int. | Canonical |"
echo "|---|---|---|---|---|---|---|---|---|---|---|"
DETAILS="$TMP/details.md"; : > "$DETAILS"; IMGLIST="$TMP/imgs.txt"; : > "$IMGLIST"
HNOUT="$TMP/hn.md"; : > "$HNOUT"; HNALL="$TMP/hn_all.txt"; : > "$HNALL"; HNSUM="$TMP/hn_sum.md"; : > "$HNSUM"
for p in "${PAGES[@]}"; do
  case "$p" in http*) url="$p" ;; *) url="$BASE/${p#/}" ;; esac
  f="$TMP/page.html"; r="$(fetch "$url" "$f")"; IFS='|' read -r code ttfb size fin nr <<<"$r"
  tags "$f" > "$TMP/tags.txt"
  title="$(tr -s '\r\n\t' ' ' < "$f" | sed -nE 's#.*<title[^>]*>([^<]*)</title>.*#\1#p' | head -1 | decode | sed -E 's/^ +| +$//g')"
  meta="$(grep -iE '^<meta[^>]*name=["'"'"']description' "$TMP/tags.txt" | head -1 | attr x content | decode)"
  canon="$(grep -iE '^<link[^>]*rel=["'"'"']canonical' "$TMP/tags.txt" | head -1 | attr x href)"
  h1n=$(grep -ciE '^<h1[ >]' "$TMP/tags.txt"); h2n=$(grep -ciE '^<h2[ >]' "$TMP/tags.txt")
  h1t="$(awk 'tolower($0) ~ /^<h1[ >]/{f=1} f{print} f&&/<\/h1/{exit}' "$TMP/tags.txt" | sed 's/<[^>]*>//g' | tr -s ' \n' ' ' | decode | head -c 120)"
  imgs=$(grep -ciE '^<img[ ]' "$TMP/tags.txt")
  noalt=$(grep -iE '^<img[ ]' "$TMP/tags.txt" | grep -ivE 'alt=["'"'"'][^"'"'"']+["'"'"']' | wc -l | tr -d ' ')
  words=$(awk 'BEGIN{IGNORECASE=1} /^<(script|style|noscript)/{skip=1} skip&&/^<\/(script|style|noscript)/{skip=0;next} !skip{gsub(/<[^>]*>/,""); print}' "$TMP/tags.txt" | decode | wc -w | tr -d ' ')
  links=$(grep -iE '^<a[ ]' "$TMP/tags.txt" | attr x href 2>/dev/null | wc -l | tr -d ' ')
  ilinks=$(grep -iE '^<a[ ]' "$TMP/tags.txt" | sed -nE "s/.*href=[\"']([^\"'#]*)[\"'].*/\1/p" | grep -E "^/|^https?://(www\.)?$HOST" | sort -u | wc -l | tr -d ' ')
  cstat="—"; if [ -n "$canon" ]; then if [ "${canon%/}" = "${fin%/}" ]; then cstat="elle-même"; else cstat="**AUTRE : $canon**"; fi; else cstat="absente"; fi
  mcell="$(len "$meta")"; [ -z "$meta" ] && mcell="**absente**"
  echo "| $url | $code | ${ttfb} | $(len "$title") | $mcell | $h1n | $h2n | $noalt/$imgs | $words | $ilinks | $cstat |"
  {
    echo "### $url"
    echo "- Title : « $title »"
    [ -n "$meta" ] && echo "- Meta : « $meta »" || echo "- Meta : (absente)"
    echo "- H1 : « ${h1t:-—} »"
    hl="$(grep -iE '^<link[^>]*rel=["'"'"']alternate["'"'"'][^>]*hreflang' "$TMP/tags.txt" | sed -nE "s/.*hreflang=[\"']([^\"']*)[\"'].*href=[\"']([^\"']*)[\"'].*/\1 → \2/p")"
    [ -n "$hl" ] && { echo "- Hreflang :"; echo "$hl" | sed 's/^/  - /'; } || echo "- Hreflang : aucun"
    [ -n "$canon" ] && echo "- Canonical : $canon"
    jl=$(grep -ciE 'application/ld\+json' "$TMP/tags.txt"); echo "- Blocs JSON-LD : $jl"
    echo
  } >> "$DETAILS"
  if [ $HN -eq 1 ]; then
    hn_list "$f" > "$TMP/hn_page.txt"
    { echo "### $url"; awk -F'|' -v ALL="$HNALL" -v U="$url" -v SUM="$HNSUM" '
      {l=$1+0; t=$2; ind=""; for(i=1;i<l;i++) ind=ind "  "; fl="";
       if(l==1) h1++;
       if(NR==1 && l!=1) {fl=fl " ⚠️ premier titre ≠ H1"; pb++}
       if(prev>0 && l>prev+1) {fl=fl " ⚠️ saut H" prev "→H" l; sk++}
       if(t=="") {fl=fl " ⚠️ titre vide"; vide++}
       if(t ~ /[.]$/) {fl=fl " (point final)"; pt++}
       print ind "- H" l " " t fl; if(!(t in seen) && t!="") {seen[t]=1; print t >> ALL}; prev=l}
      END{ if(NR==0) print "- aucun titre Hn";
           printf "\n_%d titres · %d H1 · %d saut(s) de niveau · %d vide(s) · %d avec point final_\n", NR, h1, sk, vide, pt;
           printf "| %s | %d | %d | %d | %d | %d |\n", U, NR, h1, sk, vide, pt >> SUM }' "$TMP/hn_page.txt"; echo; } >> "$HNOUT"
  fi
  # toutes les URL d'images de la page (src, srcset, data-src, liens vers l'original)
  grep -oE "(https?:)?//[^\"' ,()]+\.(jpg|jpeg|png|webp|gif|avif)|[\"' (]/[^\"' ,()/][^\"' ,()]*\.(jpg|jpeg|png|webp|gif|avif)" "$f" | sed -E "s/^[\"' (]//" >> "$IMGLIST"
done
echo
echo "### Détails par page"
cat "$DETAILS"
echo "_Titre ≈ 50-60 caractères, meta ≈ 120-160 : repères usuels, pas des règles de Google. « Mots » = texte visible hors scripts (ordre de grandeur)._"
echo

# ---------- 4 bis. Structure des titres Hn (option) ----------
if [ $HN -eq 1 ]; then
  echo "## 4 bis. Structure des titres (H1 → H6)"
  echo "_Titres présents dans le HTML reçu (ce que Google lit sans exécuter le JavaScript), menu et pied de page compris._"
  echo
  echo "| Page | Titres | H1 | Sauts de niveau | Vides | Point final |"; echo "|---|---|---|---|---|---|"
  cat "$HNSUM"; echo
  cat "$HNOUT"
  rep="$(sort "$HNALL" | uniq -c | awk '$1>=3' | sort -rn)"
  if [ -n "$rep" ]; then
    echo "**Titres identiques sur au moins 3 pages** (gabarit à personnaliser avec le sujet de chaque page) :"
    echo "$rep" | sed -E 's/^ *([0-9]+) (.*)$/- « \2 » : \1 pages/'
    echo
  fi
fi

# ---------- 4 ter. Maillage interne (option) ----------
if [ $MAILLAGE -eq 1 ]; then
  echo "## 4 ter. Maillage interne : liens dans le corps des pages"
  echo "_Liens lus dans <main> (page entière si le site n'a pas de <main>) : menu et pied de page exclus quand <main> existe._"
  echo
  grep -E "^https?://" "$ALLURLS" 2>/dev/null | sort -u | while read -r u; do [ "$(hostof "$u")" = "$HOST" ] && echo "$u"; done | head -60 > "$TMP/crawl.txt"
  [ -s "$TMP/crawl.txt" ] || printf '%s\n' "${PAGES[@]}" | sed "s#^/#$BASE/#" > "$TMP/crawl.txt"
  NORM='function norm(u,  h){ sub(/#.*/,"",u); sub(/\?.*/,"",u);
    if(u ~ /^https?:\/\//){h=u; sub(/^https?:\/\//,"",h); sub(/\/.*/,"",h); sub(/^www\./,"",h); if(h!=HOST) return ""; sub(/^https?:\/\/[^\/]*/,"",u)}
    if(u=="") u="/"; if(u !~ /^\//) return ""; if(length(u)>1) sub(/\/$/,"",u); return u }'
  : > "$TMP/edges.tsv"; : > "$TMP/known.txt"
  while read -r u; do
    fetch "$u" "$TMP/c.html" >/dev/null
    echo "$u" | awk -v HOST="$HOST" "$NORM"'{print norm($0)}' >> "$TMP/known.txt"
    body_links "$TMP/c.html" | awk -F'\t' -v HOST="$HOST" -v SRC="$u" "$NORM"'
      $1 ~ /^(mailto:|tel:|javascript:|#)/ {next}
      {t=norm($1); s=norm(SRC); if(t!="" && t!=s) print s "\t" t "\t" $2}' >> "$TMP/edges.tsv"
  done < "$TMP/crawl.txt"
  n=$(wc -l < "$TMP/crawl.txt" | tr -d ' ')
  echo "Pages explorées : **$n** · liens internes trouvés dans le corps : **$(wc -l < "$TMP/edges.tsv" | tr -d ' ')**"
  echo
  echo "| Page (cible) | Pages qui y renvoient (corps) | Ancres utilisées |"; echo "|---|---|---|"
  awk -F'\t' 'NR==FNR{k[$0]=1; next} {key=$1 SUBSEP $2; if(!(key in d)){d[key]=1; c[$2]++} a=$3; if(a!="" && !((($2) SUBSEP a) in sa)){sa[$2 SUBSEP a]=1; if(na[$2]<5){an[$2]=an[$2] (na[$2]?" · ":"") "« " a " »"; na[$2]++}}}
    END{for(p in k){printf "%d\t| %s | %d%s | %s |\n", c[p]+0, p, c[p]+0, (c[p]+0==0?" ⚠️ orpheline":""), (an[p]?an[p]:"—")}}' "$TMP/known.txt" "$TMP/edges.tsv" | sort -t"$(printf '\t')" -k1,1nr | cut -f2-
  echo
  gen="$(awk -F'\t' '{a=tolower($3)} a ~ /^(accueil|ici|cliquez ici|en savoir plus|lire la suite|voir plus|découvrir|plus d.infos|home)$/ {c[a]++} END{for(x in c) printf "« %s » ×%d  ", x, c[x]}' "$TMP/edges.tsv")"
  [ -n "$gen" ] && { echo "Ancres génériques (peu parlantes pour Google) : $gen"; echo; }
  out="$(awk -F'\t' 'NR==FNR{k[$0]=1; next} !($2 in k){print $2}' "$TMP/known.txt" "$TMP/edges.tsv" | sort -u | head -20)"
  if [ -n "$out" ]; then
    echo "Liens du corps vers des pages **absentes du sitemap** (à vérifier : page oubliée du sitemap, ou 404) :"
    echo "$out" | while read -r p; do echo "- $p (HTTP $(curl -sL -A "$UA" --max-time 15 -o /dev/null -w '%{http_code}' "$BASE$p"))"; done
    echo
  fi
  echo "_Lecture : une page qui ne reçoit aucun lien du corps (orpheline) est jugée peu importante par Google. Pour le cocon sémantique, voir references/cocon-semantique.md._"
  echo
fi

# ---------- 5. Images lourdes (option) ----------
if [ $IMAGES -eq 1 ]; then
  echo "## 5. Poids des images (Content-Length) — au-delà de 300 Ko"
  echo "| Image | Poids (Ko) |"; echo "|---|---|"
  sort -u "$IMGLIST" | head -60 | while read -r im; do
    case "$im" in //*) im="https:$im" ;; /*) im="$BASE$im" ;; http*) ;; *) im="$BASE/$im" ;; esac
    cl="$(curl -sIL -A "$UA" --max-time 15 "$im" | tr -d '\r' | grep -i '^content-length:' | tail -1 | awk '{print $2}')"
    [ -n "$cl" ] && [ "$cl" -gt 307200 ] && echo "| $im | $((cl/1024)) |"
  done
  echo
fi

# ---------- 6. PageSpeed Insights (option) ----------
if [ $PSI -eq 1 ]; then
  echo "## 6. PageSpeed Insights — mobile"
  echo "_API publique (quota limité sans clé). Données terrain = Chrome UX Report sur 28 jours._"
  echo "| Page | LCP terrain (ms) | INP terrain (ms) | CLS terrain (×100) | Score perf. Lighthouse |"; echo "|---|---|---|---|---|"
  for p in "${PAGES[@]:0:2}"; do
    case "$p" in http*) url="$p" ;; *) url="$BASE/${p#/}" ;; esac
    api="https://www.googleapis.com/pagespeedonline/v5/runPagespeed?strategy=mobile&category=performance&url=$url"
    [ -n "${PSI_KEY:-}" ] && api="$api&key=$PSI_KEY"     # clé gratuite : export PSI_KEY=... (Google Cloud, API PageSpeed Insights)
    curl -s -A "$UA" --max-time 90 "$api" -o "$TMP/psi.json"
    if grep -q '"error"' "$TMP/psi.json" 2>/dev/null; then echo "| $url | API refusée (quota partagé dépassé : définir PSI_KEY) — relever à la main sur pagespeed.web.dev | | | |"; continue; fi
    g() { grep -A3 "\"$1\"" "$TMP/psi.json" | grep -m1 percentile | tr -dc '0-9'; }
    sc2=$(grep -m1 '"performance": {' -A4 "$TMP/psi.json" | grep -m1 '"score"' | tr -dc '0-9.' )
    echo "| $url | $(g LARGEST_CONTENTFUL_PAINT_MS) | $(g INTERACTION_TO_NEXT_PAINT) | $(g CUMULATIVE_LAYOUT_SHIFT_SCORE) | ${sc2:-?} |"
  done
  echo "Seuils : LCP < 2500 ms · INP < 200 ms · CLS < 0,1 (affiché ×100 : < 10)."
  echo
fi
echo "---"
echo "Ce relevé ne couvre ni les positions Google, ni les backlinks, ni la fiche d'établissement : voir les étapes manuelles du skill."
