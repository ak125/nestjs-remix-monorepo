-- =============================================================================
-- Migration : masquer les deux modèles au nom coréen (mandat NI, action 10-A11)
-- Date      : 2026-12-24
-- Scope     : public.auto_type.type_display, 4 lignes ; public.auto_modele.modele_display,
--             2 lignes ; leurs 4 lignes dérivées de __vehicle_page_cache. Aucun DDL.
-- =============================================================================
-- POURQUOI : ces deux modèles portent un nom en alphabet coréen, visible sur le site.
--    Demande de Marwane du 24 déc. 2026 : ne plus les montrer. Masquage réversible :
--    aucun véhicule supprimé, aucun nom ni aucune date touchés.
-- CACHE : trg_auto_type_rebuild_cache ne réagit qu'au passage 0 -> 1. On appelle donc
--    rebuild_vehicle_page_cache, qui retire la ligne d'une motorisation non affichable.
--    Redis et Cloudflare gardent l'ancienne réponse jusqu'à expiration ou vidage.
-- GARDES : id, marque et nom exact des modèles ; motorisations affichées = les 4 listées ;
--    nombre exact de lignes ; plus aucune ligne de cache à la fin. Sinon : erreur, rien
--    n'est écrit. Relancer : sans effet.
-- RETOUR ARRIÈRE : 20261224_vehicules_nom_coreen_masques_mandat_ni.down.sql
SET lock_timeout = '5s';
SET statement_timeout = '120s';
DO $mandat_ni$
DECLARE
  v_n integer;
  v_modeles integer;
  v_types integer;
  v_cache integer;
  v_id integer;
BEGIN
  CREATE TEMP TABLE ni_modeles (id integer, marque_id integer, nom text) ON COMMIT DROP;
  INSERT INTO ni_modeles VALUES
    (39641, 33, '2 액티브 투어러 밴 (F45)'),
    (43641, 108, 'G클래스 Camion plate-forme/Châssis (W461)');
  CREATE TEMP TABLE ni_types (id integer, modele_id integer) ON COMMIT DROP;
  INSERT INTO ni_types VALUES (62604, 39641), (62605, 39641), (62606, 39641), (72584, 43641);

  PERFORM 1 FROM public.auto_modele m JOIN ni_modeles l ON l.id = m.modele_id FOR UPDATE OF m;
  PERFORM 1 FROM public.auto_type t JOIN ni_modeles l ON l.id::text = t.type_modele_id FOR UPDATE OF t;

  SELECT count(*) INTO v_n
    FROM ni_modeles l JOIN public.auto_modele m ON m.modele_id = l.id
   WHERE m.modele_marque_id = l.marque_id AND m.modele_name = l.nom;
  IF v_n <> 2 THEN
    RAISE EXCEPTION 'mandat NI : % modèle(s) reconnu(s) (id, marque, nom) sur 2, rien n''est écrit', v_n;
  END IF;

  SELECT count(*) INTO v_n
    FROM ni_types l JOIN public.auto_type t ON t.type_id = l.id::text AND t.type_modele_id = l.modele_id::text;
  IF v_n <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % motorisation(s) reconnue(s) sur 4, rien n''est écrit', v_n;
  END IF;

  SELECT count(*) INTO v_n
    FROM public.auto_type t JOIN ni_modeles l ON l.id::text = t.type_modele_id
   WHERE t.type_display = '1' AND NOT EXISTS (SELECT 1 FROM ni_types x WHERE x.id::text = t.type_id);
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'mandat NI : % motorisation(s) affichée(s) hors de la liste, rien n''est écrit', v_n;
  END IF;

  SELECT count(*) INTO v_modeles FROM ni_modeles l JOIN public.auto_modele m ON m.modele_id = l.id WHERE m.modele_display = 0;
  SELECT count(*) INTO v_types FROM ni_types l JOIN public.auto_type t ON t.type_id = l.id::text WHERE t.type_display = '0';
  SELECT count(*) INTO v_cache FROM public.__vehicle_page_cache c JOIN ni_types l ON l.id = c.type_id;
  IF v_modeles = 2 AND v_types = 4 AND v_cache = 0 THEN
    RAISE NOTICE 'mandat NI : déjà appliquée, rien à faire';
    RETURN;
  END IF;

  SELECT count(*) INTO v_modeles FROM ni_modeles l JOIN public.auto_modele m ON m.modele_id = l.id WHERE m.modele_display = 1;
  SELECT count(*) INTO v_types FROM ni_types l JOIN public.auto_type t ON t.type_id = l.id::text WHERE t.type_display = '1';
  IF v_modeles <> 2 OR v_types <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % modèle(s) sur 2 et % motorisation(s) sur 4 affichés, rien n''est écrit', v_modeles, v_types;
  END IF;

  UPDATE public.auto_type t SET type_display = '0'
    FROM ni_types l
   WHERE t.type_id = l.id::text AND t.type_modele_id = l.modele_id::text AND t.type_display = '1';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % motorisation(s) écrite(s) au lieu de 4', v_n;
  END IF;

  UPDATE public.auto_modele m SET modele_display = 0
    FROM ni_modeles l
   WHERE m.modele_id = l.id AND m.modele_marque_id = l.marque_id AND m.modele_display = 1;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> 2 THEN
    RAISE EXCEPTION 'mandat NI : % modèle(s) écrit(s) au lieu de 2', v_n;
  END IF;

  FOR v_id IN SELECT id FROM ni_types ORDER BY id LOOP
    PERFORM public.rebuild_vehicle_page_cache(v_id);
  END LOOP;
  SELECT count(*) INTO v_cache FROM public.__vehicle_page_cache c JOIN ni_types l ON l.id = c.type_id;
  IF v_cache <> 0 THEN
    RAISE EXCEPTION 'mandat NI : % ligne(s) de cache encore présente(s), rien n''est écrit', v_cache;
  END IF;

  RAISE NOTICE 'mandat NI : 2 modèles et 4 motorisations masqués, cache retiré';
END
$mandat_ni$;
