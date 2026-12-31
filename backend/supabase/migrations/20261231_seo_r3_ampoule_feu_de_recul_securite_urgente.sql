-- =============================================================================
-- Migration : Ampoule feu de recul, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 114, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_ampoule_feu_de_recul_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_ampoule_feu_de_recul_securite_urgente$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_ampoule_feu_de_recul_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_ampoule_feu_de_recul_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-114-S4_DEPOSE', 'S4_DEPOSE', '524457d312bc9e5f2ba07f5fdc7dd115', 'c2ad630af1e74c80f36f50dfa6db0cfe', 1,
     $sec_txt$<p>Le remplacement d'une ampoule feu de $sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement d'une ampoule feu de $sec_txt$),
    ('conseil-114-S4_DEPOSE', 'S4_DEPOSE', '524457d312bc9e5f2ba07f5fdc7dd115', 'c2ad630af1e74c80f36f50dfa6db0cfe', 2,
     $sec_txt$<strong>Couper le contact et engager la marche arrière :</strong> éteignez complètement le véhicule.$sec_txt$,
     $sec_txt$<strong>Couper le contact et immobiliser la voiture :</strong> éteignez complètement le véhicule et serrez le frein de stationnement.$sec_txt$),
    ('conseil-114-S4_DEPOSE', 'S4_DEPOSE', '524457d312bc9e5f2ba07f5fdc7dd115', 'c2ad630af1e74c80f36f50dfa6db0cfe', 3,
     $sec_txt$démarrez le véhicule, engagez la marche arrière et vérifiez que le feu de recul s'allume correctement des deux côtés si le véhicule en est équipé.$sec_txt$,
     $sec_txt$immobilisez la voiture au sol, frein de stationnement serré, pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Vérifiez le feu par réflexion ou faites-le contrôler en atelier. Ne quittez pas le poste de conduite avec une vitesse engagée.$sec_txt$),
    ('conseil-114-S4_REPOSE', 'S4_REPOSE', '8cea268f897f04a1c0f165ce2026db55', '34e747bf3cba0e12c3a7e8e42c6d3328', 1,
     $sec_txt$<p>La repose d'une ampoule feu de recul $sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>La repose d'une ampoule feu de recul $sec_txt$),
    ('conseil-114-S4_REPOSE', 'S4_REPOSE', '8cea268f897f04a1c0f165ce2026db55', '34e747bf3cba0e12c3a7e8e42c6d3328', 2,
     $sec_txt$Démarrez le véhicule, engagez la marche arrière et vérifiez depuis l'arrière que le feu de recul s'allume.$sec_txt$,
     $sec_txt$Immobilisez la voiture au sol, frein de stationnement serré, pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Vérifiez le feu par réflexion ou faites-le contrôler en atelier. Ne quittez pas le poste de conduite avec une vitesse engagée.$sec_txt$),
    ('conseil-114-S6', 'S6', '7834f6212e5bcd92f7a95885945d1adf', 'be1a89bc3eeee283b8b79e679f28d8cf', 1,
     $sec_txt$<p>Après le remplacement de l'ampoule fe$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement de l'ampoule fe$sec_txt$),
    ('conseil-114-S6', 'S6', '7834f6212e5bcd92f7a95885945d1adf', 'be1a89bc3eeee283b8b79e679f28d8cf', 2,
     $sec_txt$démarrez le véhicule, engagez la marche arrière et vérifiez que le ou les feux de recul s'allument immédiatement, avec une lumière blanche stable et intense.$sec_txt$,
     $sec_txt$immobilisez la voiture au sol, frein de stationnement serré, pied sur le frein. Ne sélectionnez la marche arrière qu'à l'arrêt complet, sans personne devant ou derrière. Le ou les feux de recul doivent s'allumer aussitôt, avec une lumière blanche stable.$sec_txt$),
    ('conseil-114-S6', 'S6', '7834f6212e5bcd92f7a95885945d1adf', 'be1a89bc3eeee283b8b79e679f28d8cf', 3,
     $sec_txt$demandez à un tiers de se positionner derrière le véhicule pendant que vous engagez la marche arrière, pour confirmer que le feu est bien visible et actif.$sec_txt$,
     $sec_txt$ne placez jamais quelqu'un derrière la voiture pour ce contrôle. Vérifiez le feu par réflexion ou faites-le contrôler en atelier. Ne quittez pas le poste de conduite avec une vitesse engagée.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ampoule_feu_de_recul_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '114' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_ampoule_feu_de_recul_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_ampoule_feu_de_recul_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_ampoule_feu_de_recul_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '114' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_ampoule_feu_de_recul_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_ampoule_feu_de_recul_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '114';
  END LOOP;
END
$sec_ampoule_feu_de_recul_securite_urgente$;
