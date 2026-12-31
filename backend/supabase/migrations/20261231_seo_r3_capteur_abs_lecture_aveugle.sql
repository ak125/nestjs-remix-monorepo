-- =============================================================================
-- Migration : Capteur ABS, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 412, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_capteur_abs_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_abs_lecture_aveugle$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_abs_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_abs_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('306', 'S2', '82507c8cff2c0387b284cbc740e51ec6', 'e79c1f92408ce47b7044d14be8e0d9fa', 1,
     $sec_txt$faites contrôler tous les freins sans attendre.$sec_txt$,
     $sec_txt$arrêtez-vous en sécurité et ne repartez pas : faites contrôler tous les freins.$sec_txt$),
    ('306', 'S2', '82507c8cff2c0387b284cbc740e51ec6', 'e79c1f92408ce47b7044d14be8e0d9fa', 2,
     $sec_txt$<p>Oui, mais prudemment et à vitesse modérée, jusqu'à un atelier, si le voyant ABS est allumé seul. Le freinage normal reste, mais sans antiblocage : en freinage fort, les roues peuvent se bloquer et la voiture ne répond plus au volant.</p>$sec_txt$,
     $sec_txt$<p>Si le freinage est inhabituel, si la pédale est anormale ou si le voyant de frein rouge accompagne celui de l'ABS, arrêtez-vous en sécurité et ne repartez pas. Appelez une assistance.</p>
<p>Avec le seul voyant ABS et un freinage normal, suivez la notice pour rejoindre prudemment un atelier si elle le permet. L'antiblocage ne fonctionne plus : en freinage fort, les roues peuvent se bloquer et la voiture ne répond plus au volant.</p>$sec_txt$),
    ('306', 'S2', '82507c8cff2c0387b284cbc740e51ec6', 'e79c1f92408ce47b7044d14be8e0d9fa', 3,
     $sec_txt$<p><b>Si le voyant de frein rouge s'allume aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</b> Le freinage lui-même peut être touché. Appelez un professionnel.</p>$sec_txt$,
     $sec_txt$<p>Avec le voyant de frein rouge, le freinage lui-même peut être touché.</p>$sec_txt$),
    ('307', 'S4_DEPOSE', 'daa0489ffd719019f6d4f75b8be82dcf', 'c398cd3f849823d6b50394f124bfd28d', 1,
     $sec_txt$la vitesse donnée par chaque roue.$sec_txt$,
     $sec_txt$la vitesse donnée par chaque roue. Ne faites jamais tourner les roues avec le moteur quand la voiture est sur chandelles : confiez cette mesure à un atelier.$sec_txt$),
    ('2c62401e-5f82-4868-9f6b-3e79da71e69d', 'S6', '5e2fd6b60a499ba033d63c80f8a88c26', '5bbf96fd532831b3102c1dbf1618307b', 1,
     $sec_txt$<li><b>Premier essai</b> : roulez$sec_txt$,
     $sec_txt$<li><b>Premier essai</b> : seulement si tous les contrôles à l'arrêt sont bons. Sinon, faites contrôler la voiture par un professionnel avant tout essai. Roulez$sec_txt$),
    ('81af049e-2b04-4db4-bb31-1df47b3ef0a1', 'S8', '95a53e94c16175b51530b1f33efc1f07', 'd688da2fc92b85c564ef29eb4086c770', 1,
     $sec_txt$<p>Roulez prudemment jusqu'à un atelier et faites lire les codes défaut. Si le voyant de frein rouge est allumé aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</p>$sec_txt$,
     $sec_txt$<p>Si le freinage est inhabituel, si la pédale est anormale ou si le voyant de frein rouge accompagne celui de l'ABS, arrêtez-vous en sécurité et ne repartez pas. Appelez une assistance. Avec le seul voyant ABS et un freinage normal, suivez la notice pour rejoindre prudemment un atelier si elle le permet. Faites-y lire les codes défaut.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_abs_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '412' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_abs_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_abs_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_abs_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '412' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_abs_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_abs_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '412';
  END LOOP;
END
$sec_capteur_abs_lecture_aveugle$;
