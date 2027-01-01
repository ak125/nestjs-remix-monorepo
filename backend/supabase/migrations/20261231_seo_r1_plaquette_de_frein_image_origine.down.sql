-- Remet à l'affichage les photos du 31 décembre 2026. À la main, sur décision seulement
-- Portée : public.__seo_r1_image_prompts, gamme 402, lignes 256 (HERO), 257 (TYPES), 258 (OG) : rip_status et rip_selected seuls.
-- Remet des photos jugées floues par Fafa.
-- Garde : adresse exacte de chaque photo et état de départ. Déjà fait : rien à écrire. Autre état : erreur, rien n'est écrit.
-- Aucun DDL, aucun DELETE. Le crédit n'est pas touché, donc sans conflit avec le groupe 33.
SET lock_timeout = '5s';
SET statement_timeout = '60s';
DO $img402$
DECLARE
  r record; v record;
BEGIN
  FOR r IN SELECT * FROM (VALUES (256,'HERO','5e6121158dbcde96d8180714169fb886'),(257,'TYPES','71edd33942f92bf05da84b5eb1bc5ba2'),(258,'OG','276224113a99a2c5153a445a78adb7c3')) AS t(id, slot, empreinte) LOOP
    SELECT rip_status, rip_selected INTO v FROM public.__seo_r1_image_prompts
     WHERE rip_id = r.id AND rip_pg_id = 402 AND rip_slot_id = r.slot AND md5(rip_image_url) = r.empreinte FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'ligne % : absente ou photo changée', r.id; END IF;
    IF v.rip_status IS NOT DISTINCT FROM 'approved' AND v.rip_selected IS NOT DISTINCT FROM true THEN CONTINUE; END IF;
    IF v.rip_status IS DISTINCT FROM 'pending' OR v.rip_selected IS DISTINCT FROM false THEN
      RAISE EXCEPTION 'ligne % : état inattendu', r.id;
    END IF;
    UPDATE public.__seo_r1_image_prompts SET rip_status = 'approved', rip_selected = true WHERE rip_id = r.id;
  END LOOP;
END
$img402$;
