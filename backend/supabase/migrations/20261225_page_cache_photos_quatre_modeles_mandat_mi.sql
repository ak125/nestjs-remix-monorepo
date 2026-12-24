-- =============================================================================
-- Migration : pages en cache à refaire après les photos de quatre modèles (mandat MI)
-- Date      : 2026-12-25 (à lancer après 20261224_auto_modele_photos_partner_clio_megane_captur_mandat_mi.sql)
-- Scope     : 64 lignes de __vehicle_page_cache et la gamme 478 de __gamme_page_cache.
--             Aucun DDL, aucun DELETE. Mégane IV exclue.
-- =============================================================================
-- POURQUOI : ces pages gardent l'ancienne photo tant que leur contenu n'est pas refait.
-- COMMENT  : rebuild_vehicle_page_cache et rebuild_gamme_page_cache, appelées directement :
--    elles refont la page tout de suite et leurs erreurs arrêtent la migration.
--    mark_stale_with_followup_rebuild changerait ces erreurs en avertissements.
-- CE QUI CHANGE AUSSI : les codes moteur, vides jusqu'ici, et les textes de conseils de
--    la gamme 478 déjà corrigés en base.
-- GARDES : photos neuves en base, liste réelle égale à la liste écrite, pages d'avant
--    reconnues par leur empreinte. Après : nouvelle image partout, aucune gamme, aucun
--    titre ni aucun texte retiré. Sinon : erreur, rien n'est écrit. Relancer : sans effet.
-- RETOUR ARRIÈRE : 20261225_page_cache_photos_quatre_modeles_mandat_mi.down.sql
SET lock_timeout = '5s';
SET statement_timeout = '600s';
DO $mandat_mi$
DECLARE
  v_n integer;
  v_id integer;
