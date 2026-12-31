-- =============================================================================
-- Migration : Cardan, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 13, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_cardan_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cardan_reprise_groupe_8$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cardan_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cardan_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('49', 'S4_DEPOSE', '0266a96acd1f187406b5b6048e9b2213', '4956b4fdeeb56528a7503d3c41862a47', 1,
     $sec_txt$- Levez et calez le véhicule.<br>$sec_txt$,
     $sec_txt$- Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>$sec_txt$),
    ('49', 'S4_DEPOSE', '0266a96acd1f187406b5b6048e9b2213', '4956b4fdeeb56528a7503d3c41862a47', 2,
     $sec_txt$- Désaccoupler le <b><a href="/pieces/bras-de-suspension-273.html">bras de suspension</a></b>, si nécessaire.<br>$sec_txt$,
     $sec_txt$- Selon le montage, le bras de suspension peut rester sous tension même roue levée. Avant de desserrer une fixation du bras, faites identifier et maîtriser ces efforts avec la méthode et l'outillage du constructeur. Sans cette garantie, ne désaccouplez rien et confiez le véhicule à un atelier.<br>- Désaccoupler le <b><a href="/pieces/bras-de-suspension-273.html">bras de suspension</a></b>, si nécessaire.<br>$sec_txt$),
    ('50', 'S4_REPOSE', '7129305f58f1ffacbe15fb1b155462cf', 'ad5aa7a56d91209874770e6d3df75b4a', 1,
     $sec_txt$- Resserrez les vis de fixation et l'écrou du <b>cardan</b>.<br>- Remettre la goupille de l'écrou du <b>cardan</b>.$sec_txt$,
     $sec_txt$- Serrez les vis de fixation du <b>cardan</b> au couple donné par le constructeur.<br>- Montez une vis ou un écrou de moyeu neuf, selon le montage de votre véhicule, et serrez au couple et selon la méthode du constructeur. Si l'écrou se bloque avec une goupille, mettez une goupille neuve.$sec_txt$),
    ('50', 'S4_REPOSE', '7129305f58f1ffacbe15fb1b155462cf', 'ad5aa7a56d91209874770e6d3df75b4a', 2,
     $sec_txt$- Faire un essai routier pour contrôler le bonfonctionnement du <b>cardan</b>.$sec_txt$,
     $sec_txt$- Avant de rouler, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas.<br>- Faites contrôler la fixation du moyeu, son verrouillage et le montage du cardan selon la procédure du constructeur pour la vis ou l'écrou de votre véhicule. Faites vérifier le niveau de boîte, l'absence de fuite, le freinage et l'ABS avant tout déplacement. En cas de doute, de bruit ou de vibration, ne roulez pas.$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'f5ffcfc453f52f0ec9161344c8101415', '61ae0c780f7a742b720d426353686751', 1,
     $sec_txt$<h4>Contrôles statiques (véhicule au sol)</h4>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h4>Contrôles statiques (véhicule au sol)</h4>$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'f5ffcfc453f52f0ec9161344c8101415', '61ae0c780f7a742b720d426353686751', 2,
     $sec_txt$Vérifier le serrage de l'écrou de moyeu au couple constructeur (175-280 Nm selon modèle)$sec_txt$,
     $sec_txt$Vérifier le serrage de la vis ou de l'écrou de moyeu au couple donné par le constructeur$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'f5ffcfc453f52f0ec9161344c8101415', '61ae0c780f7a742b720d426353686751', 3,
     $sec_txt$<li>Contrôler que le cardan est correctement clipsé dans la boîte (tirer fermement : il ne doit pas sortir)</li>$sec_txt$,
     $sec_txt$<li>Faites vérifier en atelier la retenue du cardan côté boîte selon la procédure du constructeur. Ne vous glissez pas sous la voiture pour tirer sur le cardan.</li>$sec_txt$),
    ('c6dbb6a4-a627-4b23-b228-d9d1c9ab6683', 'S6', 'f5ffcfc453f52f0ec9161344c8101415', '61ae0c780f7a742b720d426353686751', 4,
     $sec_txt$<h4>Test routier progressif</h4><ul><li>Rouler à 20 km/h en braquant à fond : aucun claquement (signe de joint homocinétique défectueux)</li><li>Accélérer franchement en 1ère et 2nde : pas d'à-coup ni de vibration dans le plancher</li><li>Rouler à 90 km/h en ligne droite : absence de vibration périodique (cardan mal équilibré ou cannelures mal engagées)</li><li>Freiner fermement : vérifier que l'ABS fonctionne correctement</li></ul>$sec_txt$,
     $sec_txt$<h4>Avant de rouler</h4><p>Faites contrôler la fixation du moyeu, son verrouillage et le montage du cardan selon la procédure du constructeur pour la vis ou l'écrou de votre véhicule. Faites vérifier le niveau de boîte, l'absence de fuite, le freinage et l'ABS avant tout déplacement. En cas de doute, de bruit ou de vibration, ne roulez pas. Ne cherchez pas à déclencher l'ABS sur la route.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '13' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cardan_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cardan_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cardan_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '13' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cardan_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cardan_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '13';
  END LOOP;
END
$sec_cardan_reprise_groupe_8$;
