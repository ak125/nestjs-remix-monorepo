-- =============================================================================
-- Migration : Pompe de direction assistée, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 12, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_pompe_de_direction_assistee_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_de_direction_assistee_gaz$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_de_direction_assistee_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_de_direction_assistee_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('44', 'S4_REPOSE', '9e9acaf94be419b499aeaca16f610c4d', '54518381741e88555280192deec09550', 1,
     $sec_txt$<p>Le remontage de la pompe de direction assistée implique obligatoirement une purge complète du circuit hydraulique après repose. Sans purge, les bulles d'air dans le circuit provoquent un grincement caractéristique au braquage et accélèrent l'usure de la pompe neuve. Ne jamais démarrer le moteur sans s'assurer que le bocal de liquide de direction est au niveau maximum.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remontage de la pompe de direction assistée implique obligatoirement une purge complète du circuit hydraulique après repose. Sans purge, les bulles d'air dans le circuit provoquent un grincement caractéristique au braquage et accélèrent l'usure de la pompe neuve. Ne jamais démarrer le moteur sans s'assurer que le bocal de liquide de direction est au niveau maximum.</p>
$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', '20fa97eed2ede7a966bfd45cc5e81aff', 'e71af3bce2c3c3d971f9d533def9abca', 1,
     $sec_txt$<h4>Contrôles statiques (moteur tournant)</h4><ul><li>Vérifier le niveau de liquide dans le réservoir après purge (entre MIN et MAX, moteur chaud)</li>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h4>Contrôles statiques (moteur tournant)</h4><ul><li>Vérifier le niveau de liquide dans le réservoir après purge (entre MIN et MAX, moteur chaud)</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '12' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_de_direction_assistee_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_de_direction_assistee_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '12' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_de_direction_assistee_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_de_direction_assistee_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '12';
  END LOOP;
END
$sec_pompe_de_direction_assistee_gaz$;
