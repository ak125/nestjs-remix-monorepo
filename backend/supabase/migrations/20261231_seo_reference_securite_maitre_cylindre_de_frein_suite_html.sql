-- Fiche de référence « Maître-cylindre de frein » : consigne d'arrêt dans le texte de l'article.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 142 (gamme 258), 1 colonnes. Aucun DDL, aucun DELETE.
-- Raison : liste de symptômes sans consigne (VERDICT-CODEX-groupe-27c.md) ; un paragraphe ajouté, rien d'autre ne change.
-- Après écriture : vider la copie de /reference-auto/maitre-cylindre-de-frein.
-- Retour : 20261231_seo_reference_securite_maitre_cylindre_de_frein_suite_html.down.sql, à la main.
-- Garde  : valeur exacte de chaque colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref258_html$
DECLARE
  v_ok boolean;
BEGIN
  PERFORM 1 FROM public.__seo_reference WHERE id = 142 AND pg_id = 258 AND slug = 'maitre-cylindre-de-frein' FOR UPDATE;
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 142 AND pg_id = 258 AND slug = 'maitre-cylindre-de-frein'
       AND content_html IS NOT DISTINCT FROM '<div class="reference-content"><section><h2>Rôle mécanique</h2><p>Transformer l''action de la pedale en pression hydraulique</p></section><section><h2>Règles métier</h2><ul><li>generer la pression</li><li>alimenter le circuit</li><li>commander le freinage</li></ul></section><section><h2>Symptômes associés</h2><p>Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.</p><ul><li>Pedale de frein qui s enfonce lentement a l arret</li><li>Niveau liquide baisse fuite visible</li><li>Pedale de frein molle malgre une purge recente</li><li>Liquide de frein qui fuit dans l habitacle servo</li><li>Perte de freinage progressive sur un circuit</li><li>Voyant niveau liquide de frein allume</li></ul></section></div>'
  ) THEN
    RAISE NOTICE 'ref258_html : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    content_html = '<div class="reference-content"><section><h2>Rôle mécanique</h2><p>Transformer l''action de la pedale en pression hydraulique</p></section><section><h2>Règles métier</h2><ul><li>generer la pression</li><li>alimenter le circuit</li><li>commander le freinage</li></ul></section><section><h2>Symptômes associés</h2><p>Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.</p><ul><li>Pedale de frein qui s enfonce lentement a l arret</li><li>Niveau liquide baisse fuite visible</li><li>Pedale de frein molle malgre une purge recente</li><li>Liquide de frein qui fuit dans l habitacle servo</li><li>Perte de freinage progressive sur un circuit</li><li>Voyant niveau liquide de frein allume</li></ul></section></div>'
   WHERE id = 142 AND pg_id = 258 AND slug = 'maitre-cylindre-de-frein'
     AND content_html IS NOT DISTINCT FROM '<div class="reference-content"><section><h2>Rôle mécanique</h2><p>Transformer l''action de la pedale en pression hydraulique</p></section><section><h2>Règles métier</h2><ul><li>generer la pression</li><li>alimenter le circuit</li><li>commander le freinage</li></ul></section><section><h2>Symptômes associés</h2><ul><li>Pedale de frein qui s enfonce lentement a l arret</li><li>Niveau liquide baisse fuite visible</li><li>Pedale de frein molle malgre une purge recente</li><li>Liquide de frein qui fuit dans l habitacle servo</li><li>Perte de freinage progressive sur un circuit</li><li>Voyant niveau liquide de frein allume</li></ul></section></div>'
  RETURNING (content_html IS NOT DISTINCT FROM '<div class="reference-content"><section><h2>Rôle mécanique</h2><p>Transformer l''action de la pedale en pression hydraulique</p></section><section><h2>Règles métier</h2><ul><li>generer la pression</li><li>alimenter le circuit</li><li>commander le freinage</li></ul></section><section><h2>Symptômes associés</h2><p>Ne prenez pas la route si du liquide de frein fuit ou si la pédale réagit anormalement. Arrêtez le véhicule dès que possible en sécurité si vous roulez déjà. Ne repartez pas et faites remorquer la voiture.</p><ul><li>Pedale de frein qui s enfonce lentement a l arret</li><li>Niveau liquide baisse fuite visible</li><li>Pedale de frein molle malgre une purge recente</li><li>Liquide de frein qui fuit dans l habitacle servo</li><li>Perte de freinage progressive sur un circuit</li><li>Voyant niveau liquide de frein allume</li></ul></section></div>') INTO v_ok;
  IF v_ok IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'ref258_html : texte attendu absent ou texte relu différent ; rien n''est écrit';
  END IF;
END
$ref258_html$;
