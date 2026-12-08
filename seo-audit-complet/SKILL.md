---
name: seo-audit-complet
description: Audit SEO complet d'un site web — technique (canonical, hreflang, sitemap, Core Web Vitals), on-page (title, meta, structure Hn, alt, maillage interne, cocon sémantique, champ lexical, contenu), popularité (backlinks, ancres, concurrent), SEO local (NAP, fiche Google), mesure (KPI, UTM, GA4), visibilité dans les réponses des IA, puis recommandations priorisées (impact/effort) et plan à 90 jours — avec preuves et sans chiffre inventé. À utiliser quand on demande d'auditer ou d'analyser le référencement d'un site, de préparer un rapport ou une soutenance SEO, de prioriser des actions SEO ou de vérifier la visibilité d'une entreprise sur Google et dans les IA. Full SEO audit skill (technical, on-page, backlinks, local, KPI, AI visibility, 90-day plan).
---

# Audit SEO complet

Méthode en 8 étapes, éprouvée sur un vrai audit noté (hôtel 5★ en Martinique). Elle produit un rapport et un oral où **chaque affirmation a sa preuve**.

## Règles d'or (à relire avant chaque étape)

1. **Mesurer ou se taire.** Un chiffre vient d'un outil réellement utilisé (le script `scripts/seo_audit.sh`, `curl`, PageSpeed Insights, Ahrefs, un relevé de résultats Google). Toujours noter outil + date + preuve. Un chiffre inventé ou invérifiable est pire qu'un trou.
2. **Trois statuts, jamais mélangés** : *mesuré* (visible sur une capture ou dans la sortie d'un outil), *déclaré* (dit par un membre de l'équipe, non visible), *hypothèse* (objectifs, effets attendus, causes). Les effets attendus sont **toujours** des hypothèses.
3. **Vérifier avant de généraliser.** Compter sur l'échantillon réellement audité (« 3 titles sur 5 pages auditées », pas « 4 »). Relire ses propres tableaux avant d'écrire la synthèse : la synthèse ne doit jamais contredire le détail.
4. **Pas de cause affirmée sans preuve.** « Cette page est en page 3 » est un fait ; « à cause du canonical » est une hypothèse à vérifier dans la Search Console.
5. **Ne pas inventer sur le client.** Prix, distinctions, caractéristiques (« jacuzzi privatif »…) : seulement si on les a vus sur le site du client ; sinon « à confirmer avec le client ».
6. **Budget zéro par défaut.** Actions faisables avec les outils gratuits ; coût indiqué pour chaque recommandation.
7. **Demander à l'humain ce qu'une IA ne peut pas faire** (voir tableau ci-dessous) au lieu de le simuler.

## Ce que Claude fait seul / ce qui demande un humain

