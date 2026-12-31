-- =============================================================================
-- Migration : Répartiteur de frein, page conseils R3, freinage, levage, liquide sous pression, gaz
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 73, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Gestes dangereux relevés par l'audit QD du 31 décembre 2026 et relus en base.
-- RETOUR : 20261231_seo_r3_repartiteur_de_frein_securite_audit_32_v2.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_repartiteur_de_frein_securite_audit_32_v2$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_repartiteur_de_frein_securite_audit_32_v2 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_repartiteur_de_frein_securite_audit_32_v2 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('91', 'S4_DEPOSE', '5390ebf0df4bf7371a41d1aef29c6a1c', 'aad9eb540461a0e43f017d1c69467bb2', 1,
     $sec_txt$Lever le véhicule avec un cric, poser les chandelles sur les points de support prévus. Ne jamais travailler sous un véhicule maintenu uniquement par un cric hydraulique.$sec_txt$,
     $sec_txt$Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez la voiture aux points de levage prévus par le constructeur et posez-la sur des chandelles adaptées, placées aux points d'appui prescrits. Ne travaillez jamais dessous si elle tient avec le cric seul. Évitez tout contact du liquide de frein avec la peau et les yeux.$sec_txt$),
    ('91', 'S4_DEPOSE', '5390ebf0df4bf7371a41d1aef29c6a1c', 'aad9eb540461a0e43f017d1c69467bb2', 2,
     $sec_txt$avec du ruban d'électricien ou des bouchons plastique$sec_txt$,
     $sec_txt$avec des bouchons propres adaptés aux raccords$sec_txt$),
    ('91', 'S4_DEPOSE', '5390ebf0df4bf7371a41d1aef29c6a1c', 'aad9eb540461a0e43f017d1c69467bb2', 3,
     $sec_txt$Utiliser exclusivement une clé à tuyauter$sec_txt$,
     $sec_txt$Avant toute ouverture du circuit, faites mettre le système de freinage en sécurité et hors pression par un professionnel selon la procédure du constructeur. Utiliser exclusivement une clé à tuyauter$sec_txt$),
    ('92', 'S4_REPOSE', '663fa6001e900d7d50ba386b6a85a5f6', '4d992f0a029c5b1474134a4ec0ed0197', 1,
     $sec_txt$Remplissez le circuit de frein avec du <b>liquide DOT 4</b> neuf et purgez intégralement la ligne arrière passant par le répartiteur jusqu'à l'absence totale de bulles d'air au purgeur de chaque roue arrière.$sec_txt$,
     $sec_txt$Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule, avec du liquide de frein neuf du type demandé par le constructeur. Le bocal doit toujours contenir du liquide neuf pendant la purge.$sec_txt$),
    ('92', 'S4_REPOSE', '663fa6001e900d7d50ba386b6a85a5f6', '4d992f0a029c5b1474134a4ec0ed0197', 2,
     $sec_txt$Effectuez un test de freinage progressif à basse vitesse (20 km/h) sur sol sec pour vérifier l'absence de blocage prématuré des roues arrière.$sec_txt$,
     $sec_txt$Ne faites pas d'essai de freinage vous-même. Faites contrôler le freinage par un professionnel selon la procédure du constructeur avant de reprendre la route.$sec_txt$),
    ('fa6ef768-0844-4993-a70b-633d1326c2bb', 'S5', 'c7a59d69dcdf843bf7cb6f652cd50b23', '9c2fb21286eac969bb9a53ca32f845af', 1,
     $sec_txt$Purger les quatre roues dans l'ordre prescrit par le constructeur (généralement roue la plus éloignée en premier) jusqu'à obtenir un jet de liquide continu sans bulle$sec_txt$,
     $sec_txt$Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule.$sec_txt$),
    ('fa6ef768-0844-4993-a70b-633d1326c2bb', 'S5', 'c7a59d69dcdf843bf7cb6f652cd50b23', '9c2fb21286eac969bb9a53ca32f845af', 2,
     $sec_txt$Palper les flexibles sous pression et inspecter l'état extérieur.$sec_txt$,
     $sec_txt$Ne palpez jamais un flexible sous pression et ne cherchez pas une fuite avec la main. Faites contrôler les flexibles en atelier.$sec_txt$),
    ('fa6ef768-0844-4993-a70b-633d1326c2bb', 'S5', 'c7a59d69dcdf843bf7cb6f652cd50b23', '9c2fb21286eac969bb9a53ca32f845af', 3,
     $sec_txt$Vider et remplacer le liquide de frein lors de toute intervention sur le circuit hydraulique. Utiliser un liquide conforme à la norme DOT recommandée par le constructeur (DOT 4 ou DOT 5.1 selon le véhicule)$sec_txt$,
     $sec_txt$Faites remplacer le liquide et purger le circuit selon la procédure du constructeur, avec le liquide neuf prescrit pour le véhicule. Ne laissez pas le bocal se vider pendant la purge.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_securite_audit_32_v2) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_repartiteur_de_frein_securite_audit_32_v2 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_audit_32_v2 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_securite_audit_32_v2 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_repartiteur_de_frein_securite_audit_32_v2 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_audit_32_v2 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '73' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_audit_32_v2 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_repartiteur_de_frein_securite_audit_32_v2$;
