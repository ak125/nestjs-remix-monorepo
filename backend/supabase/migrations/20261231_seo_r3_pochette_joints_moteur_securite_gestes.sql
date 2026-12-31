-- =============================================================================
-- Migration : Pochette joints moteur, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 560, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_pochette_joints_moteur_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pochette_joints_moteur_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pochette_joints_moteur_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pochette_joints_moteur_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-560-S4_DEPOSE', 'S4_DEPOSE', '1aa7d9b4ca0ab5bfef03403114cb9b70', '18434e09819e8088d2e2609de690a1cf', 1,
     $sec_txt$Après remplissage, purger le circuit en laissant tourner le moteur bouchon de remplissage ouvert jusqu'à stabilisation du niveau. Certains moteurs nécessitent une procédure de purge active (vis de purge au radiateur, en haut du boîtier thermostat).$sec_txt$,
     $sec_txt$Suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-560-S4_DEPOSE', 'S4_DEPOSE', '1aa7d9b4ca0ab5bfef03403114cb9b70', '18434e09819e8088d2e2609de690a1cf', 2,
     $sec_txt$Mettre en place les bacs de récupération adaptés.$sec_txt$,
     $sec_txt$Moteur complètement froid, mettre en place les bacs de récupération adaptés.$sec_txt$),
    ('conseil-560-S6', 'S6', 'ebd3fccd86fc972fa4dd3ad15fa814e3', '4dac88dadaa93771b6723711b5c1942b', 1,
     $sec_txt$Utiliser un détecteur de gaz de combustion (bloc de test chimique ou électronique) au-dessus du vase d'expansion moteur tournant : toute réaction positive$sec_txt$,
     $sec_txt$Confiez le test de gaz de combustion à un atelier équipé. N'ouvrez jamais le vase vous-même moteur chaud : le liquide brûle gravement. Toute réaction positive$sec_txt$),
    ('conseil-560-S6', 'S6', 'ebd3fccd86fc972fa4dd3ad15fa814e3', '4dac88dadaa93771b6723711b5c1942b', 2,
     $sec_txt$Lors du premier démarrage après réfection, rester présent$sec_txt$,
     $sec_txt$Mettre la voiture à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Lors du premier démarrage après réfection, rester présent$sec_txt$),
    ('conseil-560-S4_REPOSE', 'S4_REPOSE', 'ce4ff06a4f0fb556e1f0badb8f33daef', '4fbd2cc2119eff40bbf5e1248ae36a2d', 1,
     $sec_txt$<p>La repose d'une pochette de joints mo$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose d'une pochette de joints mo$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pochette_joints_moteur_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '560' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pochette_joints_moteur_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pochette_joints_moteur_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pochette_joints_moteur_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '560' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pochette_joints_moteur_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pochette_joints_moteur_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '560';
  END LOOP;
END
$sec_pochette_joints_moteur_securite_gestes$;
