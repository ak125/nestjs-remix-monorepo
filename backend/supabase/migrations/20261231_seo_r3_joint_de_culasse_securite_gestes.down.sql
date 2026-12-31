-- =============================================================================
-- Retour de 20261231_seo_r3_joint_de_culasse_securite_gestes.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 318, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_de_culasse_securite_gestes_r$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_de_culasse_securite_gestes_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_de_culasse_securite_gestes_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('272', 'S4_DEPOSE', '9226710a3dab4b866f0c022c28032f4a', '4d1801e7ff5b9319c1ac2089d4f11f0e', 1,
     $sec_txt$<br>- Moteur complètement froid, videz le liquide de refroidissement du moteur.$sec_txt$,
     $sec_txt$<br>- Vider le liquide de refroidissement du moteur.$sec_txt$),
    ('272', 'S4_DEPOSE', '9226710a3dab4b866f0c022c28032f4a', '4d1801e7ff5b9319c1ac2089d4f11f0e', 2,
     $sec_txt$<br>- Levez le véhicule et posez-le sur des chandelles, aux points prévus par le constructeur.<br>$sec_txt$,
     $sec_txt$<br>- Levez le véhicule.<br>$sec_txt$),
    ('272', 'S4_DEPOSE', '9226710a3dab4b866f0c022c28032f4a', '4d1801e7ff5b9319c1ac2089d4f11f0e', 3,
     $sec_txt$<br>- Faites soutenir le moteur avec les outils et aux points prévus par le constructeur, avant de démonter un support. N'appuyez jamais un cric au hasard sous le carter. Sans procédure adaptée, confiez l'intervention à un atelier.<br>$sec_txt$,
     $sec_txt$<br>- Soutenir le moteur à l'aide d'un cric d'atelier.<br>$sec_txt$),
    ('273', 'S4_REPOSE', '35a29a65283c76d19f225c0eaeb64170', 'd01a276b659f5ccf012818abe8e11411', 1,
     $sec_txt$<li>Faites remonter et serrer le support moteur selon la procédure du constructeur avant de retirer le dispositif de soutien. Faites rétablir et contrôler tous les raccordements, notamment l'étanchéité du circuit de carburant. Ne démarrez pas si un contrôle manque ou si une fuite est suspectée.</li>
<li>Remplissez le <b>circuit de refroidissement</b>$sec_txt$,
     $sec_txt$<li>Remplissez le <b>circuit de refroidissement</b>$sec_txt$),
    ('273', 'S4_REPOSE', '35a29a65283c76d19f225c0eaeb64170', 'd01a276b659f5ccf012818abe8e11411', 2,
     $sec_txt$<li>Démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Surveillez le niveau à travers le vase, bouchon fermé. Laissez le moteur atteindre la$sec_txt$,
     $sec_txt$<li>Démarrez le moteur et laissez-le atteindre la$sec_txt$),
    ('273', 'S4_REPOSE', '35a29a65283c76d19f225c0eaeb64170', 'd01a276b659f5ccf012818abe8e11411', 3,
     $sec_txt$puis purgez l'air. Suivez la procédure de purge prévue pour votre véhicule dans la revue technique : elle change d'un modèle à l'autre. N'ouvrez jamais le bouchon ni une vis de purge quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.$sec_txt$,
     $sec_txt$puis effectuez la mise à l'air (purge d'air) via les vis de purge en amenant le moteur progressivement en température. Surveillez en permanence le niveau dans le vase d'expansion.$sec_txt$),
    ('conseil-318-S5-1771439219445', 'S5', 'cce9163310bd01a4c8d5dd7201cdde87', '31cd1f5b0c2d46d61c2528695c7f3893', 1,
     $sec_txt$Faire faire en atelier un test au réactif CO2 au vase d'expansion$sec_txt$,
     $sec_txt$Effectuer un test au réactif CO2 dans le vase d'expansion$sec_txt$),
    ('conseil-318-S5-1771439219445', 'S5', 'cce9163310bd01a4c8d5dd7201cdde87', '31cd1f5b0c2d46d61c2528695c7f3893', 2,
     $sec_txt$Remplir le circuit avec le liquide préconisé (OAT/HOAT selon constructeur), puis suivre la procédure de purge prévue pour le véhicule. Ne jamais ouvrir le bouchon ni une vis de purge moteur chaud : risque de brûlure grave$sec_txt$,
     $sec_txt$Ouvrir les vis de purge, remplir le circuit avec le liquide préconisé (OAT/HOAT selon constructeur) et faire monter le moteur progressivement en température jusqu'à disparition de l'air$sec_txt$),
    ('conseil-318-S6', 'S6', 'ceb81f7e3dbb9fdcfe2f340c3a1063d4', '925e09fe52e5f313ac90ae5b5841c8e9', 1,
     $sec_txt$après 15 minutes de fonctionnement, arrêter le moteur et le laisser refroidir, puis vérifier la couleur$sec_txt$,
     $sec_txt$après 15 minutes de fonctionnement, vérifier la couleur$sec_txt$),
    ('conseil-318-S6', 'S6', 'ceb81f7e3dbb9fdcfe2f340c3a1063d4', '925e09fe52e5f313ac90ae5b5841c8e9', 2,
     $sec_txt$Moteur froid, purger l'air du circuit selon la procédure prévue pour le véhicule.$sec_txt$,
     $sec_txt$Purger l'air du circuit en ouvrant les purgeurs si présents.$sec_txt$),
    ('conseil-318-S6', 'S6', 'ceb81f7e3dbb9fdcfe2f340c3a1063d4', '925e09fe52e5f313ac90ae5b5841c8e9', 3,
     $sec_txt$bouchon fermé, regarder à travers le vase d'expansion s'il est transparent. N'ouvrez jamais le vase moteur chaud : le liquide et la vapeur brûlent gravement. En cas de doute, faites faire un test de gaz de combustion en atelier.$sec_txt$,
     $sec_txt$observer le vase d'expansion ouvert.$sec_txt$),
    ('conseil-318-S6', 'S6', 'ceb81f7e3dbb9fdcfe2f340c3a1063d4', '925e09fe52e5f313ac90ae5b5841c8e9', 4,
     $sec_txt$démarrer le moteur à l'extérieur, loin des portes et des fenêtres, et surveiller en continu la température du liquide de refroidissement. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$,
     $sec_txt$démarrer le moteur et surveiller en continu la température du liquide de refroidissement.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_culasse_securite_gestes_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '318' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_de_culasse_securite_gestes_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_de_culasse_securite_gestes_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_de_culasse_securite_gestes_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '318' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_de_culasse_securite_gestes_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_de_culasse_securite_gestes_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '318';
  END LOOP;
END
$sec_joint_de_culasse_securite_gestes_r$;
