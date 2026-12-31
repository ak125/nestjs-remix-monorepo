-- =============================================================================
-- Migration : Bouchon d'huile moteur, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 597, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_bouchon_d_huile_moteur_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bouchon_d_huile_moteur_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bouchon_d_huile_moteur_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bouchon_d_huile_moteur_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('431', 'S4_DEPOSE', '0cd31359c764f18c121990a18e450263', '7f2a8a89cd157df3b2dda94514e60863', 1,
     $sec_txt$<p>Le bouchon d'huile moteur est une pièce d'étanchéité vissée sur le carter d'huile ou la culasse selon la conception du moteur. Son remplacement intervient généralement à chaque vidange ou lors d'un constat de fuite (joint torique détérioré, filetage endommagé). Voici la procédure complète de dépose et de remplacement.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le bouchon d'huile moteur est une pièce d'étanchéité vissée sur le carter d'huile ou la culasse selon la conception du moteur. Son remplacement intervient généralement à chaque vidange ou lors d'un constat de fuite (joint torique détérioré, filetage endommagé). Voici la procédure complète de dépose et de remplacement.</p>
$sec_txt$),
    ('conseil-597-S6', 'S6', '50f14631cccf9d16447ca474c05bfbaf', 'b82cbe013e6be45535f1f4d69b2b1c3a', 1,
     $sec_txt$<p>Après la pose d'un bouchon d'huile neuf, une vérification systématique permet de détecter immédiatement toute fuite avant qu'elle ne souille le moteur ou ne provoque un manque d'huile critique.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose d'un bouchon d'huile neuf, une vérification systématique permet de détecter immédiatement toute fuite avant qu'elle ne souille le moteur ou ne provoque un manque d'huile critique.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_d_huile_moteur_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '597' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bouchon_d_huile_moteur_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bouchon_d_huile_moteur_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_d_huile_moteur_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '597' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bouchon_d_huile_moteur_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bouchon_d_huile_moteur_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '597';
  END LOOP;
END
$sec_bouchon_d_huile_moteur_gaz$;
