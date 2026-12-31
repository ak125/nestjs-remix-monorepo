-- =============================================================================
-- Migration : Pompe à injection, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3904, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_pompe_a_injection_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_injection_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_injection_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_injection_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3904-S4_DEPOSE', 'S4_DEPOSE', '2da8888e3fcfccf45afeeaa72ae84e53', '7212ce434e9658140b47e74281c94e5e', 1,
     $sec_txt$<li>Couper le contact et laisser le circuit se dépressuriser (moteur froid obligatoire)</li>$sec_txt$,
     $sec_txt$<li>Couper le contact, laisser refroidir le moteur et dépressuriser le circuit selon la procédure du constructeur. Faites vérifier que la pression est retombée, selon la procédure du constructeur, avant d'ouvrir un raccord : un temps d'attente seul ne le prouve pas. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-3904-S4_DEPOSE', 'S4_DEPOSE', '2da8888e3fcfccf45afeeaa72ae84e53', '7212ce434e9658140b47e74281c94e5e', 2,
     $sec_txt$<li>Purger l'air du circuit, reconnecter la batterie, puis démarrer et vérifier l'absence de fuite</li>$sec_txt$,
     $sec_txt$<li>Avant tout démarrage, suivre les étapes de repose plus bas. Sur une pompe entraînée par la distribution, faites contrôler le montage et le calage selon la procédure du moteur avant tout démarrage. Ne faites tourner à la main que si cette procédure le prévoit, outils retirés au moment prescrit. En cas de résistance anormale, arrêtez sans forcer.</li>$sec_txt$),
    ('705', 'S4_REPOSE', '23c4b44042cde1991ff673a2781f3335', 'd8cbd5fb21e3ccdd3ce8115d8eddd953', 1,
     $sec_txt$<li><strong>Remonter la courroie de distribution</strong> — Remettre en place la <b>courroie de distribution</b> en respectant les repères de calage arbre à cames, vilebrequin et pompe à injection. Tendre la courroie selon la procédure constructeur (galet auto-tendeur ou tendeur manuel). Contrôler le calage en faisant tourner le moteur à la main sur deux tours complets.</li>$sec_txt$,
     $sec_txt$<li><strong>Remonter la courroie de distribution</strong> — Remettre en place la <b>courroie de distribution</b> en respectant les repères de calage arbre à cames, vilebrequin et pompe à injection. Tendre la courroie selon la procédure constructeur (galet auto-tendeur ou tendeur manuel). Sur une pompe entraînée par la distribution, faites contrôler le montage et le calage selon la procédure du moteur avant tout démarrage. Ne faites tourner à la main que si cette procédure le prévoit, outils retirés au moment prescrit. En cas de résistance anormale, arrêtez sans forcer.</li>$sec_txt$),
    ('705', 'S4_REPOSE', '23c4b44042cde1991ff673a2781f3335', 'd8cbd5fb21e3ccdd3ce8115d8eddd953', 2,
     $sec_txt$<li><strong>Rebrancher la batterie et purger le circuit carburant</strong> — Rebrancher la <b>batterie</b>. Actionner la pompe d'amorçage manuelle si présente, ou mettre le contact plusieurs fois sans démarrer pour amorcer le circuit haute pression. Démarrer le moteur et laisser tourner au ralenti, puis contrôler l'absence de fuite sur les canalisations et l'absence de fumée anormale.</li>$sec_txt$,
     $sec_txt$<li><strong>Rebrancher la batterie et purger le circuit carburant</strong> — Rebrancher la <b>batterie</b>. Actionner la pompe d'amorçage manuelle si présente, ou mettre le contact plusieurs fois sans démarrer pour amorcer le circuit haute pression. Démarrer le moteur et laisser tourner au ralenti, puis regarder à distance, avec une lampe, sans approcher le visage ni les mains, l'absence de fuite sur les canalisations et de fumée anormale. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-3904-S6', 'S6', 'bb5ef9886c1fd23c295881e8b2f346c0', '256042acf1ac4bcaef124e6ea458b131', 1,
     $sec_txt$<li>Démarrer le moteur et vérifier l'absence de fuite sous le véhicule et au niveau de la pompe</li>$sec_txt$,
     $sec_txt$<li>Démarrer le moteur et regarder la pompe à distance, avec une lampe, sans approcher le visage ni les mains. Regarder aussi le sol depuis le côté, moteur coupé, sans se glisser dessous. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_injection_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3904' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_injection_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_injection_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_injection_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3904' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_injection_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_injection_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3904';
  END LOOP;
END
$sec_pompe_a_injection_gestes$;
