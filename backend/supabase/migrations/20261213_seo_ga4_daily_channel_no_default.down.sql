-- Rollback: 20261213_seo_ga4_daily_channel_no_default (mandat JD)
-- Remet le défaut 'organic' sur `__seo_ga4_daily.channel`, table mère et
-- partitions (état posé par 20260425_seo_observability_timeseries.sql).
-- Attention : ce défaut reclasse en « organic » toute ligne écrite sans canal ;
-- l'écrivain du dépôt fournit toujours le canal, le retour ne change donc rien
-- pour lui. Aucune donnée n'est modifiée.
-- L'engine est forward-only : ce fichier se lance à la main.
BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

ALTER TABLE public.__seo_ga4_daily ALTER COLUMN channel SET DEFAULT 'organic';

COMMIT;
