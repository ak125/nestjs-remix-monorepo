-- R3 Kit d'embrayage (479), S3. Ajout du bloc Butée après la correction OC du guide d’achat.
-- Une ligne. Abandon rapide en cas de verrou concurrent, aucune modification de route.
SET LOCAL lock_timeout = '3s';
SET LOCAL statement_timeout = '15s';

DO $kit_butee$
DECLARE
  v_bloc constant text := $bloc$<h3>Le kit contient-il la bonne butée d’embrayage ?</h3>
<p>Sur un montage classique, une fourchette actionne la butée. La <strong>butée hydraulique concentrique</strong> intègre le récepteur et fonctionne sans fourchette.</p>
<p>Avant de commander, comparez le montage prévu pour votre véhicule avec la liste des pièces fournies. Si la fiche indique seulement « kit complet », faites confirmer que la butée adaptée est bien incluse.</p>$bloc$;
  v_avant constant text := '5e9f8363d29ede54db1adff0b77ed8bd';
  v_apres constant text := '04fc478733a97718082070ae897eca55';
  v_texte text;
  v_cible text;
  v_autres jsonb;
BEGIN
  -- Refuser une section absente, en double ou réattribuée.
  SELECT c.sgc_content, to_jsonb(c) - 'sgc_content'
    INTO STRICT v_texte, v_autres
    FROM public.__seo_gamme_conseil AS c
   WHERE c.sgc_pg_id = '479' AND c.sgc_section_type = 'S3'
     FOR UPDATE;

  IF (v_autres ->> 'sgc_id') IS DISTINCT FROM '392' THEN
    RAISE EXCEPTION 'R3 479 S3 : identifiant inattendu';
  END IF;
  IF md5(v_texte) = v_apres THEN
    RETURN;
  END IF;
  IF md5(v_texte) IS DISTINCT FROM v_avant THEN
    RAISE EXCEPTION 'R3 479 S3 : texte inattendu, vérifier la migration OC et les changements ultérieurs';
  END IF;

  v_cible := v_texte || v_bloc;
  IF md5(v_cible) IS DISTINCT FROM v_apres THEN
    RAISE EXCEPTION 'R3 479 S3 : bloc inattendu';
  END IF;
  UPDATE public.__seo_gamme_conseil
     SET sgc_content = v_cible
   WHERE sgc_id = '392' AND sgc_pg_id = '479' AND sgc_section_type = 'S3'
     AND sgc_content = v_texte;

  IF NOT FOUND OR NOT EXISTS (
    SELECT 1 FROM public.__seo_gamme_conseil AS c
     WHERE c.sgc_id = '392' AND c.sgc_content = v_cible
       AND (to_jsonb(c) - 'sgc_content') = v_autres
  ) THEN
    RAISE EXCEPTION 'R3 479 S3 : résultat inattendu après écriture';
  END IF;
END
$kit_butee$;
