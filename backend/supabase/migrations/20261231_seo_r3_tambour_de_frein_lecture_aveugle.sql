-- =============================================================================
-- Migration : Tambour de frein, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 123, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_tambour_de_frein_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tambour_de_frein_lecture_aveugle$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tambour_de_frein_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tambour_de_frein_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('121', 'S4_DEPOSE', '1ce3b86494057fbdfda2fc631ccafcee', 'eb8439cfe1522e16230d6dd8b1aee899', 1,
     $sec_txt$sous 2 mm de garniture, il faut les remplacer sans délai.$sec_txt$,
     $sec_txt$sous 2 mm de garniture, il faut les remplacer sans délai. Si le constructeur demande un changement plus tôt, suivez sa limite.$sec_txt$),
    ('122', 'S4_REPOSE', 'a40db98b9b20668b620524e79c1cb515', 'ab08a91c97d11d67d21643b2d5b124d9', 1,
     $sec_txt$<li>Faites les mêmes gestes sur l'autre roue$sec_txt$,
     $sec_txt$<li>Sur un tambour à moyeu intégré, faites réaliser et contrôler la fixation du moyeu, le réglage éventuel du roulement et son verrouillage dans l'ordre prescrit avant de reposer la roue.</li>
  <li>Faites les mêmes gestes sur l'autre roue$sec_txt$),
    ('dab85d45-959c-4d7f-8257-b805ac8701d2', 'S6', '708237146bf052b9a55cdb69c03e17b7', '3d42b5ae812c962b8fbc9d5015b1f527', 1,
     $sec_txt$même dans une pente assez raide.$sec_txt$,
     $sec_txt$même dans une pente assez raide. N'en faites pas un essai en pente : faites contrôler sa tenue en atelier.$sec_txt$),
    ('dab85d45-959c-4d7f-8257-b805ac8701d2', 'S6', '708237146bf052b9a55cdb69c03e17b7', '3d42b5ae812c962b8fbc9d5015b1f527', 2,
     $sec_txt$évitez les freinages brusques pendant les premiers trajets et suivez les consignes du fabricant.$sec_txt$,
     $sec_txt$suivez les consignes du fabricant pendant les premiers trajets. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tambour_de_frein_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '123' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tambour_de_frein_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tambour_de_frein_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tambour_de_frein_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '123' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tambour_de_frein_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tambour_de_frein_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '123';
  END LOOP;
END
$sec_tambour_de_frein_lecture_aveugle$;
