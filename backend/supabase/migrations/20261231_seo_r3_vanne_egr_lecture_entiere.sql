-- =============================================================================
-- Migration : Vanne EGR, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1145, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_vanne_egr_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_vanne_egr_lecture_entiere$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_vanne_egr_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_vanne_egr_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('541', 'S2', '362398a92a7ea183fdf6ae487f03cc9a', 'b6c29ee35580b986459529bcca12b1c6', 1,
     $sec_txt$Un nettoyage au spray décarbonatant avec actionnement manuel du clapet peut résoudre le problème sans remplacement.$sec_txt$,
     $sec_txt$Un nettoyage au spray décarbonatant peut résoudre le problème sans remplacement. Il se fait moteur arrêté et froid, vanne démontée et débranchée, dans un endroit bien aéré, avec des gants et des lunettes. Ce spray est très inflammable : ne l'utilisez jamais près d'une pièce chaude, d'une flamme ou d'une étincelle. Ne mettez pas les doigts dans le clapet.$sec_txt$),
    ('541', 'S2', '362398a92a7ea183fdf6ae487f03cc9a', 'b6c29ee35580b986459529bcca12b1c6', 2,
     $sec_txt$Tenter un nettoyage au spray décarbonatant avant remplacement.$sec_txt$,
     $sec_txt$Avant tout nettoyage, lisez les précautions ci-dessous et la notice du produit. Ne pulvérisez rien sur une pièce chaude.$sec_txt$),
    ('542', 'S4_DEPOSE', '4c601176d51b54040e58b07215eb821f', 'd7360cf88e8b058a961d21dcd9324fb4', 1,
     $sec_txt$<b>1.</b> Débrancher la batterie$sec_txt$,
     $sec_txt$<b>1.</b> Couper le moteur et attendre qu'il soit complètement froid : la vanne et les conduits d'échappement brûlent. Si la vanne est refroidie par eau, ne jamais ouvrir ce circuit quand le moteur est chaud. Débrancher ensuite la batterie$sec_txt$),
    ('542', 'S4_DEPOSE', '4c601176d51b54040e58b07215eb821f', 'd7360cf88e8b058a961d21dcd9324fb4', 2,
     $sec_txt$utiliser du débloquant)$sec_txt$,
     $sec_txt$utiliser du débloquant sur une pièce froide, loin de toute flamme : il est très inflammable)$sec_txt$),
    ('conseil-1145-S5-1771439231649', 'S5', '9e98c3f2d5e24df93285c69919ddad14', 'd0bb13049e3bd62274d652f44a5a683a', 1,
     $sec_txt$utiliser un produit dégrippant, préchauffer si possible et respecter le couple constructeur pour éviter la casse$sec_txt$,
     $sec_txt$utiliser un produit dégrippant sur une pièce froide, ne jamais la chauffer ensuite, car ce produit est très inflammable, et respecter le couple constructeur pour éviter la casse. Si la vis reste bloquée, confier le travail à un professionnel$sec_txt$),
    ('conseil-1145-S6', 'S6', 'a58f20214543cb84c88e8dfc2106bf7b', '3d10286880efa275f5d602207cb0913f', 1,
     $sec_txt$</strong> : moteur à température normale, le ralenti$sec_txt$,
     $sec_txt$</strong> : faites tourner le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Moteur à température normale, le ralenti$sec_txt$),
    ('conseil-1145-S6', 'S6', 'a58f20214543cb84c88e8dfc2106bf7b', '3d10286880efa275f5d602207cb0913f', 2,
     $sec_txt$moteur chaud, vérifier visuellement que le joint$sec_txt$,
     $sec_txt$moteur arrêté et refroidi, vérifier visuellement que le joint$sec_txt$),
    ('conseil-1145-S6', 'S6', 'a58f20214543cb84c88e8dfc2106bf7b', '3d10286880efa275f5d602207cb0913f', 3,
     $sec_txt$(trace noire carbonée ou sifflement)$sec_txt$,
     $sec_txt$(trace noire carbonée)$sec_txt$),
    ('conseil-1145-S6', 'S6', 'a58f20214543cb84c88e8dfc2106bf7b', '3d10286880efa275f5d602207cb0913f', 4,
     $sec_txt$lors d'une accélération depuis 1 500 tr/min en 2ème rapport, observer l'échappement —$sec_txt$,
     $sec_txt$ne cherchez pas à regarder l'échappement en conduisant. Si une fumée noire persiste, faites contrôler le moteur en atelier —$sec_txt$),
    ('conseil-1145-S6', 'S6', 'a58f20214543cb84c88e8dfc2106bf7b', '3d10286880efa275f5d602207cb0913f', 5,
     $sec_txt$vérifier l'absence de fuite sur les raccords hydrauliques de la vanne et s'assurer$sec_txt$,
     $sec_txt$vérifier, moteur arrêté et froid, l'absence de fuite sur les raccords hydrauliques de la vanne et s'assurer$sec_txt$),
    ('conseil-1145-S8-1771439231779', 'S8', '53ae75da80310fc8e89085c03b40bc42', '913cce4f7ace75c3f0d25309feb57fff', 1,
     $sec_txt$Oui, avec un nettoyant spécifique EGR. Démonter la vanne, tremper ou pulvériser, nettoyer les conduits.$sec_txt$,
     $sec_txt$Oui, moteur arrêté et froid, avec un nettoyant spécifique EGR et en suivant son étiquette. Démonter et débrancher la vanne, puis la nettoyer dehors ou dans un endroit bien aéré, avec des gants et des lunettes. Ce produit est très inflammable : le tenir loin de toute flamme et de toute pièce chaude. Ne pas tremper les parties électriques.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vanne_egr_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1145' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_vanne_egr_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_vanne_egr_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vanne_egr_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1145' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_vanne_egr_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_vanne_egr_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1145';
  END LOOP;
END
$sec_vanne_egr_lecture_entiere$;