BEGIN
  CREATE TEMP TABLE mi_modeles (id integer, marque_id integer, nom text, photo text) ON COMMIT DROP;
  INSERT INTO mi_modeles VALUES
    (128093, 128, 'PARTNER I', 'partner-1-2026.webp'),
    (140002, 140, 'CLIO I', 'clio-1-2026.webp'),
    (140041, 140, 'MEGANE I', 'megane-1-2026.webp'),
    (140172, 140, 'CAPTUR II', 'captur-2-2026.webp');

  SELECT count(*) INTO v_n
    FROM mi_modeles x JOIN public.auto_modele m ON m.modele_id = x.id
   WHERE m.modele_marque_id = x.marque_id AND m.modele_name = x.nom AND m.modele_pic = x.photo;
  IF v_n <> 4 THEN
    RAISE EXCEPTION 'mandat MI : % photo(s) neuve(s) en base au lieu de 4, lancer d''abord la migration des photos', v_n;
  END IF;

  -- type_id, modèle, empreinte de la page d'avant
  CREATE TEMP TABLE mi_pages (type_id integer, modele_id integer, empreinte text) ON COMMIT DROP;
  INSERT INTO mi_pages VALUES
    (7976, 128093, 'c7d84a9e41e98e1ea17de2684e3c0c7a'), (7977, 128093, '0a20a68c3684c5d289738b7c2bd7c3ae'),
    (7978, 128093, '69e3168adfc21415e4c1a8d6c283103e'), (7979, 128093, '04313558f8273a0eaad6cffdf2e48dd0'),
    (16269, 128093, 'ad3ffcffece64169b15835e3743acecd'), (18497, 128093, '12214a68cc57ec4b487e0d2d2c563039'),
    (18498, 128093, 'bbabc379ef96c7fb2a23efddbc579a66'), (18835, 128093, '349094e733c537c20e54109d646b3865'),
    (19523, 128093, '3695c7e2e1afc14c00013a77d6746fdd'), (19524, 128093, '7d158853485597e26703261da22fd978'),
    (25064, 128093, 'd6ac2df28108eb3fc2a9932d25a21b24'), (27170, 128093, '43835eee46541897c5bcae07b9c4c259'),
    (27171, 128093, '65a2a69d251ac75c3ea96e612241cd4c'), (76558, 128093, '26ecae309e37e223591d57f2ae0e6aa1'),
    (76559, 128093, '3c1b0c82f8df17349cd21079929180dc'), (2128, 140002, '3acd8ea226436f798b33199058386a57'),
    (2129, 140002, '62567e0f6102a0225e8f5063d5db5148'), (2130, 140002, 'ad9ed152f64e8130cd24061e48a3cc64'),
    (2131, 140002, '2623d29f5eb25072f6ad574a4e65e7ed'), (3767, 140002, 'fc116c89406a1d8a9137d8984bffbe5c'),
    (3768, 140002, '76bcf8a0d7dea32bbb9a50b86252e62f'), (4806, 140002, '379856c79efcd5f35f42723323eb893f'),
    (4807, 140002, 'd13cdf5fb88697ef9a587ad621f74fd3'), (5645, 140002, 'aa67b7529c862b8c28654c5188d5a02c'),
    (8247, 140002, 'c2dc4107476411fa03349e6058bb0cf1'), (8416, 140002, '3d592adf2e40d9a0198a4b378b25a7c5'),
    (8612, 140002, '30e23503b052b5a89b32279c21a7b8b2'), (8699, 140002, 'cfb910b7d8031c7a14cbf99b0aaa6bbb'),
    (10318, 140002, '3d538aeae926648b4ed838d1ca3afe0a'), (11416, 140002, '6432439f3e411c35cd0fae6d450562bc'),
    (14908, 140002, '6f6510b3944d0f3a2b364cafdab40773'), (17854, 140002, '6c4c21117454dbd445ee39a35192c76b'),
    (77182, 140002, '505b2b9aec53fb6b3e92457435a95b8a'), (5251, 140041, 'c51a45497efcdcc26b8712858dcb206e'),
    (5252, 140041, 'dd10947feb9670b021eaf78b28fd12b8'), (5253, 140041, 'f8e1aea5d5c63b26e2b4ba21b82ef623'),
    (5254, 140041, 'd48708592130c94829b25f8bb5160f9e'), (5345, 140041, '5b5b92b1f4aec75d275a17abd3eacb98'),
    (5346, 140041, '1d2a360cad0363bcb0b5ae6cc9cf86c5'), (5584, 140041, '3f079c77ea6baab7e951b83b1fb6ac14'),
    (7883, 140041, '021d7fc92c82781766c7d496ad02501a'), (7884, 140041, '9fd2e3b98b49c8c6d546459c60718e29'),
    (8418, 140041, '58e14d03bb3867d81be32f855f90516d'), (11485, 140041, '8e86df20798428443c15665aa041bf98'),
    (11487, 140041, '1d0c317182c3cc1da126a7b0f24f5f9e'), (11493, 140041, '7788b782e32b6034e3a9c228c044084a'),
    (15761, 140041, '1008d523477ba14b8044c34df72f0e05'), (15766, 140041, 'db2e740cc8d0a64d3a3b90ec9b2a99a2'),
    (16232, 140041, '32415b7d809b6e4afa5c6c6ee226c224'), (30046, 140041, '2ee28a22d40a1bb832816756c2888124'),
    (77297, 140041, '93569c3db50745e5bbbd875c796b8285'), (77298, 140041, '3640a6c959ad509018abe41c7573841f'),
    (77679, 140172, 'ff77fe04d6d3511a3eca2dac4a95ce31'), (77680, 140172, 'd8088448fad2a9170fe4b6ad708e1101'),
    (77681, 140172, '3733a028260562907d3c19c19d53affa'), (77682, 140172, '0fc6718e0c3a7b3b6c60976c730aa870'),
    (77683, 140172, 'fd829f65148d1a1188b35290d076c37e'), (77684, 140172, '5275bb36bb91a5da3537e385cc016f55'),
    (77685, 140172, '9fbc97c5f37173e0426c869cd251de6a'), (77686, 140172, '4e03193256631fd3d3e5a6841ff07448'),
    (77687, 140172, '4ac0bfb8b88259764947f42c89fffb3f'), (77688, 140172, '6417986d5210b0573953f18871829771'),
    (77689, 140172, 'dc067aa97aba696e49bb7f91845f8704'), (77690, 140172, '174f027c660610791af1ff980122af41');

  PERFORM 1 FROM public.__vehicle_page_cache c JOIN mi_pages p USING (type_id) FOR UPDATE OF c;
  PERFORM 1 FROM public.__gamme_page_cache WHERE pg_id = 478 FOR UPDATE;

  SELECT count(*) INTO v_n
    FROM (SELECT c.type_id, x.id
            FROM public.__vehicle_page_cache c
            JOIN public.auto_type t ON t.type_id::text = c.type_id::text
            JOIN mi_modeles x ON x.id::text = t.type_modele_id::text) reel
    FULL JOIN mi_pages p ON p.type_id = reel.type_id AND p.modele_id = reel.id
   WHERE reel.type_id IS NULL OR p.type_id IS NULL;
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'mandat MI : % page(s) véhicule d''écart avec la liste écrite, rien n''est écrit', v_n;
  END IF;

  SELECT count(*) INTO v_n
    FROM mi_pages p JOIN public.__vehicle_page_cache c USING (type_id) JOIN mi_modeles x ON x.id = p.modele_id
   WHERE c.payload->'vehicle'->>'modele_pic' = x.photo AND NOT c.stale;
  IF v_n = 64 AND EXISTS (SELECT 1 FROM public.__gamme_page_cache
                           WHERE pg_id = 478 AND NOT stale AND payload::text LIKE '%partner-1-2026.webp%') THEN
    RAISE NOTICE 'mandat MI : pages déjà refaites, rien à faire';
    RETURN;
  END IF;

  SELECT count(*) INTO v_n
    FROM mi_pages p JOIN public.__vehicle_page_cache c USING (type_id)
   WHERE md5(c.payload::text) = p.empreinte;
  IF v_n <> 64 THEN
    RAISE EXCEPTION 'mandat MI : % page(s) véhicule dans l''état attendu au lieu de 64, rien n''est écrit', v_n;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.__gamme_page_cache
                  WHERE pg_id = 478 AND md5(payload::text) = 'dfc9a2645c4df742af664d67812b3f9a') THEN
    RAISE EXCEPTION 'mandat MI : page de la gamme 478 absente ou changée, rien n''est écrit';
  END IF;

  CREATE TEMP TABLE mi_avant ON COMMIT DROP AS
    SELECT c.type_id, c.payload FROM public.__vehicle_page_cache c JOIN mi_pages USING (type_id);
  CREATE TEMP TABLE mi_gamme_avant ON COMMIT DROP AS
    SELECT payload FROM public.__gamme_page_cache WHERE pg_id = 478;

  FOR v_id IN SELECT type_id FROM mi_pages ORDER BY type_id LOOP
    IF NOT public.rebuild_vehicle_page_cache(v_id) THEN
      RAISE EXCEPTION 'mandat MI : page véhicule % sans contenu, rien n''est écrit', v_id;
    END IF;
  END LOOP;
  IF NOT public.rebuild_gamme_page_cache(478) THEN
    RAISE EXCEPTION 'mandat MI : gamme 478 sans contenu, rien n''est écrit';
  END IF;

  -- Nouvelle image, et le reste identique hors catalogue, codes moteur et leurs comptes.
  SELECT count(*) INTO v_n
    FROM mi_pages p
    JOIN mi_modeles x ON x.id = p.modele_id
    JOIN mi_avant a USING (type_id)
    JOIN public.__vehicle_page_cache c USING (type_id)
   WHERE NOT c.stale AND c.source_hash = md5(c.payload::text)
     AND c.payload->'vehicle'->>'modele_pic' = x.photo
     AND (c.payload #- '{vehicle,modele_pic}') - 'catalog' - 'motor_codes' - 'seo_validation'
       = (a.payload #- '{vehicle,modele_pic}') - 'catalog' - 'motor_codes' - 'seo_validation'
     AND c.payload->'seo_validation'->'is_indexable' = a.payload->'seo_validation'->'is_indexable'
     AND c.payload->'motor_codes' @> (a.payload->'motor_codes');
  IF v_n <> 64 THEN
    RAISE EXCEPTION 'mandat MI : % page(s) véhicule conformes après coup au lieu de 64, rien n''est écrit', v_n;
  END IF;

  -- Familles et gammes d'avant : toutes encore là, à l'identique.
  SELECT count(*) INTO v_n FROM (
    SELECT a.type_id, f - 'gammes' - 'gammes_count', g
      FROM mi_avant a, jsonb_array_elements(a.payload->'catalog'->'families') f, jsonb_array_elements(f->'gammes') g
    EXCEPT
    SELECT c.type_id, f - 'gammes' - 'gammes_count', g
      FROM public.__vehicle_page_cache c JOIN mi_pages USING (type_id),
           jsonb_array_elements(c.payload->'catalog'->'families') f, jsonb_array_elements(f->'gammes') g) perdues;
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'mandat MI : % gamme(s) retirée(s) ou changée(s), rien n''est écrit', v_n;
  END IF;

  -- Gamme 478 : même contenu, dans n'importe quel ordre, hors photo et textes de conseils.
  SELECT count(*) INTO v_n
    FROM (SELECT replace(payload::text, '"partner-1.webp"', '"partner-1-2026.webp"')::jsonb AS p FROM mi_gamme_avant) a,
         public.__gamme_page_cache c
   WHERE c.pg_id = 478 AND NOT c.stale AND c.source_hash = md5(c.payload::text)
     AND c.payload::text LIKE '%"partner-1-2026.webp"%' AND c.payload::text NOT LIKE '%"partner-1.webp"%'
     AND (c.payload - 'conseils') @> (a.p - 'conseils') AND (a.p - 'conseils') @> (c.payload - 'conseils')
     AND (SELECT array_agg(s->>'sgc_id' ORDER BY s->>'sgc_id') FROM jsonb_array_elements(c.payload->'conseils') s)
       = (SELECT array_agg(s->>'sgc_id' ORDER BY s->>'sgc_id') FROM jsonb_array_elements(a.p->'conseils') s);
  IF v_n <> 1 THEN
    RAISE EXCEPTION 'mandat MI : page de la gamme 478 non conforme après coup, rien n''est écrit';
  END IF;

  RAISE NOTICE 'mandat MI : 64 pages véhicule et la gamme 478 refaites';
END
$mandat_mi$;
