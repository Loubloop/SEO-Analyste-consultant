# Seuils, échelles et formulations

## Core Web Vitals (mobile, données terrain CrUX sur 28 jours = ce que vivent les vrais visiteurs)
| Mesure | Bon | À améliorer | Mauvais |
|---|---|---|---|
| LCP (affichage du plus gros élément) | ≤ 2,5 s | 2,5 – 4 s | > 4 s |
| INP (réactivité) | ≤ 200 ms | 200 – 500 ms | > 500 ms |
| CLS (stabilité visuelle) | ≤ 0,1 | 0,1 – 0,25 | > 0,25 |
- **Terrain (CrUX)** ≠ **laboratoire (Lighthouse)** : donner les deux, dire lequel est lequel, et que le test synthétique est daté.
- TTFB élevé (> 0,8 s) = souvent serveur/cache ; c'est une piste pour un LCP mauvais, pas une preuve.
- Un site trop peu visité n'a pas de données terrain : le dire, ne pas inventer.

## Repères de longueur (repères usuels, pas des règles de Google — à écrire comme tels)
- Title ≈ 50-60 caractères, mot-clé + marque, sans faute, unique par page.
- Meta description ≈ 120-160 caractères, verbe d'action, unique ; sans elle Google invente l'extrait.
- Un seul H1 portant l'idée de la requête ; Hn hiérarchisés ; pas de H3 de pied de page sans valeur.
- Alt descriptif pour les images de contenu ; vide acceptable pour les images décoratives (le dire).
- Plan Hn : premier titre = H1, aucun saut de niveau (H2 → H4), aucun titre vide, pas de point final, pas le même intertitre sur ≥ 3 pages. Détail et gravités : `cocon-semantique.md`.

## Échelle de gravité (partie technique)
- **Critique** : empêche l'indexation correcte d'une page importante (canonical vers une autre page, noindex par erreur, robots qui bloque, boucle de canonicals).
- **Important** : affaiblit visibilité ou expérience (LCP hors seuil, titles fautifs, metas absentes, 404 liée par des sites externes, images très lourdes, doublons de contenu, page sans H1, page qui doit se positionner mais orpheline).
- **Mineur** : sans urgence (doublons de sitemap, hreflang incomplet, redirection propre, saut de niveau Hn, titre vide, gabarit d'intertitres répété, ancres génériques).
- **Conforme** : à signaler aussi (HTTPS, redirections en 301, robots sans blocage) — un audit n'est pas qu'une liste de défauts.

## Impact / effort (recommandations)
- **Impact 1-3** : 3 = gros gain attendu sur les requêtes cibles ; 1 = petit gain.
- **Effort 1-3** : 1 = moins d'un jour ; 2 = quelques jours ; 3 = plus d'une semaine.
- **Coût** : 0 € quand faisable avec les outils déjà en place ; sinon montant ou fourchette annuelle.
- Cases de la matrice : (I3,E1) quick win · (I3,E2) projet prioritaire · (I3,E3) chantier de fond · (I2,E1) gains rapides · (I2,E3) à planifier · (I1,E1) au fil de l'eau · (I1,E2) reporter. **Toujours placer d'après les chiffres du tableau.**

## Profil d'ancres (types)
Marque · URL nue · Générique (« site web », « cliquez ici ») · Descriptive (marque + mot-clé) · Exacte (mot-clé de requête). Naturel = surtout marque/URL nue/générique, très peu d'exactes. Beaucoup d'exactes ou de phrases commerciales (« buy backlinks ») = signal de sur-optimisation ou de spam.

## Qualité d'un lien (grille simple)
Pertinence : 3 tourisme/secteur du client, 2 généraliste, 1 hors sujet. Qualité : 3 DR ≥ 70, 2 DR 40-69, 1 DR < 40. L'attribut dofollow/nofollow n'est pas toujours affiché en version gratuite : le dire.

## Formulations d'hypothèse (à utiliser)
- « Hypothèse à tester : … ; aucune hausse de position n'est garantie ni mesurée. »
- « Objectif à 90 jours (hypothèse), à recalibrer avec la valeur du jour 0. »
- « Corrélation observée, cause à vérifier dans la Search Console. »
- « À confirmer avec le client avant publication. »
À éviter : « garantit », « fera passer en première page », « le site perd X réservations ».
