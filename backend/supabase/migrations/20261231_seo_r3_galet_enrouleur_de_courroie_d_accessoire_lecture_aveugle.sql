-- =============================================================================
-- Migration : Galet enrouleur de courroie d'accessoire, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 312, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_galet_enrouleur_de_courroie_d_accessoire_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('258', 'S4_REPOSE', 'f08cbffbd923f50b3993fdf7ade53e6e', 'ec327b240426c09577f55eb6b867839d', 1,
     $sec_txt$Contact toujours coupé, faites faire deux tours au moteur à la main, avec une clé, dans son sens de rotation. La courroie$sec_txt$,
     $sec_txt$Contact toujours coupé. Immobilisez le véhicule et empêchez tout démarrage selon la notice. Ne faites tourner le moteur à la main que si la procédure du moteur le prévoit, avec le point d'entraînement, l'outil, le sens et le nombre de tours prescrits. Gardez les doigts hors des zones de pincement. En cas de résistance anormale, arrêtez sans forcer. La courroie$sec_txt$),
    ('258', 'S4_REPOSE', 'f08cbffbd923f50b3993fdf7ade53e6e', 'ec327b240426c09577f55eb6b867839d', 2,
     $sec_txt$<p>Ne démarrez pas le moteur tant$sec_txt$,
     $sec_txt$<p>Avant tout démarrage, retirez les outils, remontez les protections et vérifiez la position de boîte et le frein de stationnement selon la notice. Ne démarrez pas le moteur tant$sec_txt$),
    ('conseil-312-S6-20260301', 'S6', 'de654ca9984eaf7ceb92055c33895c84', '35504c1f2fe422d2ea0f1fc0ad81e08e', 1,
     $sec_txt$<li><b>Démarrage</b> : à l'extérieur, loin des portes et des fenêtres, faites tourner le moteur au ralenti.$sec_txt$,
     $sec_txt$<li><b>Démarrage</b> : vérifiez la position de boîte et le frein de stationnement selon la notice. À l'extérieur, loin des portes et des fenêtres, faites tourner le moteur au ralenti.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '312' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '312' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '312';
  END LOOP;
END
$sec_galet_enrouleur_de_courroie_d_accessoire_lecture_aveug$;
