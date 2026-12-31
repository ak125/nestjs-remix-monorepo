-- =============================================================================
-- Migration : Mâchoires de frein, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 70, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_machoires_de_frein_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_machoires_de_frein_lecture_aveugle$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_machoires_de_frein_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_machoires_de_frein_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('86', 'S4_REPOSE', 'f98c9c19efe4f41e9bd059f7842560ea', 'debb9cb196a3b83e0a4378280610f2f4', 1,
     $sec_txt$Si le circuit de freinage a été ouvert, purgez-le avec le liquide demandé par le constructeur.$sec_txt$,
     $sec_txt$Si le circuit de freinage a été ouvert, purgez-le avec la méthode et le liquide prescrits par le constructeur. Sans le matériel ou la procédure, faites faire la purge en atelier.$sec_txt$),
    ('90f3e95c-2823-4dac-95df-f4f1ee91714f', 'S6', '8dc120437763ad2ecf83aba8a390c05b', '8c2ec2cf6e3f133446d19b97699bd9e9', 1,
     $sec_txt$même dans une pente assez raide.$sec_txt$,
     $sec_txt$même dans une pente assez raide. N'en faites pas un essai en pente : faites contrôler sa tenue en atelier.$sec_txt$),
    ('90f3e95c-2823-4dac-95df-f4f1ee91714f', 'S6', '8dc120437763ad2ecf83aba8a390c05b', '8c2ec2cf6e3f133446d19b97699bd9e9', 2,
     $sec_txt$évitez les freinages brusques pendant les premiers trajets et suivez les consignes du fabricant.$sec_txt$,
     $sec_txt$suivez les consignes du fabricant pendant les premiers trajets. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$),
    ('87', 'S7', 'f0d807e1c2ab14e27c5cf68a8fc23eee', '67594acd6d23ed6c62d748765550a6d3', 1,
     $sec_txt$Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.$sec_txt$,
     $sec_txt$Si une défaillance des mâchoires est suspectée, arrêtez-vous en sécurité. En cas de freinage anormal, de fuite, de roue bloquée ou de pédale molle, ne repartez pas et faites dépanner la voiture.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_machoires_de_frein_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '70' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_machoires_de_frein_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_machoires_de_frein_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_machoires_de_frein_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '70' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_machoires_de_frein_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_machoires_de_frein_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '70';
  END LOOP;
END
$sec_machoires_de_frein_lecture_aveugle$;
