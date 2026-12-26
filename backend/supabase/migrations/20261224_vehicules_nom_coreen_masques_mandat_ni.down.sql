-- Retour arrière de 20261224_vehicules_nom_coreen_masques_mandat_ni.sql (mandat NI).
-- Réaffiche les 2 modèles, puis les 4 motorisations : le passage 0 -> 1 déclenche
-- trg_auto_type_rebuild_cache, qui reconstruit les 4 lignes de cache.
-- GARDES : les mêmes qu'à l'aller, et les 4 lignes de cache présentes à la fin.
-- Sinon : erreur, rien n'est écrit. Déjà revenu : rien à faire.
SET lock_timeout = '5s';
SET statement_timeout = '120s';
DO $mandat_ni$
DECLARE
  v_n integer;
  v_modeles integer;
  v_types integer;
  v_cache integer;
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

  SELECT count(*) INTO v_modeles FROM ni_modeles l JOIN public.auto_modele m ON m.modele_id = l.id WHERE m.modele_display = 1;
  SELECT count(*) INTO v_types FROM ni_types l JOIN public.auto_type t ON t.type_id = l.id::text WHERE t.type_display = '1';
  IF v_modeles = 2 AND v_types = 4 THEN
    RAISE NOTICE 'mandat NI : déjà revenue, rien à faire';
    RETURN;
  END IF;

  SELECT count(*) INTO v_modeles FROM ni_modeles l JOIN public.auto_modele m ON m.modele_id = l.id WHERE m.modele_display = 0;
  SELECT count(*) INTO v_types FROM ni_types l JOIN public.auto_type t ON t.type_id = l.id::text WHERE t.type_display = '0';
  IF v_modeles <> 2 OR v_types <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % modèle(s) sur 2 et % motorisation(s) sur 4 masqués, rien n''est écrit', v_modeles, v_types;
  END IF;

  UPDATE public.auto_modele m SET modele_display = 1
    FROM ni_modeles l
   WHERE m.modele_id = l.id AND m.modele_marque_id = l.marque_id AND m.modele_display = 0;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> 2 THEN
    RAISE EXCEPTION 'mandat NI : % modèle(s) écrit(s) au lieu de 2', v_n;
  END IF;

  UPDATE public.auto_type t SET type_display = '1'
    FROM ni_types l
   WHERE t.type_id = l.id::text AND t.type_modele_id = l.modele_id::text AND t.type_display = '0';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % motorisation(s) écrite(s) au lieu de 4', v_n;
  END IF;

  -- Le trigger ne bloque pas en cas d'échec de reconstruction : on contrôle ici.
  SELECT count(*) INTO v_cache FROM public.__vehicle_page_cache c JOIN ni_types l ON l.id = c.type_id;
  IF v_cache <> 4 THEN
    RAISE EXCEPTION 'mandat NI : % ligne(s) de cache reconstruite(s) sur 4, rien n''est écrit', v_cache;
  END IF;

  RAISE NOTICE 'mandat NI : 2 modèles et 4 motorisations réaffichés, cache reconstruit';
END
$mandat_ni$;
