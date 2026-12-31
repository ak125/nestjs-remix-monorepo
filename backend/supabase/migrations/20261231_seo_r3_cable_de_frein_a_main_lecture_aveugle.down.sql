-- =============================================================================
-- Retour de 20261231_seo_r3_cable_de_frein_a_main_lecture_aveugle.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 124, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cable_de_frein_a_main_lecture_aveugle_r$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cable_de_frein_a_main_lecture_aveugle_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cable_de_frein_a_main_lecture_aveugle_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('127', 'S2', 'a93362b878713709adead9eb2d19c8d1', '5b22457cbb013db47213853bf917f7f3', 1,
     $sec_txt$Si vous êtes au volant, arrêtez complètement la voiture avec la pédale de frein et maintenez-la immobilisée. Seulement à l'arrêt, appliquez la procédure de stationnement de la notice. Ne passez jamais sur P en mouvement. De l'extérieur, ne tentez pas de retenir ou de caler une voiture en mouvement. Écartez-vous de sa trajectoire et faites appel à une assistance. Faire contrôler les câbles des deux côtés$sec_txt$,
     $sec_txt$Engager une vitesse ou la position P, puis caler les roues. Faire contrôler les câbles des deux côtés$sec_txt$),
    ('128', 'S4_DEPOSE', '2155b829e32e05d71aaeb7b792f788b9', 'bb032f0b2c52f06856fa3684be456c0c', 1,
     $sec_txt$sous 2 mm de garniture, il faut les remplacer sans délai. Si le constructeur demande un changement plus tôt, suivez sa limite.$sec_txt$,
     $sec_txt$sous 2 mm de garniture, il faut les remplacer sans délai.$sec_txt$),
    ('128', 'S4_DEPOSE', '2155b829e32e05d71aaeb7b792f788b9', 'bb032f0b2c52f06856fa3684be456c0c', 2,
     $sec_txt$Démontez les protections placées sous la voiture. Ne déposez pas l'échappement vous-même.$sec_txt$,
     $sec_txt$Démontez les protections placées sous la voiture, et l'échappement si le constructeur le demande.$sec_txt$),
    ('128', 'S4_DEPOSE', '2155b829e32e05d71aaeb7b792f788b9', 'bb032f0b2c52f06856fa3684be456c0c', 3,
     $sec_txt$<p><b>Échappement :</b> Si la dépose de l'échappement est nécessaire, confiez cette intervention à un professionnel. Aucun démarrage avant remontage et contrôle de l'échappement.</p>
<p><b>À réunir :</b>$sec_txt$,
     $sec_txt$<p><b>À réunir :</b>$sec_txt$),
    ('129', 'S4_REPOSE', 'fd22b8e38018463c427a2d7c2f383613', 'ff3fca558c67c39f89698fb9944852f0', 1,
     $sec_txt$<li>Si l'échappement a été déposé : aucun démarrage avant remontage et contrôle de l'échappement par le professionnel.</li>
  <li>Remontez les roues, reposez$sec_txt$,
     $sec_txt$<li>Remontez les roues, reposez$sec_txt$),
    ('9eb3ac73-c205-4ea5-8bd6-74bdb5e9c2ca', 'S5', '547f58c58883b2ffda67b9ad97e7470e', '93cc8c1931b6457ffbcf3bc807410092', 1,
     $sec_txt$faites contrôler la tenue du frein de stationnement en atelier. Ne l'essayez ni en roulant ni en laissant partir la voiture en pente.$sec_txt$,
     $sec_txt$faire l'essai à l'arrêt, d'abord sur un sol plat, puis en pente$sec_txt$),
    ('a4c520af-c131-43c7-b0ad-49a9b6aeff48', 'S6', '40082e55f2cc8b570c3018dc37e067d0', '7b7fb098350719188198618290980b98', 1,
     $sec_txt$<li><b>Tenue du frein</b> : faites contrôler la tenue du frein de stationnement en atelier. Ne l'essayez ni en roulant ni en laissant partir la voiture en pente.</li>$sec_txt$,
     $sec_txt$<li><b>Essai en pente</b> : commencez sur un sol plat, puis sur une pente légère et dégagée. Gardez le pied prêt à freiner. La voiture doit rester immobile.</li>$sec_txt$),
    ('5e0e2050-589c-4e4e-ada5-df2ad3acfbb1', 'S8', '046241840d8e618eb81bdf035bb6c2e7', '07b42fb6b4330a20958c8e078c3413f9', 1,
     $sec_txt$Si vous êtes au volant, arrêtez complètement la voiture avec la pédale de frein et maintenez-la immobilisée. Seulement à l'arrêt, appliquez la procédure de stationnement de la notice. Ne passez jamais sur P en mouvement. De l'extérieur, ne tentez pas de retenir ou de caler une voiture en mouvement. Écartez-vous de sa trajectoire et faites appel à une assistance. Ne comptez plus$sec_txt$,
     $sec_txt$Engagez une vitesse ou la position P, puis calez les roues. Ne comptez plus$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cable_de_frein_a_main_lecture_aveugle_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '124' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cable_de_frein_a_main_lecture_aveugle_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cable_de_frein_a_main_lecture_aveugle_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cable_de_frein_a_main_lecture_aveugle_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '124' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cable_de_frein_a_main_lecture_aveugle_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cable_de_frein_a_main_lecture_aveugle_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '124';
  END LOOP;
END
$sec_cable_de_frein_a_main_lecture_aveugle_r$;
