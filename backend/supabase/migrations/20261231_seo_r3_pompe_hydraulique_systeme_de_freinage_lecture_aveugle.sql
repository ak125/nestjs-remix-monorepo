-- =============================================================================
-- Migration : Pompe hydraulique système de freinage, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1115, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_pompe_hydraulique_systeme_de_freinage_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1115-S7-1772410241', 'S7', '65418ca6f7d10921964295266362c53a', 'c67ce4f21f13acef4d42a3ba6fd6308f', 1,
     $sec_txt$la pièce à remplacer systématiquement en même temps que la pompe. Un accumulateur épuisé force la pompe neuve à tourner en permanence et l'use prématurément. Si le budget ne permet pas de remplacer les deux en même temps, tester l'accumulateur en premier (test des appuis pédale contact coupé) pour s'assurer qu'il n'est pas la cause du remplacement de la pompe.$sec_txt$,
     $sec_txt$faites-le contrôler en atelier en même temps que la pompe, quelle que soit la dépense envisagée. Un accumulateur épuisé force la pompe neuve à tourner en permanence et l'use prématurément.$sec_txt$),
    ('conseil-1115-S7-1772410241', 'S7', '65418ca6f7d10921964295266362c53a', 'c67ce4f21f13acef4d42a3ba6fd6308f', 2,
     $sec_txt$Un test au moteur froid (pédale qui s'enfonce lors du démarrage = servofrein sain) permet de distinguer les deux causes.$sec_txt$,
     $sec_txt$Une variation de la pédale au démarrage ne suffit pas à prouver que le servofrein fonctionne. Faites contrôler l'assistance en atelier.$sec_txt$),
    ('conseil-1115-S8-1772410241', 'S8', '853c8f525d4072bdf5d3c8b459a7a588', 'f6bea8405ad63e5c794e7a665ee04894', 1,
     $sec_txt$Dans 80 % des cas, c'est l'accumulateur de pression qui est épuisé, pas la pompe. Avant de commander la pompe (pièce plus coûteuse et plus longue à poser), réaliser le test suivant : couper le contact et appuyer sur la pédale de frein à fond 10 fois. Si la pédale devient dure en moins de 3 appuis avec un accumulateur neuf, la pompe est défaillante. Si la pédale tient 10 appuis ou plus avec le même accumulateur, la pompe est saine. Commencer par remplacer l'accumulateur (10 à 80 euros selon le modèle) : dans la majorité des cas, le problème est résolu sans toucher à la pompe.$sec_txt$,
     $sec_txt$L'accumulateur, la pompe ou une fuite peuvent être en cause. Un nombre d'appuis sur la pédale ne permet pas de juger l'accumulateur ni la pompe : faites contrôler la pression en atelier. Attendez ce contrôle avant de commander une pièce.$sec_txt$),
    ('conseil-1115-S8-1772410241', 'S8', '853c8f525d4072bdf5d3c8b459a7a588', 'f6bea8405ad63e5c794e7a665ee04894', 2,
     $sec_txt$Non, en aucun cas. Sur les véhicules$sec_txt$,
     $sec_txt$Ne roulez pas, même sur une courte distance. Faites transporter la voiture. Sur les véhicules$sec_txt$),
    ('conseil-1115-S8-1772410241', 'S8', '853c8f525d4072bdf5d3c8b459a7a588', 'f6bea8405ad63e5c794e7a665ee04894', 3,
     $sec_txt$la conduite est dangereuse mais physiquement possible sur courte distance jusqu'à l'atelier.$sec_txt$,
     $sec_txt$le véhicule ne doit pas circuler non plus.$sec_txt$),
    ('conseil-1115-S8-1772410241', 'S8', '853c8f525d4072bdf5d3c8b459a7a588', 'f6bea8405ad63e5c794e7a665ee04894', 4,
     $sec_txt$Le type de liquide dépend du constructeur et du modèle. Les systèmes Citroën/Peugeot à technologie hydraulique (BX, Xantia, XM, C5, 406, 407, Xsara Picasso hydraulique) utilisent du LHM (Liquide Hydraulique Minéral, vert) ou du LDS (liquid destiné aux systèmes DCS/Hydractive) selon la génération. Ces liquides sont minéraux et incompatibles avec le DOT. Tous les autres systèmes ABS/ESP (Renault, Volkswagen, Ford, Toyota, BMW, etc.) utilisent du liquide de frein synthétique DOT 4 ou DOT 5.1. La mention du type de liquide figure sur l'étiquette collée sur le réservoir hydraulique. Ne jamais mélanger sous aucun prétexte.$sec_txt$,
     $sec_txt$Faites identifier le circuit et la spécification du liquide prescrite par le constructeur pour votre véhicule. Ne choisissez pas le liquide d'après la marque, la couleur ou le type de suspension. Ne mélangez pas les liquides. En cas de doute ou d'erreur de remplissage, ne roulez pas et faites contrôler le circuit en atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1115' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1115' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1115';
  END LOOP;
END
$sec_pompe_hydraulique_systeme_de_freinage_lecture_aveugle$;
