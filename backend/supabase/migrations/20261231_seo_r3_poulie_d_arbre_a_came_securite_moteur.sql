-- =============================================================================
-- Migration : Poulie d'arbre à cames, page conseils R3, soutien du moteur, vis de vilebrequin, ventilateur
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1067, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : la page proposait un cric et une cale de bois sous le moteur, desserrait la vis de vilebrequin
--    sans vérifier la fixation du pignon, ou disait que le ventilateur ne peut pas démarrer contact coupé.
-- RETOUR : 20261231_seo_r3_poulie_d_arbre_a_came_securite_moteur.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_poulie_d_arbre_a_came_securite_moteur$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_poulie_d_arbre_a_came_securite_moteur (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_poulie_d_arbre_a_came_securite_moteur (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('524', 'S4_DEPOSE', 'ae871df3681bf39e85ad454221b2f984', '9e60485a0bf5c936580bc45e0120e3ad', 1,
     $sec_txt$Ainsi, ni le moteur ni son ventilateur ne peuvent démarrer pendant le travail.$sec_txt$,
     $sec_txt$Même contact coupé, le ventilateur peut démarrer. Restez à l'écart et suivez la procédure de mise en sécurité prévue par le constructeur avant d'intervenir.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_d_arbre_a_came_securite_moteur) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1067' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_poulie_d_arbre_a_came_securite_moteur : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_poulie_d_arbre_a_came_securite_moteur : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_d_arbre_a_came_securite_moteur LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1067' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_poulie_d_arbre_a_came_securite_moteur WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_poulie_d_arbre_a_came_securite_moteur : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1067';
  END LOOP;
END
$sec_poulie_d_arbre_a_came_securite_moteur$;
