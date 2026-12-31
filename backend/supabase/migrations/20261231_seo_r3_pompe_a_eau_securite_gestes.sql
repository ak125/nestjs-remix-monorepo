-- =============================================================================
-- Migration : Pompe à eau, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1260, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_pompe_a_eau_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_a_eau_securite_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_a_eau_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_a_eau_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1260-S6', 'S6', '3ed1ddc705ca379bfaa5927489d047e7', '8f82012332982b6f16d47d29c0fb2464', 1,
     $sec_txt$après remplissage du vase d'expansion, démarrer le moteur avec le bouchon de purge ouvert (si présent) ou le couvercle du vase légèrement desserré. Laisser le moteur tourner jusqu'à ouverture du thermostat (70 à 85 °C selon véhicule) et compléter le niveau en éliminant toutes les poches d'air.$sec_txt$,
     $sec_txt$suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Attendez le refroidissement complet avant d'ouvrir le circuit et de compléter le niveau. Si le moteur doit tourner, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-1260-S6', 'S6', '3ed1ddc705ca379bfaa5927489d047e7', '8f82012332982b6f16d47d29c0fb2464', 2,
     $sec_txt$à température de fonctionnement stabilisée, inspecter la bride de la pompe sous tous les angles avec une lampe.$sec_txt$,
     $sec_txt$une fois la température de fonctionnement atteinte, couper le moteur, puis inspecter la bride de la pompe avec une lampe, sans toucher les pièces chaudes.$sec_txt$),
    ('conseil-1260-S6', 'S6', '3ed1ddc705ca379bfaa5927489d047e7', '8f82012332982b6f16d47d29c0fb2464', 3,
     $sec_txt$(couple standard : 8 à 12 N·m sur la plupart des moteurs)$sec_txt$,
     $sec_txt$(le couple est donné par la notice de la pompe et du véhicule)$sec_txt$),
    ('566', 'S4_REPOSE', '6c5a892f353b1a2c1ec71de63722c150', '9245dd8145f758fa1bddd7cf7898653e', 1,
     $sec_txt$<br>- Démarrez le moteur.<br>$sec_txt$,
     $sec_txt$<br>- Vérifiez que le bouchon du vase d'expansion est fermé, puis démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.<br>$sec_txt$),
    ('566', 'S4_REPOSE', '6c5a892f353b1a2c1ec71de63722c150', '9245dd8145f758fa1bddd7cf7898653e', 2,
     $sec_txt$<br>- Laissez refroidir le moteur.<br>$sec_txt$,
     $sec_txt$<br>- Laissez refroidir complètement le moteur. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.<br>$sec_txt$),
    ('566', 'S4_REPOSE', '6c5a892f353b1a2c1ec71de63722c150', '9245dd8145f758fa1bddd7cf7898653e', 3,
     $sec_txt$<br>- Desserrez la vis de purge du$sec_txt$,
     $sec_txt$<br>- Moteur froid, desserrez la vis de purge du$sec_txt$),
    ('566', 'S4_REPOSE', '6c5a892f353b1a2c1ec71de63722c150', '9245dd8145f758fa1bddd7cf7898653e', 4,
     $sec_txt$Graissez la nouvelle <b>pompe à eau</b>.$sec_txt$,
     $sec_txt$Respectez les consignes de montage, de lubrification et de serrage de la notice de cette pompe et du véhicule.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_eau_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1260' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_a_eau_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_a_eau_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_a_eau_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1260' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_a_eau_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_a_eau_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1260';
  END LOOP;
END
$sec_pompe_a_eau_securite_gestes$;