| Seul (outils : bash, curl, lecture du HTML) | Humain obligatoire |
|---|---|
| Redirections HTTP/HTTPS/www, robots.txt, sitemaps, canonical, hreflang, title/meta/Hn/alt/maillage, plan Hn complet, pages orphelines, ancres, champ lexical, poids des images, 404, JSON-LD | Positions Google : navigation **privée**, depuis le **lieu cible**, sans guillemets, avec captures |
| Rédaction, tableaux, matrice impact/effort, plan, KPI | Ahrefs/Semrush (captcha anti-robot), fiche d'établissement Google, avis |
| Mise en page du rapport (PDF) et du diaporama | Tests réels dans Perplexity / ChatGPT / Gemini / Aperçu IA de Google |
| | Accès Search Console / GA4 du client (sinon objectifs en % d'évolution) |

Quand une donnée dépend de l'humain, **fournir la fiche de relevé** (`references/modeles-livrables.md`, modèle 1) plutôt que d'estimer.

## Workflow

### Étape 0 — Cadrage
- Retrouver l'URL officielle **avec Google** (pas de mémoire) et la citer.
- Résumer l'entreprise en 5 lignes : offre, cible, objectif probable du site (hypothèse si non communiqué), moteur de réservation/paiement externe ou non (compte pour la mesure).
- Choisir **8 requêtes réalistes** : 3 de marque, 3 de longue traîne (intention transactionnelle/commerciale), 2 locales. Pour chacune : intention, page cible (URL **réelle**, vérifiée), position à relever.

### Étape 1 — Relevé des positions (humain)
Donner la fiche (modèle 1). Règles : fenêtre privée, google.fr, lieu cible, pas de compte connecté, distinguer résultats naturels / annonces / bloc Maps / Aperçu IA, examiner les 20 premiers. Noter date, heure, appareil, lieu. La page de résultats (pagination : le « o » surligné de Google) prouve la page ; l'URL exacte n'est pas toujours lisible → ne pas l'inventer. Faire faire le relevé par 2 personnes/2 appareils si possible et signaler les écarts. Contrôler le pied de page de la capture (localisation affichée).
`site:domaine.com` : même conditions ; comparer au nombre de pages attendu (sitemap), ne jamais présenter le total comme exhaustif.

### Étape 2 — Technique
```
bash scripts/seo_audit.sh https://exemple.com [/page1/ /page2/] [--images] [--psi] [--hn] [--maillage]
```
Le script sort des tableaux Markdown : variantes http/www, robots.txt, sitemaps (balises vs URL uniques), et par page : code, TTFB, title/meta (longueurs), H1/H2, images sans alt, mots, liens internes, canonical (elle-même / autre), hreflang, JSON-LD. `--images` repère les images > 300 Ko (y compris l'original derrière un srcset). `--psi` interroge PageSpeed (mobile) ; si le quota partagé est dépassé : `export PSI_KEY=...` (clé gratuite) ou relever à la main sur pagespeed.web.dev. `--hn` et `--maillage` servent à l'étape 3 bis. Si le sitemap déclaré dans robots.txt est sur **un autre domaine**, le script le signale et utilise le sitemap du domaine audité : tester alors l'autre domaine à part (copie du site possible).
Puis lire `references/seuils-et-baremes.md` pour la gravité et les seuils Core Web Vitals (LCP 2,5 s · INP 200 ms · CLS 0,1). Pour chaque constat : **constat · preuve · gravité**. Vérifier à la main tout canonical « AUTRE » : une **boucle** n'existe que si les deux pages se pointent l'une l'autre.
Livrable : fiche de 1 page + 3 captures maximum.

### Étape 3 — On-page (5 pages)
Choisir 5 pages liées aux requêtes de l'étape 0 (accueil, 2 services/catégories, 2 produits/articles). Tableau **1 ligne = 1 page** (title, meta, H1, Hn, URL, alt, maillage, contenu) avec code vert/orange/rouge. Compléter : noms de fichiers et alt de 5 images ; liens internes **entrants** et sortants (crawler les pages du sitemap : entrants dans le corps vs menu) ; qualité du contenu (original, utile, à jour, adapté à l'intention). **Réécrire une page** : avant/après du title, de la meta et du H1 + plan Hn, en reprenant les mots de la requête cible ; ne reprendre que des faits vérifiés sur le site.

### Étape 3 bis — Structure Hn, maillage interne et cocon sémantique (toutes les pages)
Suivre `references/cocon-semantique.md`. En résumé :
```
bash scripts/seo_audit.sh https://exemple.com <toutes les URL du sitemap> --hn --maillage
```
- **Hn** : 1 H1, premier titre = H1, aucun saut de niveau, aucun titre vide, pas de gabarit répété sur ≥ 3 pages (le script les liste), titres qui disent le sujet de la section. Une structure sans faute n'est pas forcément optimisée : juger aussi le contenu des titres.
- **Maillage** : pages orphelines (0 lien du corps), pages les plus liées, ancres génériques (« Accueil », « En savoir plus »), liens vers des pages hors sitemap. Toujours citer le nombre de pages explorées.
- **Cocon** : dessiner l'arbre mère → filles → petites-filles, vérifier les liens attendus (vers la mère, les sœurs, les filles), une page = une intention, puis **champ lexical** de chaque page fille (10-15 mots attendus, présents/absents, ville cible vs région, prix, urgence ; statut *hypothèse*). Proposer l'arbre cible (existe / à créer), une page à la fois, jamais de pages vides ou copiées.
Livrable : tableau Hn, tableau de maillage, schéma de l'arbre, champ lexical par page.

### Étape 4 — Popularité et SEO local
- Backlinks (Ahrefs Backlink Checker gratuit : **demander les captures à l'humain**). Relever DR, backlinks, domaines référents (et % dofollow) ; classer les liens visibles par DR ; **profil d'ancres calculé** (marque / URL nue / générique / descriptive / exacte) sur les liens visibles, en précisant l'échantillon (gratuit = 1 lien par domaine, ~20 liens).
- Comparer avec **un concurrent local** (même outil) : qualité des liens, ancres naturelles ou spam.
- Plan de netlinking : 5 cibles **réalistes** avec action concrète et attribut `rel` adapté (`sponsored` si contrepartie).
- NAP : comparer nom/adresse/téléphone entre site, annuaires officiels, données structurées et **fiche Google** (code postal, catégories, avis, propriétaire). Sources de vérité : le site et l'annuaire officiel.
- Chercher les liens entrants vers des pages en 404 (redirection 301 à proposer).

### Étape 5 — Mesure
6 KPI (2 par étape : visibilité, trafic, résultat) avec outil, fréquence, valeur de départ, objectif à 90 jours **justifié et enchaîné** (impressions × CTR ≈ clics ; clics → sessions → clics « Réserver » → réservations). Sans accès aux outils du client : valeurs de départ « à relever au jour 0 », objectifs en % d'évolution. **Piège** : ne jamais fixer un objectif déjà atteint au jour 0 ; si les positions sont connues, partir d'elles. Maquette de tableau de bord (schéma, valeurs fictives clairement annoncées). Expliquer UTM (d'où vient le visiteur, liens **externes** uniquement) vs événement GA4 (ce que fait le visiteur sur le site) ; domaine de réservation externe → suivi inter-domaines ou export ; effet du modèle d'attribution (dernier clic vs basé sur les données).

### Étape 6 — Visibilité dans les réponses des IA
5 questions reprises des requêtes de l'étape 0, posées dans de **vrais** moteurs (Perplexity, Gemini/ChatGPT, Aperçu IA de Google), par un humain, avec capture (heure visible). Tableau : **question · entreprise citée ? · sources citées · qui est cité à la place**. Ne noter que les sources visibles sur la capture. Relever les **incohérences entre moteurs** (horaires, adresse, code postal). Proposer 3 actions plausibles : données structurées (`Hotel`/`Restaurant`/`LocalBusiness`, horaires), réponses claires en début de page + FAQ, mentions de confiance et avis. Une session par moteur : les résultats varient selon l'appareil et le moment.

### Étape 7 — Recommandations et plan à 90 jours
Tableau de recommandations : #, pilier (T/C/P), action précise, constat source, impact 1-3, effort 1-3, coût, KPI suivi. **Placer la matrice impact/effort d'après les notes du tableau** (relire : une action d'effort 2 n'est pas un « quick win »). Plan en 3 lots de 30 jours avec point de contrôle chacun. Section **« ce que nous ne recommandons pas »** justifiée (acheter des liens/avis, refonte totale, outil payant prématuré). Limites en fin.

### Étape 8 — Livrables
- **Rapport** : couverture (noms + répartition **réelle** du travail), **synthèse en 1 page**, parties dans l'ordre, annexes (captures + exports d'outils) avec un **code de preuve** par pièce (`P1_Q5`, `P3_preuve_2`…) cité dans le texte. Respecter le nombre de pages demandé (annexes exclues). Voir `references/modeles-livrables.md` (modèle 6) pour la production du PDF.
- **Oral** : une idée par slide, langage courant, termes techniques traduits (`references/oral-vulgarisation.md`), un orateur par bloc.
- Avant de rendre : relire `references/pieges-et-lecons.md` et vérifier que la synthèse, les tableaux et les slides disent la même chose.

## Références
- `references/seuils-et-baremes.md` — seuils (CWV, longueurs), échelles de gravité/impact/effort, codes couleur, formulations d'hypothèses.
- `references/modeles-livrables.md` — modèles : fiche de relevé Google, tableaux, KPI, tests IA, matrice, plan 90 j, génération du PDF.
- `references/oral-vulgarisation.md` — traduire le jargon pour l'oral.
- `references/pieges-et-lecons.md` — erreurs réelles à ne pas reproduire.
- `references/cocon-semantique.md` — structure Hn, maillage interne, cocon sémantique et champ lexical : contrôles, gravité, méthode, livrable.
