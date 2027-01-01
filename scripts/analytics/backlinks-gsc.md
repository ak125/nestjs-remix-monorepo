# Liens entrants : lire les exports gratuits de la Search Console

Outil hors ligne : `scripts/analytics/backlinks-gsc.ts`. Il ne se connecte à rien et n'écrit dans aucune base.
Porteur : 07. Destinataire : page Marketing › Backlinks, par l'import existant.

## Obtenir le fichier

Search Console › Liens › Exporter les liens externes, en CSV. L'API Google n'expose pas ces données : la
collecte automatique reste « non implémentée » et n'est pas remplacée par un fournisseur payant.

| Fichier | Reconnu à | Donne | Ne donne pas |
|---|---|---|---|
| Principaux sites d'origine | un domaine et des totaux | domaines référents | aucune page source |
| Principales pages cibles | une page du site et des totaux | pages qui reçoivent des liens | aucun lien individuel |
| Principaux textes de lien | un texte | textes d'ancrage | ni source ni cible |
| Exemples de liens, derniers liens | une page source | pages sources | la page cible, sauf colonne présente |

Les en-têtes français sont des libellés attendus, **pas encore vérifiés sur un export réel**. Un en-tête inconnu
fait refuser le fichier en le nommant : l'ajouter à `HEADERS` après contrôle, ne pas renommer la colonne à la main.

## Lire un fichier

```bash
npx tsx scripts/analytics/backlinks-gsc.ts --export /prive/liens.csv --date 2027-01-04 \
  --propriete automecanik.com --historique /prive/historique-liens.json
```

`--domaine-propre` (répétable) nomme un autre domaine du propriétaire. `--page-cible` nomme la page consultée dans
l'interface au moment de l'export ; ne jamais la supposer. L'historique est refusé dans le dépôt, qui est public.

- Relire le même fichier à la même date ne change rien. Une nouvelle date ajoute un relevé, les anciens restent.
- Un autre fichier pour le même rapport et la même date est refusé : rien n'est écrasé.
- Un zéro vaut « inconnu » : Google exporte en zéro les valeurs qu'il affiche comme indisponibles.
- Une ligne illisible est rejetée avec son numéro et son motif ; le fichier brut n'est jamais modifié.
- Google livre un échantillon : une ligne absente du dernier relevé n'est pas un lien perdu.
- Le rapport ne dit pas si un lien est nofollow, ni s'il existe encore.
- Seul un lien dont la source et la cible sont connues peut partir vers l'import. Un total n'en crée jamais.

Limites de l'export : [aide de Google](https://support.google.com/webmasters/answer/9049606).
Aucun lien des concurrents : ce rapport ne couvre que le site vérifié.
