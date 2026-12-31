-- =============================================================================
-- Migration : Compresseur de climatisation, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 447, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_compresseur_de_climatisation_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_compresseur_de_climatisation_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_compresseur_de_climatisation_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_compresseur_de_climatisation_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('334', 'S4_REPOSE', '2c76e9ad45b9b464b3ae32ee1046759e', '468a19fed886157bb6d9aa9908f0c3e4', 1,
     $sec_txt$Ouvrez les valves de service basse et haute pression. Faites réaliser par un professionnel agréé la mise sous vide$sec_txt$,
     $sec_txt$N'ouvrez pas vous-même les valves de service : le fluide est sous pression et peut geler la peau et les yeux. Faites réaliser par un professionnel agréé la mise sous vide$sec_txt$),
    ('334', 'S4_REPOSE', '2c76e9ad45b9b464b3ae32ee1046759e', '468a19fed886157bb6d9aa9908f0c3e4', 2,
     $sec_txt$Contrôlez la pression du circuit en basse et haute pression avec les manomètres de station (valeurs constructeur à température ambiante stable). Vérifiez l'absence de fuite$sec_txt$,
     $sec_txt$Faites contrôler par ce professionnel la pression du circuit en basse et haute pression avec les manomètres de station (valeurs constructeur à température ambiante stable), ainsi que l'absence de fuite$sec_txt$),
    ('334', 'S4_REPOSE', '2c76e9ad45b9b464b3ae32ee1046759e', '468a19fed886157bb6d9aa9908f0c3e4', 3,
     $sec_txt$<li>Enclenchez la climatisation et contrôlez$sec_txt$,
     $sec_txt$<li>Avant de démarrer, sortez la voiture, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Enclenchez la climatisation et contrôlez$sec_txt$),
    ('conseil-447-S6-20260301', 'S6', '14267cd342b938b850b618d82c4e1c45', 'f690358a6ee51333ac3fa1cf08e0cb45', 1,
     $sec_txt$</strong> : enclencher la climatisation et observer le plateau d'entraînement.$sec_txt$,
     $sec_txt$</strong> : faites tourner le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Enclencher la climatisation et écouter depuis le côté. Gardez les mains, les cheveux et les vêtements loin de la courroie, des poulies et du ventilateur.$sec_txt$),
    ('conseil-447-S6-20260301', 'S6', '14267cd342b938b850b618d82c4e1c45', 'f690358a6ee51333ac3fa1cf08e0cb45', 2,
     $sec_txt$ sans claquement sec ni patinage visible.$sec_txt$,
     $sec_txt$ sans claquement sec.$sec_txt$),
    ('conseil-447-S6-20260301', 'S6', '14267cd342b938b850b618d82c4e1c45', 'f690358a6ee51333ac3fa1cf08e0cb45', 3,
     $sec_txt$#LinkGamme_10#</strong> : une courroie$sec_txt$,
     $sec_txt$#LinkGamme_10#</strong> : faites ce contrôle moteur arrêté et clé retirée. Une courroie$sec_txt$),
    ('conseil-447-S6-20260301', 'S6', '14267cd342b938b850b618d82c4e1c45', 'f690358a6ee51333ac3fa1cf08e0cb45', 4,
     $sec_txt$<p>Après la pose d'un compresseur$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose d'un compresseur$sec_txt$),
    ('conseil-447-S6-20260301', 'S6', '14267cd342b938b850b618d82c4e1c45', 'f690358a6ee51333ac3fa1cf08e0cb45', 5,
     $sec_txt$<li><strong>Vérifier l'absence de fuite aux raccords</strong> : utiliser un détecteur de gaz réfrigérant électronique ou des lunettes UV avec traceur fluorescent. Contrôler chaque raccord du compresseur — entrée basse pression, sortie haute pression, et zone d'embrayage.</li>
<li><strong>Contrôler les pressions du circuit après recharge</strong> : côté basse pression entre 1,5 et 2,5 bar au ralenti, côté haute pression entre 14 et 20 bar selon la température extérieure. Se référer aux préconisations constructeur pour les valeurs précises du véhicule.</li>
$sec_txt$,
     $sec_txt$<li><strong>Étanchéité et pressions</strong> : confiez le contrôle de l'étanchéité et des pressions à un professionnel habilité. Ne raccordez pas de manomètre et n'ouvrez pas le circuit vous-même.</li>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_compresseur_de_climatisation_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '447' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_compresseur_de_climatisation_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_compresseur_de_climatisation_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_compresseur_de_climatisation_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '447' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_compresseur_de_climatisation_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_compresseur_de_climatisation_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '447';
  END LOOP;
END
$sec_compresseur_de_climatisation_lecture_entiere$;
