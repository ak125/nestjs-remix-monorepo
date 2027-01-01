-- =============================================================================
-- Migration : Bobine d'allumage, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 689, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages de même nature que ceux relevés par Codex le 1er janvier 2027 dans les nouveaux textes.
-- RETOUR : 20270101_seo_r3_bobine_allumage_danger_en_ligne.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bobine_allumage_danger_en_ligne$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bobine_allumage_danger_en_ligne (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bobine_allumage_danger_en_ligne (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-689-S6-20260301', 'S6', '6a09ab1e1cf22e7de8c479742a4d41e1', 'be89d2a1fad7b9aefb93c5987dda26de', 1,
     $sec_txt$Les gaz d'échappement peuvent tuer.<br>- Démarrer le moteur et vérifier l'absence de raté d'allumage (ralenti stable)<br>$sec_txt$,
     $sec_txt$Les gaz d'échappement peuvent tuer.<br>- Ne prenez pas la route pour reproduire un raté. Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner le véhicule. En cas de fuite de carburant suspectée, ne redémarrez pas.<br>- Ne démarrez que dehors, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte. En cas de fuite de carburant suspectée, de ratés, de perte de puissance ou de voyant moteur clignotant, ne redémarrez pas et faites dépanner la voiture. Sinon, démarrez le moteur et vérifiez que le ralenti est stable.<br>$sec_txt$),
    ('conseil-689-S6-20260301', 'S6', '6a09ab1e1cf22e7de8c479742a4d41e1', 'be89d2a1fad7b9aefb93c5987dda26de', 2,
     $sec_txt$couper le contact et faire contrôler l'allumage<br>- Faire un essai routier (accélération franche) pour confirmer la disparition des à-coups$sec_txt$,
     $sec_txt$couper le contact et faire contrôler l'allumage$sec_txt$),
    ('conseil-689-S5-1771439200296', 'S5', 'eb3d2c1a76117b12f1fb8f85c4f6b6a1', '93aada00113e18e5f2a1d81c26ce504b', 1,
     $sec_txt$Effacer les codes P030x avec une valise OBD après montage, puis effectuer un essai de 5 km pour confirmer la disparition du voyant$sec_txt$,
     $sec_txt$Notez les codes avant tout effacement. Après réparation, suivez la procédure de contrôle du constructeur.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_allumage_danger_en_ligne) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bobine_allumage_danger_en_ligne : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bobine_allumage_danger_en_ligne : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_allumage_danger_en_ligne LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bobine_allumage_danger_en_ligne WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_allumage_danger_en_ligne : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '689' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_allumage_danger_en_ligne : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_bobine_allumage_danger_en_ligne$;
