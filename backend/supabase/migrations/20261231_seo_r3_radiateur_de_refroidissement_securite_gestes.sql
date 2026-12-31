-- =============================================================================
-- Migration : Radiateur de refroidissement, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 470, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_radiateur_de_refroidissement_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_radiateur_de_refroidissement_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_radiateur_de_refroidissement_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_radiateur_de_refroidissement_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('372', 'S4_REPOSE', '9e9bb378b513e7c2a4f15ccb1512b964', '98f07a2d05077deb7eec7113507bbc57', 1,
     $sec_txt$<br>- Démarrez le moteur.<br>$sec_txt$,
     $sec_txt$<br>- Vérifiez que le bouchon du vase d'expansion est fermé, puis démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.<br>$sec_txt$),
    ('372', 'S4_REPOSE', '9e9bb378b513e7c2a4f15ccb1512b964', '98f07a2d05077deb7eec7113507bbc57', 2,
     $sec_txt$<br>- Ouvrir le bouchon du vase d'expansion après l'arrêt du <b>ventilateur de refroidissement</b> pour laisser échapper la pression.<br>- Contrôlez le niveau du liquide de refroidissement et le corrigez si nécessaire.<br>- Arrêtez le moteur et le laissez refroidir.<br>- Contrôlez le niveau de liquide de refroidissement.$sec_txt$,
     $sec_txt$<br>- Arrêtez le moteur et laissez-le refroidir complètement. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.<br>- Une fois le moteur froid, contrôlez le niveau du liquide de refroidissement et corrigez-le si nécessaire.$sec_txt$),
    ('372', 'S4_REPOSE', '9e9bb378b513e7c2a4f15ccb1512b964', '98f07a2d05077deb7eec7113507bbc57', 3,
     $sec_txt$contrôlez l'évacuation des bulles d'air du <b>circuit de refroidissement</b>.<br>- Contrôlez le niveau du liquide de refroidissement et le corrigez si nécessaire.<br>$sec_txt$,
     $sec_txt$surveillez la température, sans ouvrir le <b>circuit de refroidissement</b>.<br>$sec_txt$),
    ('372', 'S4_REPOSE', '9e9bb378b513e7c2a4f15ccb1512b964', '98f07a2d05077deb7eec7113507bbc57', 4,
     $sec_txt$<br>- Ouvrez la vis de purges.<br>$sec_txt$,
     $sec_txt$<br>- Travaillez moteur froid. La procédure de purge de votre véhicule passe avant les étapes ci-dessous.<br>- Ouvrez la vis de purge.<br>$sec_txt$),
    ('conseil-470-S5-1771439227758', 'S5', '25b94b735d436e630fd80cb100ea14d2', '3ba2d45182d521fe13f6f41799ea4609', 1,
     $sec_txt$Purger en ouvrant les vis de purge, remplir jusqu'au MAX du vase d'expansion, faire tourner le moteur jusqu'à ouverture du thermostat$sec_txt$,
     $sec_txt$Suivre la procédure de purge prévue pour le véhicule. Ne jamais ouvrir le bouchon ni une vis de purge moteur chaud : risque de brûlure grave$sec_txt$),
    ('conseil-470-S6', 'S6', '81069b5a2b22b1d56bf82345a19d2a47', '48848d6f8aa7d7b0719a47ddf5a04ed1', 1,
     $sec_txt$ouvrir les vis de purge, et laisser tourner le moteur jusqu'à la mise en route du ventilateur électrique (environ 95-100 °C). Répéter le niveau deux fois à froid pour éliminer toutes les bulles d'air résiduelles.$sec_txt$,
     $sec_txt$puis purger selon la procédure prévue pour le véhicule. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Si le moteur doit tourner, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Contrôlez ensuite le niveau deux fois, moteur froid.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_de_refroidissement_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '470' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_radiateur_de_refroidissement_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_radiateur_de_refroidissement_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_radiateur_de_refroidissement_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '470' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_radiateur_de_refroidissement_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_radiateur_de_refroidissement_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '470';
  END LOOP;
END
$sec_radiateur_de_refroidissement_securite_gestes$;
