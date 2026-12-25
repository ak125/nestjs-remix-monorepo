-- =============================================================================
-- Migration : filtre de boîte automatique, réponses ajoutées à la page conseils R3 (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), gamme 416, section S4_REPOSE, 1 ligne.
--               Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : la page ne disait pas de ne pas remorquer la voiture avec une boîte sans huile.
-- TEXTE : une phrase complétée, ZF seul, attribuée.
-- GARDE : la ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. À l'état attendu :
--    corrigée. Déjà corrigée : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : après 20261225_seo_r3_filtre_de_boite_auto_texte_corrige_mandat_np.sql, déjà dans main.
-- RETOUR : 20261226_seo_r3_filtre_de_boite_auto_reponses_google_mandat_nz.down.sql, à la main.

DO $nz_filtre_de_boite_auto_r3$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_de_boite_auto_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_de_boite_auto_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-416-S4_REPOSE', '416', 'S4_REPOSE', 'a17f8d195a48515a47c1d7364bcc83bb', 'dfecd6cd23d501c7dff26b2cae098ef7',
     'Remontage du filtre de boîte automatique',
     $nz_txt$<p>Au remontage, deux points comptent surtout : l'étanchéité du carter et le remplissage d'huile. Suivez la procédure du constructeur pour les couples de serrage et le niveau.</p>
<ol>
<li><strong>Nettoyer le carter et les aimants :</strong> essuyez le fond du carter, les aimants et les surfaces d'appui du joint avec un chiffon propre. Remettez les aimants à leur place.</li>
<li><strong>Monter le filtre neuf avec son joint neuf :</strong> vérifiez qu'il est bien en place et que le joint n'est pas pincé.</li>
<li><strong>Poser un joint de carter neuf :</strong> ne réutilisez jamais l'ancien joint, même s'il semble intact. Si le constructeur prévoit une pâte à joint, respectez le type et la quantité demandés.</li>
<li><strong>Remettre le carter en place :</strong> mettez d'abord toutes les vis à la main. Serrez-les ensuite en partant du centre, au couple et dans l'ordre demandés par le constructeur. N'utilisez jamais de clé à choc sur ces vis.</li>
<li><strong>Remettre le bouchon de vidange :</strong> montez un joint neuf et serrez au couple demandé par le constructeur.</li>
<li><strong>Remplir avec l'huile demandée :</strong> remplissez la boîte avant de démarrer. Selon ZF, ne faites jamais tourner le moteur et ne remorquez jamais la voiture sans huile dans la boîte. Ne mélangez jamais deux huiles de boîte différentes.</li>
<li><strong>Faire circuler l'huile et régler le niveau :</strong> moteur au ralenti, passez les rapports l'un après l'autre. Contrôlez ensuite le niveau selon la procédure du constructeur : trop ou pas assez d'huile abîme la boîte.</li>
<li><strong>Chercher les fuites :</strong> contrôlez le tour du carter et le bouchon moteur en marche, puis de nouveau après un premier trajet.</li>
</ol>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_de_boite_auto_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_de_boite_auto_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_de_boite_auto_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_de_boite_auto_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_de_boite_auto_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_de_boite_auto_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_de_boite_auto_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_de_boite_auto_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_de_boite_auto_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_de_boite_auto_r3)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_de_boite_auto_r3 : une autre colonne a changé';
  END IF;
END
$nz_filtre_de_boite_auto_r3$;
