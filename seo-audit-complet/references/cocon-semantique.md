# Structure Hn, maillage interne et cocon sémantique

Trois contrôles liés : **le sommaire de chaque page** (Hn), **les liens entre les pages** (maillage) et **l'organisation du site en familles de sujets** (cocon). Relevés avec `scripts/seo_audit.sh … --hn --maillage`, puis analysés avec cette fiche.

## 1. Structure des titres Hn (toutes les pages du sitemap, pas seulement 5)

Commande : `bash scripts/seo_audit.sh https://exemple.com /page1 /page2 … --hn` (lister **toutes** les URL du sitemap ; le script lit le HTML reçu, c'est-à-dire ce que Google lit sans JavaScript).

| Contrôle | Règle | Gravité si non respecté |
|---|---|---|
| Un seul H1 | 1 H1 par page, qui porte l'idée de la requête cible | Important (0 H1) · Mineur (2 H1 identiques) |
| Premier titre = H1 | Aucun H2/H3 avant le H1 (souvent un H2 dans l'en-tête) | Mineur |
| Pas de saut de niveau | H1 → H2 → H3 ; jamais H2 → H4 | Mineur |
| Pas de titre vide | Un `<h2></h2>` ou un titre fait d'une icône | Mineur |
| Titres porteurs de sens | Un H2 dit de quoi parle la section, avec un mot de la requête quand c'est naturel (« Nos métiers de couvreur à Herblay » plutôt que « Nos savoir-faire ») | Mineur, mais gros levier de contenu |
| Pas de gabarit répété | Le script liste les titres identiques sur ≥ 3 pages (« Ce que comprend la prestation »…) : y ajouter le sujet de la page | Mineur |
| Hn pour la structure, pas pour le style | Un bloc de navigation (« Nos autres services ») ou un slogan n'est pas un titre de section ; un mot du glossaire peut en être un | Mineur |
| Orthographe et ponctuation | Pas de point final dans un titre ; relire les fautes (« projet de étanchéité ») | Mineur |

**Lire juste** : une structure « sans faute » (1 H1, aucun saut) n'est pas forcément optimisée. Toujours juger aussi le **contenu** des titres. Écrire au client « bien rangés, à personnaliser » plutôt que « parfait ».

## 2. Maillage interne

Commande : `bash scripts/seo_audit.sh https://exemple.com --maillage` (explore jusqu'à 60 pages du sitemap ; liens lus dans `<main>`, donc hors menu et pied de page quand le site a un `<main>`).

À relever et commenter :
- **Pages orphelines** : 0 lien entrant depuis le corps (le menu ne compte pas). Gravité : Important si c'est une page qui doit se positionner, Mineur sinon (mentions légales).
- **Pages les plus liées** : elles devraient être les pages qui comptent commercialement. Si la page la plus liée est le glossaire ou le contact, le dire.
- **Ancres** : descriptives (« réparation de fuite de toiture ») plutôt que génériques (« Accueil », « En savoir plus », « ici »). Le script signale les génériques. Une carte entière cliquable donne une ancre très longue : acceptable, mais un lien texte précis en plus aide.
- **Liens du corps vers des pages hors sitemap** : page oubliée du sitemap ou 404.
- Échantillon : toujours écrire « N pages explorées » (le script le donne). Une ancre `page#section` compte comme un lien vers `page`.

## 3. Cocon sémantique

**Définition simple** (pour le client) : organiser le site comme un arbre généalogique. Une page « mère » générale, des pages « filles » par grand sujet, des pages « petites-filles » sur des questions précises. Chaque page renvoie vers sa mère, ses sœurs proches et ses filles, avec des ancres parlantes. Google comprend que le site couvre tout le sujet en profondeur.

### Méthode
1. **Dessiner l'arbre actuel** à partir du sitemap et du tableau de maillage : quelle page est la mère (souvent l'accueil), quelles sont les filles (pages services, catégories), y a-t-il des petites-filles ?
2. **Vérifier les liens attendus** pour chaque page fille :
   - vers sa mère (ancre parlante, pas seulement « Accueil » dans le fil d'Ariane) ;
   - vers ses sœurs **du même thème** (sur un petit site de 5 à 10 pages, relier toutes les sœurs est acceptable) ;
   - vers ses filles, si elles existent ;
   - les pages d'appui (glossaire, FAQ, guide) renvoient vers les pages qui vendent.
3. **Une page = une intention** : deux pages qui visent la même requête se concurrencent (cannibalisation). Le signaler.
4. **Champ lexical** de chaque page fille : choisir 10 à 15 mots qu'un client utilise pour ce sujet (requête cible, suggestions de Google, « Autres questions posées », titres des 3 premiers concurrents relevés par l'humain), puis compter leur présence :
   ```
   curl -sL URL | tr -s '\r\n\t' ' ' | sed 's/<[^>]*>/ /g' | grep -o -i -E 'mot1|mot2|mot3' | tr '[:upper:]' '[:lower:]' | sort | uniq -c
   ```
   Ce comptage porte sur la **page entière** (menu, pied de page et données structurées compris) : un mot présent seulement dans le menu peut y apparaître. Garder la même méthode pour toutes les pages et l'indiquer ; pour le corps seul, ne garder que la partie `<main>`.
   Présenter « présents / absents ». **Statut : hypothèse** (la liste vient de notre connaissance du métier ou de relevés, pas d'un outil de volume) : l'écrire.
   Toujours compter aussi : la **ville cible** (vs la région), les mots **prix / tarif / coût** (recherches très fréquentes), et les mots d'**urgence** pour les métiers de dépannage.
5. **Proposer l'arbre cible** : mère → filles → 2 à 3 petites-filles par fille (reprendre les H3 existants qui méritent une page : « Recherche de fuite », « Retrait de plaques fibrociment »…) + pages villes reliées à chaque fille. Distinguer **existe** / **à créer** (bordure pointillée dans le livrable).

### Ce qu'on ne recommande pas
- Créer d'un coup des dizaines de pages vides ou copiées (pages satellites, pénalisées). **Une page à la fois, avec du vrai contenu** (photos, chantiers, conseils).
- Un cocon « strict » qui interdit tout lien entre sœurs sur un petit site : inutile en dessous de ~20 pages.
- Inventer des services : une petite-fille ne reprend qu'un service **vu sur le site** ou confirmé par le client.

## 4. Livrable (dans le rapport)
- Tableau Hn par page (titres, H1, sauts, vides) + 3 à 5 corrections concrètes avec avant/après.
- Tableau de maillage (page cible · pages qui y renvoient · ancres) + orphelines en rouge.
- **Schéma de l'arbre** (actuel + proposé), lisible par un client : boîtes pleines = existe, pointillées = à créer.
- Champ lexical : mots présents / absents par page, avec la mention « hypothèse ».
