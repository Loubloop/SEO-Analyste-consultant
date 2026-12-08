# skills-seo

Skill pour Claude Code : **audit SEO complet d'un site**, du relevé technique au plan d'action à 90 jours, avec preuves et sans chiffre inventé.

## Contenu
| Skill | Rôle |
|---|---|
| [`seo-audit-complet`](seo-audit-complet/SKILL.md) | Méthode en 8 étapes (cadrage, positions Google, technique, on-page, structure Hn, maillage interne et cocon sémantique, popularité et local, mesure, visibilité IA, recommandations et plan 90 jours), modèles de livrables, aide à l'oral. Inclut `scripts/seo_audit.sh`, un relevé technique en lecture seule (curl). |

## Installation
Copier le dossier `seo-audit-complet` dans l'un de ces emplacements :
- **Pour tous vos projets** : `~/.claude/skills/seo-audit-complet/` (sous Windows : `C:\Users\<vous>\.claude\skills\`)
- **Pour un seul projet** : `<projet>/.claude/skills/seo-audit-complet/`

Puis, dans Claude Code : « Fais l'audit SEO complet de https://exemple.com » (ou `/seo-audit-complet`).

## Le script seul
```bash
bash seo-audit-complet/scripts/seo_audit.sh https://exemple.com /page-a/ /page-b/ --images --psi --hn --maillage
```
`--hn` : plan complet des titres H1-H6 (sauts de niveau, titres vides, intertitres répétés). `--maillage` : liens entrants dans le corps des pages du sitemap, ancres, pages orphelines.
Dépendances : bash, curl, sed, awk, grep (Git Bash sous Windows). Lecture seule : aucune écriture sur le site audité. Pour `--psi`, définir `PSI_KEY` (clé gratuite de l'API PageSpeed Insights) si le quota partagé est dépassé.

## Ce que le skill ne fait pas seul
Positions Google en navigation privée depuis le lieu cible, relevés Ahrefs/Semrush (captcha), fiche d'établissement Google, tests dans Perplexity/ChatGPT/Gemini, accès Search Console/GA4 : le skill fournit les fiches de relevé et demande les captures à l'humain.

## Origine
Issu d'un audit réel noté en formation (référencement web) : les pièges rencontrés sont documentés dans `references/pieges-et-lecons.md`.
