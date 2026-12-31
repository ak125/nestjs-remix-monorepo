-- =============================================================================
-- Migration : Durite de refroidissement, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 475, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_durite_de_refroidissement_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_durite_de_refroidissement_securite_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_durite_de_refroidissement_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_durite_de_refroidissement_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('383', 'S4_REPOSE', 'dd94e7a99e278dc2189f4183a1645df9', 'dcba36816b2db342d5ba970995d22634', 1,
     $sec_txt$Purgez le circuit en ouvrant le ou les bouchons de purge prévus (sur le boîtier de thermostat ou le radiateur). Laissez tourner le moteur jusqu'à montée en température et fermeture du thermostat.$sec_txt$,
     $sec_txt$Suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('383', 'S4_REPOSE', 'dd94e7a99e278dc2189f4183a1645df9', 'dcba36816b2db342d5ba970995d22634', 2,
     $sec_txt$Serrez progressivement jusqu'à immobilisation sans écraser le caoutchouc.$sec_txt$,
     $sec_txt$Pour un collier à vis, utilisez l'outil adapté et respectez le couple du fabricant.$sec_txt$),
    ('383', 'S4_REPOSE', 'dd94e7a99e278dc2189f4183a1645df9', 'dcba36816b2db342d5ba970995d22634', 3,
     $sec_txt$Resserrez les colliers à froid si une légère suintance est visible.$sec_txt$,
     $sec_txt$En cas de suintement, arrêtez le moteur et laissez refroidir complètement avant de contrôler le raccord. N'ajoutez pas de serrage au-delà du couple prescrit.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 1,
     $sec_txt$Démarrer le moteur et laisser tourner avec le chauffage à fond et le capot ouvert jusqu'à disparition des bulles d'air dans le vase d'expansion.$sec_txt$,
     $sec_txt$Refermez le circuit, puis suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 2,
     $sec_txt$Effectuer un second cycle de purge à moteur chaud jusqu'à disparition complète des bruits.$sec_txt$,
     $sec_txt$Laisser refroidir complètement le moteur, puis reprendre la procédure de purge prévue pour le véhicule.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 3,
     $sec_txt$Resserrer d'un quart de tour si un suintement apparaît.$sec_txt$,
     $sec_txt$Regardez sans toucher. En cas de suintement, arrêtez le moteur et laissez refroidir complètement avant de contrôler le raccord. N'ajoutez pas de serrage au-delà du couple prescrit.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 4,
     $sec_txt$après la pose, ouvrir le bouchon de purge$sec_txt$,
     $sec_txt$après la pose, moteur froid, ouvrir le bouchon de purge$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 5,
     $sec_txt$le couple de serrage est généralement de 2 à 3 Nm.$sec_txt$,
     $sec_txt$suivez le couple donné par le fabricant du collier.$sec_txt$),
    ('conseil-475-S6-20260301', 'S6', '022fde1ca0ed12acefb5225e13685d3e', '90379fcce67a8e0e0247ccb6a5a78d1b', 6,
     $sec_txt$Utiliser un tournevis dynamométrique ou serrer jusqu'à résistance franche sans forcer.$sec_txt$,
     $sec_txt$Pour un collier à vis, utilisez l'outil adapté et respectez le couple du fabricant.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_durite_de_refroidissement_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '475' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_durite_de_refroidissement_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_durite_de_refroidissement_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_durite_de_refroidissement_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '475' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_durite_de_refroidissement_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_durite_de_refroidissement_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '475';
  END LOOP;
END
$sec_durite_de_refroidissement_securite_gestes$;
