-- =============================================================================
-- Migration : Bride de liquide de refroidissement, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3219, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_bride_de_liquide_de_refroidissement_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bride_de_liquide_de_refroidissement_securite_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bride_de_liquide_de_refroidissement_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bride_de_liquide_de_refroidissement_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3219-S4_REPOSE', 'S4_REPOSE', 'a1a90d86957383caaa06c83f9e56b754', 'a320a663a1156b5dc6c2dfae1e5a039f', 1,
     $sec_txt$ouvrir la vis de purge si présente sur le thermostat ou le radiateur. Démarrer le moteur et laisser tourner au ralenti jusqu'à déclenchement du thermostat (aiguille de température qui monte puis se stabilise). Agiter doucement les durites pour faire remonter les bulles. Compléter le niveau si nécessaire.$sec_txt$,
     $sec_txt$suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement. Attendez le refroidissement complet avant d'ouvrir le circuit et de compléter le niveau. Si le moteur doit tourner pendant la purge, travaillez à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-3219-S4_REPOSE', 'S4_REPOSE', 'a1a90d86957383caaa06c83f9e56b754', 'a320a663a1156b5dc6c2dfae1e5a039f', 2,
     $sec_txt$les colliers à vis à 2-3 Nm.$sec_txt$,
     $sec_txt$les colliers à vis au couple donné par leur fabricant.$sec_txt$),
    ('conseil-3219-S4_REPOSE', 'S4_REPOSE', 'a1a90d86957383caaa06c83f9e56b754', 'a320a663a1156b5dc6c2dfae1e5a039f', 3,
     $sec_txt$</strong> : verser le liquide$sec_txt$,
     $sec_txt$</strong> : moteur froid, verser le liquide$sec_txt$),
    ('conseil-3219-S4_REPOSE', 'S4_REPOSE', 'a1a90d86957383caaa06c83f9e56b754', 'a320a663a1156b5dc6c2dfae1e5a039f', 4,
     $sec_txt$inspecter visuellement le pourtour de la bride après la purge.$sec_txt$,
     $sec_txt$coupez le moteur avant d'inspecter la bride, sans toucher aux pièces chaudes. Inspecter visuellement son pourtour après la purge.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bride_de_liquide_de_refroidissement_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3219' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bride_de_liquide_de_refroidissement_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bride_de_liquide_de_refroidissement_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bride_de_liquide_de_refroidissement_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3219' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bride_de_liquide_de_refroidissement_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bride_de_liquide_de_refroidissement_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3219';
  END LOOP;
END
$sec_bride_de_liquide_de_refroidissement_securite_gestes$;
