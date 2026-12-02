# Modèles de livrables

## Modèle 1 — Fiche de relevé Google (à donner à l'humain)
Règles : fenêtre **privée**, google.fr, sans guillemets, pas connecté, lieu cible. Compter les 20 premiers résultats **naturels** (ignorer annonces « Sponsorisé » et bloc Maps ; les noter à part). Une capture par requête, nommée `P1_Q<n>_<requete>_<date>.jpg` ; pour la page entière, capturer la pagination.

Date : __/__/____ · Heure : __ h __ · Lieu (commune) : ______ · Appareil/navigateur : ______ · Nom : ______

| # | Requête | Rang du 1er résultat naturel du site (ou « non trouvé dans les 20 premiers ») | Page de résultats | URL du résultat | Annonces ? | Bloc Maps ? | Aperçu IA cite le site ? | 3 premiers résultats | Capture |
|---|---|---|---|---|---|---|---|---|---|

`site:domaine.com` : total estimé affiché par Google (tel quel) : ____ · attendu avant de regarder : ____ · pages importantes présentes/absentes : ____ · capture `Q0_site.png`.

Si deux personnes relèvent : comparer, noter les écarts, ne jamais « moyenner ».

## Modèle 2 — Tableau des 8 requêtes (partie 1)
| # | Type (marque / longue traîne / locale) | Requête | Intention (navigationnelle, informationnelle, commerciale, transactionnelle) | Page cible (URL réelle) | Position observée (mesurée / déclarée) | Preuve |
Code couleur : vert = n° 1 ou 1re proposition ; orange = visible pas en tête ; rouge = hors page 1.

## Modèle 3 — Fiche d'audit technique (1 page)
| # | Constat | Preuve | Gravité |
Trier par gravité ; une ligne « points conformes » ; 3 captures maximum (PageSpeed ×2 + preuve du constat le plus grave, recadrée sur la ligne utile) ; encadré Core Web Vitals (URL · LCP · INP · CLS · TTFB · verdict).

## Modèle 4 — Tableau on-page « 1 ligne = 1 page »
| Page | Requête | Title | Meta | H1 | Hn | URL | Alt images | Maillage (entrants / sortants éditoriaux) | Contenu | Action prioritaire |
Chaque cellule colorée **et** commentée (la couleur seule n'est pas accessible). Avant/après : tableau Title / Meta / H1 avec nombre de caractères.

## Modèle 5 — Tests IA
| Question posée (requête n° …) | Entreprise citée ? (par moteur) | Sources citées (visibles) | Cités à sa place ou avec elle |
Indiquer le moteur, l'heure (visible sur la capture) et la variante de la question si elle diffère de la requête de l'étape 0. Section « Lecture » : citée partout ? par son propre site ? incohérences entre moteurs ?

## Modèle 6 — Produire le rapport en PDF (HTML → PDF avec Edge ou Chrome sans interface)
1. Écrire une page HTML dont chaque page est un bloc fixe `210mm × 297mm` (`@page { size: A4; margin: 0 }`, `page-break-after: always`, `overflow: hidden`). Une page par bloc : on contrôle le nombre de pages.
2. Un petit script ajuste le corps de texte pour remplir la page sans déborder, et un mode `?check` mesure le bas du contenu de chaque page (échec si > ~282 mm).
3. Imprimer : `msedge --headless=new --disable-gpu --allow-file-access-from-files --virtual-time-budget=25000 --no-pdf-header-footer --print-to-pdf=<sortie> <fichier.html>`. `--virtual-time-budget` est indispensable pour que les polices web se chargent. **Mettre le chemin de sortie dans un dossier sans espace** puis copier (les espaces cassent le passage d'arguments sous PowerShell).
4. Vérifier : nombre de pages (compter `/Type /Page`), `pdftotext` avec et sans `-clip` (identique = aucun texte rogné), taille du fichier (images compressées en JPEG ≤ 1300 px si besoin).
5. Nom du fichier selon la consigne (ex. `Devoir1_Groupe_NomEntreprise.pdf`).

## Modèle 7 — Matrice impact / effort
Grille 3×3 (effort 1-3 en colonnes, impact 3→1 en lignes), pastilles `R<n>` placées d'après le tableau. Légende : « on commence en haut à gauche ». Préciser qu'elle est dessinée par l'équipe.

## Modèle 8 — Plan à 90 jours
Trois colonnes « Jours 1-30 corriger et mesurer · 31-60 optimiser et étoffer · 61-90 contenu de fond ». Par lot : semaines, actions (codes R), qui (rôle), **point de contrôle** mesurable. Toujours commencer par la mise en place de la mesure.

## Modèle 9 — Phrase de conclusion pour le dirigeant (tableau de bord)
« Sur les 90 derniers jours, Google a affiché le site [X %] de fois en plus et [Y] requêtes visées sont en première page ; les visites venant de Google ont progressé de [Z %] et les clics vers la réservation de [W %]. Prochaine priorité : [l'action qui freine le plus]. »
