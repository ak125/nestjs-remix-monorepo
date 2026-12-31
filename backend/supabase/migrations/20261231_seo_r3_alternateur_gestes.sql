-- =============================================================================
-- Migration : Alternateur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 4, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_alternateur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_alternateur_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_alternateur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_alternateur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-4-S6-1771583661643', 'S6', 'ec4a7a7934638b228dacfa18bb28faca', 'c78ac0246f47a70c44fc737f2a787df3', 1,
     $sec_txt$  <li><strong>Inspecter la poulie d'alternateur à débrayage</strong> — Sur les véhicules récents équipés d'une poulie libre (OAP — Overrunning Alternator Pulley), vérifier l'absence de jeu axial et que la poulie transmet bien la rotation (tourner à la main : la poulie doit bloquer dans un sens et tourner librement dans l'autre).</li>$sec_txt$,
     $sec_txt$  <li><strong>Inspecter la poulie d'alternateur à débrayage</strong> — Sur les véhicules récents équipés d'une poulie libre (OAP — Overrunning Alternator Pulley), moteur arrêté, redémarrage empêché et entraînement sécurisé selon la notice, vérifier l'absence de jeu axial et que la poulie transmet bien la rotation (tourner à la main : la poulie doit bloquer dans un sens et tourner librement dans l'autre).</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_alternateur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '4' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_alternateur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_alternateur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_alternateur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '4' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_alternateur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_alternateur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '4';
  END LOOP;
END
$sec_alternateur_gestes$;
