-- =============================================================================
-- Migration : Vase d'expansion, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 397, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient passer sous une voiture moteur en marche, ouvrir le circuit moteur chaud,
--    chercher une fuite à la main moteur en marche, soutenir un moteur ou une boîte sans point prévu, ou défaire le calage.
-- RETOUR : 20261231_seo_r3_vase_d_expansion_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_vase_d_expansion_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_vase_d_expansion_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_vase_d_expansion_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('290', 'S4_REPOSE', '6758b17f19fd2462f3253707528a94c7', '2eb724f39c00da0df0d78051cf62c5f8', 1,
     $sec_txt$Sur la plupart des véhicules modernes, la purge se fait en laissant tourner le moteur avec le bouchon ouvert jusqu'à ce que le thermostat s'ouvre (le ventilateur se déclenche) et que toutes les bulles d'air s'échappent. Refermer le bouchon une fois la température de fonctionnement atteinte (environ 85-95°C).$sec_txt$,
     $sec_txt$Suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Attendez le refroidissement complet avant d'ouvrir le circuit et de compléter le niveau. Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('290', 'S4_REPOSE', '6758b17f19fd2462f3253707528a94c7', '2eb724f39c00da0df0d78051cf62c5f8', 2,
     $sec_txt$(8-10 Nm pour les colliers à vis,$sec_txt$,
     $sec_txt$(au couple donné par leur fabricant pour les colliers à vis,$sec_txt$),
    ('290', 'S4_REPOSE', '6758b17f19fd2462f3253707528a94c7', '2eb724f39c00da0df0d78051cf62c5f8', 3,
     $sec_txt$— Remplir le vase avec le liquide$sec_txt$,
     $sec_txt$— Moteur froid, remplir le vase avec le liquide$sec_txt$),
    ('290', 'S4_REPOSE', '6758b17f19fd2462f3253707528a94c7', '2eb724f39c00da0df0d78051cf62c5f8', 4,
     $sec_txt$Toute fuite de liquide, même minime, doit être corrigée immédiatement.$sec_txt$,
     $sec_txt$En cas de fuite, coupez immédiatement le moteur. Attendez le refroidissement complet avant toute intervention.$sec_txt$),
    ('conseil-397-S5-1771509193817', 'S5', 'aa7d883d47efc68a7878da6b785ad4ca', '06812f89f9719ffe9418f4ffd4003f36', 1,
     $sec_txt$Laisser tourner le moteur bouchon ouvert jusqu'à l'ouverture du thermostat (déclenchement ventilateur), puis refermer$sec_txt$,
     $sec_txt$Suivre la procédure de purge prévue pour le véhicule. Ne jamais ouvrir le bouchon ni une vis de purge moteur chaud : risque de brûlure grave$sec_txt$),
    ('conseil-397-S6', 'S6', 'cb6ed73588b3e2800066c062860c69ef', '75ebb59417382d97fca605fc3df30de6', 1,
     $sec_txt$<p>Le remplacement du vase d'expansion n$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement du vase d'expansion n$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vase_d_expansion_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '397' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_vase_d_expansion_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_vase_d_expansion_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_vase_d_expansion_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '397' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_vase_d_expansion_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_vase_d_expansion_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '397';
  END LOOP;
END
$sec_vase_d_expansion_securite_gestes$;
