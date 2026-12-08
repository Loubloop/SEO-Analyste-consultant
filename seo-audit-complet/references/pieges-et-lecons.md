# Pièges et leçons (erreurs réelles d'un audit noté)

## Méthode
- **Synthèse ≠ détail.** Une synthèse disait « faute dans 4 titles sur 5 » alors que le tableau page par page n'en montrait que 3. Avant de rendre : relire chaque nombre de la synthèse contre son tableau.
- **Le moteur d'IA du rédacteur n'est pas Perplexity.** Une première série de tests faite avec un moteur de recherche assisté par IA concluait « le site officiel n'est jamais cité comme source » ; les vrais tests (Perplexity, Gemini, Aperçu IA de Google) l'ont contredite (site source dans 4 réponses sur 5). Toujours tester dans les vrais moteurs, par un humain, avec captures.
- **Les résultats varient** selon l'appareil et l'heure (même requête : 1re place sur tablette, 3e sur ordinateur). Faire relever par 2 personnes et signaler l'écart au lieu de choisir.
- **Ne pas écrire un rang qu'on ne voit pas.** Une capture qui ne montre que les annonces ne prouve pas le rang naturel : écrire « déclaré par… ». Le numéro de page se lit sur la pagination (rond « o » surligné de Google) ; l'URL n'est pas toujours lisible.
- **Une session connectée, localisée à l'étranger** (pied de page « Bogota ») rend un relevé `site:` inutilisable pour le devoir : toujours vérifier le pied de page de la capture.
- **Valeur de départ et objectif** : un objectif « ≥ 3 requêtes sur 8 en top 10 » était déjà atteint au jour 0 (3 requêtes de marque en n° 1). Définir le KPI sur les requêtes **hors marque** et partir des positions mesurées.
- **Un fait de tiers n'est pas un fait du site.** « Jacuzzi privatif » vu sur Booking ou l'office de tourisme ≠ écrit sur le site : ne pas le mettre dans un title proposé sans confirmation du client. Idem pour les prix et les distinctions.

## Technique
- **Canonical** : une page dont le canonical pointe vers une autre est un problème ; une **boucle** exige que l'autre pointe en retour. Vérifier les deux sens (curl des deux pages) avant d'écrire « boucle ».
- **Sitemap** : distinguer le nombre de balises `<url>` du nombre d'URL **uniques** (51 balises pour 26 URL uniques) ; repérer les URL d'une autre langue dans le sitemap d'une langue.
- **Images lourdes** : l'original est souvent derrière un `srcset` ou un lien ; chercher toutes les URL d'images, pas seulement `src`.
- **404** : on en trouve aussi via les **backlinks** (liens vers d'anciennes URL), pas seulement via le menu. Redirection 301 à recommander.
- **Mots d'une page** : choisir une méthode (page entière ou corps seul) et la garder pour toutes les pages ; l'indiquer (le script compte la page entière, menu inclus).
- **Terrain vs laboratoire** : ne pas mélanger CrUX et Lighthouse dans une même phrase.
- **Sitemap sur un autre domaine** : un robots.txt qui déclare un sitemap hébergé ailleurs (ancienne adresse de l'outil de création, par exemple `*.lovable.app`) a fait auditer les pages du mauvais domaine. Le script le signale désormais ; tester l'autre domaine à part : il héberge souvent une **ancienne copie** du site.
- **`site:` montre l'état connu de Google, pas le site actuel** : des titres affichés par Google différents des titres actuels prouvent que Google n'est pas repassé depuis une refonte. Comparer avec l'ancienne copie si elle existe.
- **Ancres avec `#`** : `glossaire#faitage` est un lien vers `glossaire`. Un premier comptage qui ignorait ces liens a donné 1 page liée au lieu de 6. Le script les compte correctement.
- **Hn « sans faute » ≠ Hn optimisés** : 1 H1 et aucun saut, mais les mêmes intertitres sur 5 pages et des H2 vagues (« Nos savoir-faire. »). Toujours lire le contenu des titres, pas seulement leur ordre.

## Popularité et local
- Ahrefs gratuit : un lien par domaine, ~20 liens visibles ; le profil d'ancres porte sur cet échantillon, pas sur tous les backlinks. Le dire à chaque fois.
- Un concurrent dont les liens visibles sont des pages « Buy backlinks » est un cas de **spam**, pas un modèle ; en faire un argument pour « ce qu'on ne recommande pas ».
- Comparer le code postal et le téléphone de la fiche Google avec le site et l'annuaire officiel : une erreur (97729 au lieu de 97229) est une preuve facile et concrète.
- Si l'énoncé parle d'un territoire (Guadeloupe) et que le client est ailleurs (Martinique), le signaler et adapter les cibles de liens.

## Livrables
- **Répartition du travail** : la couverture doit refléter la réalité ; si elle est proposée par l'IA, le dire à l'équipe et la faire valider (les notes peuvent être individualisées).
- **Nombre de pages** : respecter le plafond demandé, annexes exclues ; une page de 1 page = 1 page.
- **Captures** : recadrer la ligne utile pour les preuves de code (une capture entière illisible au format A4) ; ne pas publier d'images montrant des visages ou des données personnelles.
- **Cohérence rapport / diaporama / notes** : après chaque correction du rapport, relancer la même correction dans le diaporama et les notes d'orateur.
- **PDF** : chemins avec espaces → imprimer dans un dossier sans espace puis copier ; polices web → `--virtual-time-budget` ; vérifier le rognage avec `pdftotext -clip`.
- **Langage de l'oral** : écrit pour être dit, pas pour être lu (voir `oral-vulgarisation.md`).
