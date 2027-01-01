-- =============================================================================
-- Migration : photos de modèles : Partner I, Clio I, Mégane I, Captur II (mandat MI-9)
-- Date      : 2026-12-24
-- Scope     : public.auto_modele.modele_pic, 4 lignes. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : trois images ne montrent pas le bon modèle et la Captur II n'en a pas.
--    Photos sous CC0 ou dans le domaine public. Noms neufs, aucun fichier remplacé.
-- AVANT DE LANCER : les quatre photos doivent être déposées dans le stockage.
-- CACHES : les pages lues dans __vehicle_page_cache et __gamme_page_cache gardent
--    l'ancienne image jusqu'à leur reconstruction, faite à part.
-- GARDES : valeur d'avant, marque et nom vérifiés, nombre exact de lignes, photo
--    présente dans le stockage. Sinon : erreur, rien n'est écrit. Relancer : sans effet.
-- RETOUR ARRIÈRE : 20261224_auto_modele_photos_partner_clio_megane_captur_mandat_mi.down.sql
SET lock_timeout = '5s';
SET statement_timeout = '30s';
DO $mandat_mi$
DECLARE
  v_attendu constant integer := 4;
  v_n integer;
BEGIN
  CREATE TEMP TABLE mi_photos (id integer, marque_id integer, nom text, ancienne text, nouvelle text, marque text) ON COMMIT DROP;
  INSERT INTO mi_photos VALUES
    (128093, 128, 'PARTNER I', 'partner-1.webp', 'partner-1-2026.webp', 'peugeot'),
    (140002, 140, 'CLIO I', 'clio-1.webp', 'clio-1-2026.webp', 'renault'),
    (140041, 140, 'MEGANE I', 'megane-1.webp', 'megane-1-2026.webp', 'renault'),
    (140172, 140, 'CAPTUR II', 'no.webp', 'captur-2-2026.webp', 'renault');

  PERFORM 1 FROM public.auto_modele m JOIN mi_photos p ON p.id = m.modele_id FOR UPDATE OF m;

  SELECT count(*) INTO v_n
    FROM mi_photos p JOIN public.auto_modele m ON m.modele_id = p.id
   WHERE m.modele_marque_id = p.marque_id AND m.modele_name = p.nom AND m.modele_pic = p.nouvelle;
  IF v_n = v_attendu THEN
    RAISE NOTICE 'mandat MI-9 : déjà appliquée, rien à faire';
    RETURN;
  END IF;

  SELECT count(*) INTO v_n
    FROM mi_photos p JOIN public.auto_modele m ON m.modele_id = p.id
   WHERE m.modele_marque_id = p.marque_id AND m.modele_name = p.nom AND m.modele_pic = p.ancienne;
  IF v_n <> v_attendu THEN
    RAISE EXCEPTION 'mandat MI-9 : % modèle(s) dans l''état attendu au lieu de %, rien n''est écrit', v_n, v_attendu;
  END IF;

  -- Une image absente est servie avec un cache d'un an : la photo doit être déposée avant.
  SELECT count(DISTINCT p.id) INTO v_n
    FROM mi_photos p
    JOIN storage.objects o
      ON o.bucket_id = 'uploads'
     AND o.name = 'constructeurs-automobiles/marques-modeles/' || p.marque || '/' || p.nouvelle;
  IF v_n <> v_attendu THEN
    RAISE EXCEPTION 'mandat MI-9 : % photo(s) déposée(s) sur %, rien n''est écrit', v_n, v_attendu;
  END IF;

  UPDATE public.auto_modele m
     SET modele_pic = p.nouvelle
    FROM mi_photos p
   WHERE m.modele_id = p.id AND m.modele_marque_id = p.marque_id AND m.modele_pic = p.ancienne;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> v_attendu THEN
    RAISE EXCEPTION 'mandat MI-9 : % ligne(s) écrite(s) au lieu de %', v_n, v_attendu;
  END IF;

  RAISE NOTICE 'mandat MI-9 : % photos remplacées', v_n;
END
$mandat_mi$;
