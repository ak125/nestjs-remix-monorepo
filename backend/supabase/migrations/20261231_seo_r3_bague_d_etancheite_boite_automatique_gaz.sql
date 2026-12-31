-- =============================================================================
-- Migration : Bague d'étanchéité boîte automatique, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 626, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_bague_d_etancheite_boite_automatique_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bague_d_etancheite_boite_automatique_gaz$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bague_d_etancheite_boite_automatique_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bague_d_etancheite_boite_automatique_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-626-S4_DEPOSE', 'S4_DEPOSE', '7667fb30a0d9598af4b71472906a2886', 'ae514da8f19a555dbce47162253ebeb0', 1,
     $sec_txt$<p>Le remplacement d'une bague d'étanchéité boîte automatique est une opération qui nécessite de déposer les arbres de transmission, ce qui classe cette intervention dans la catégorie des travaux d'atelier. Un outillage adapté est indispensable : extracteur de bague, emmancheur de bague, support de boîte.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'une bague d'étanchéité boîte automatique est une opération qui nécessite de déposer les arbres de transmission, ce qui classe cette intervention dans la catégorie des travaux d'atelier. Un outillage adapté est indispensable : extracteur de bague, emmancheur de bague, support de boîte.</p>
$sec_txt$),
    ('conseil-626-S4_REPOSE', 'S4_REPOSE', '103e599c251f817d614373f5fc09cbd1', '41bf89376c3cdbda1596b4ad0e2ce206', 1,
     $sec_txt$<p>La repose d'une bague d'étanchéité boîte automatique est l'étape la plus délicate de l'intervention : un emmanchement incorrect — trop incliné, trop enfoncé ou insuffisamment enfoncé — conduit à une reprise de fuite immédiate ou différée. L'outil d'emmanchement adapté (emmancheur tubulaire de diamètre correspondant à la bague) est indispensable pour garantir une repose propre.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose d'une bague d'étanchéité boîte automatique est l'étape la plus délicate de l'intervention : un emmanchement incorrect — trop incliné, trop enfoncé ou insuffisamment enfoncé — conduit à une reprise de fuite immédiate ou différée. L'outil d'emmanchement adapté (emmancheur tubulaire de diamètre correspondant à la bague) est indispensable pour garantir une repose propre.</p>
$sec_txt$),
    ('conseil-626-S6', 'S6', '8d1afc515dc36c92aa9fa5e881cbc435', 'f3b598ef5539935a2cd2ec44def33421', 1,
     $sec_txt$<p>Après le remplacement d'une bague d'étanchéité boîte automatique, un protocole de vérification rigoureux est nécessaire pour confirmer l'étanchéité et le bon fonctionnement de la transmission avant de remettre le véhicule en circulation.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement d'une bague d'étanchéité boîte automatique, un protocole de vérification rigoureux est nécessaire pour confirmer l'étanchéité et le bon fonctionnement de la transmission avant de remettre le véhicule en circulation.</p>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_boite_automatique_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '626' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bague_d_etancheite_boite_automatique_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bague_d_etancheite_boite_automatique_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_boite_automatique_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '626' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bague_d_etancheite_boite_automatique_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bague_d_etancheite_boite_automatique_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '626';
  END LOOP;
END
$sec_bague_d_etancheite_boite_automatique_gaz$;
