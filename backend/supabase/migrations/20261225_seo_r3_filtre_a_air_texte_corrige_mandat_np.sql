-- =============================================================================
-- Migration : filtre à air, texte servi de la page conseils R3 corrigé (mandat NP)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 8, 10 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
--               La section S5 n'est pas touchée (petite migration np0).
-- =============================================================================
-- POURQUOI : diagnostic mal apparié (« localiser source », « Observer : ») ; intervalles qui se
--    contredisent ; chiffres, codes et durées sans source ; titre Google sans accents ;
--    questions creuses dans les pièces liées. Seules les causes du tableau de diagnostic
--    sont ajoutées, deux éditeurs chacune. Sources : rapport du mandat NP.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte ;
--    les textes Google par leur md5. Les 10 lignes et les textes Google à l'état d'origine :
--    corrigés. Tous déjà corrigés : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261225_seo_r3_filtre_a_air_texte_corrige_mandat_np.down.sql, à la main.

DO $np_g8$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g8 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g8 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('23', '8', 'S1', 'ea690c67a3d82b5bb5a3893dbfa3c1fe', 'd812c4dde086011acf6b3a1c72076c1e',
     'Fonction du filtre à air :',
     $np_txt$Le filtre à air nettoie l'air aspiré par le moteur avant son entrée dans les cylindres. Il retient les poussières, le sable, les insectes et les particules qui useraient les segments, les soupapes et les parois des cylindres.<br><br><b>Types de filtres :</b><br><ul><li><b>Filtre à air sec (papier plissé) :</b> le plus répandu</li><li><b>Filtre à air lavable, dit « sport » :</b> réutilisable après nettoyage</li></ul><b>Emplacement :</b> dans le boîtier de filtre à air, sous le capot.<br><br>Pièces liées : <b>boîtier de filtre à air</b>, <b>débitmètre d'air</b>, <b>durite d'admission</b>, <b>boîtier papillon</b>.$np_txt$),
    ('25', '8', 'S2', 'd53a50ca1997b6be7eab8e3357661fc6', '68d5080db8c1e1cc4bdd99dea205da1f',
     'Quand changer le filtre à air :',
     $np_txt$Changez le filtre à air à l'intervalle fixé par le constructeur, indiqué dans le carnet d'entretien. Changez-le plus souvent si vous roulez sur des routes poussiéreuses.<br><b>Signes d'un filtre encrassé :</b><br>- Perte de puissance à l'accélération<br>- Consommation de carburant en hausse<br>- Fumée noire à l'échappement$np_txt$),
    ('conseil-8-S2_DIAG-1774724237788', '8', 'S2_DIAG', '33134dfc10f8a97d116e054c2105cea1', 'f08f1aec485e2b60d180b87f4e74a610',
     'Diagnostic rapide du filtre à air :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Perte de puissance à l'accélération</td><td>Filtre à air encrassé : le moteur reçoit moins d'air</td><td>Ouvrez le boîtier et regardez le filtre. S'il est sale, remplacez-le. Si la perte de puissance continue, faites contrôler le moteur.</td></tr><tr><td>Consommation de carburant en hausse</td><td>Filtre à air encrassé, ou joint de filtre qui laisse passer l'air</td><td>Contrôlez l'état du filtre et la position de son joint dans le boîtier.</td></tr><tr><td>Fumée noire à l'échappement</td><td>Filtre à air bouché, ou débitmètre d'air défectueux</td><td>Contrôlez le filtre. Si la fumée continue avec un filtre neuf, faites contrôler le débitmètre d'air.</td></tr></tbody></table>$np_txt$),
    ('conseil-8-S3-1771439251319', '8', 'S3', 'a6259566d5ab366b5ced1371e604f393', '79c6d311b21eb10ad3fd37119fd42d88',
     'Comment choisir votre filtre à air :',
     $np_txt$Pour choisir le bon filtre à air, vérifiez :<br>- Dimensions exactes du filtre (longueur, largeur, hauteur)<br>- Référence d'origine ou équivalence donnée par le fabricant<br>- Type : papier, lavable ou mousse, selon le filtre prévu pour votre véhicule<br>- Forme : panneau plat ou cylindrique, selon le boîtier<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-air">guide d'achat filtre à air</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('26', '8', 'S4_DEPOSE', '284e00fb4945ac2fadfba81374b6e88c', 'e9baa553a5067820b3c9677d8028c49b',
     'Démontage du filtre à air :',
     $np_txt$<b>1.</b> Selon Renault, coupez le contact et laissez refroidir le moteur avant de travailler sous le capot.<br><b>2.</b> Ouvrez le capot et repérez le boîtier de filtre à air, relié au conduit d'admission. Gardez les mains loin du ventilateur : il peut démarrer même moteur arrêté.<br><b>3.</b> Déclipsez ou dévissez les fixations du couvercle.<br><b>4.</b> Soulevez le couvercle et retirez l'ancien filtre à air. Selon Nissan, ne démarrez pas le moteur tant que le filtre est retiré : risque de blessures graves.<br><b>5.</b> Essuyez l'intérieur du boîtier et du couvercle avec un chiffon humide, sans faire tomber de saletés dans le conduit qui mène au moteur.$np_txt$),
    ('27', '8', 'S4_REPOSE', 'f53a2e0e9001c4cca312cc21bb55733a', '051107abcad58f318d8030a89a1034e6',
     'Remontage du filtre à air :',
     $np_txt$<ol>
<li>Vérifiez que le filtre à air neuf est compatible avec votre véhicule (marque, modèle, année, cylindrée). Un filtre qui n'a pas les bonnes dimensions laisse passer de l'air non filtré vers le moteur.</li>
<li>Vérifiez le sens de montage s'il est indiqué sur le filtre.</li>
<li>Vérifiez que l'intérieur du boîtier est propre avant de poser le filtre neuf.</li>
<li>Posez le filtre neuf dans son logement. Son joint doit s'insérer sur tout le tour, sans être coincé.</li>
<li>Refermez le couvercle avec tous ses clips. Si le boîtier est à vis, serrez les vis de façon homogène.</li>
<li>Vérifiez qu'il n'y a aucun jeu entre le couvercle et le boîtier. Un boîtier mal fermé laisse passer de l'air non filtré.</li>
<li>Rebranchez le conduit d'admission et les durites d'air si vous les avez débranchés. Vérifiez que les colliers sont bien placés et serrés.</li>
<li>Démarrez le moteur et écoutez. En cas de sifflement ou de bruit anormal, coupez le moteur et vérifiez le montage.</li>
</ol>$np_txt$),
    ('conseil-8-S6-20260301', '8', 'S6', '2d5f37bd5c5632f5ac1ac2264dcfb069', '42d540ffa87492608560b46e09c1f8c4',
     'Vérifications après remplacement du filtre à air :',
     $np_txt$<p>Après la pose du filtre à air neuf, vérifiez que le boîtier est bien fermé.</p><ul><li><b>Fermeture du boîtier</b> : toutes les agrafes ou vis doivent être en place. Un boîtier entrouvert laisse passer de l'air non filtré, ce qui use le moteur.</li><li><b>Débitmètre d'air</b> : c'est le capteur qui mesure l'air aspiré. S'il a été débranché pour accéder au filtre, rebranchez-le : sinon, le voyant moteur peut s'allumer.</li><li><b>Bruit à l'admission</b> : au démarrage, aucun sifflement anormal ne doit venir du boîtier. Sinon, vérifiez la référence du filtre et sa position.</li><li><b>Accélération</b> : si la perte de puissance continue avec un filtre neuf, faites contrôler le débitmètre d'air.</li><li><b>Fumée noire</b> : si elle continue avec un filtre neuf, faites contrôler le moteur.</li><li><b>Odeur de carburant</b> : une odeur de carburant sous le capot n'est pas normale. Coupez le moteur et faites contrôler la voiture.</li><li><b>Consommation</b> : si elle reste élevée avec un filtre neuf, le filtre n'était pas la seule cause : demandez un diagnostic.</li></ul>$np_txt$),
    ('conseil-8-S_GARAGE-1772747620032', '8', 'S_GARAGE', '7263c8d6bbb236f4ed217639d888285f', '6fa61ecfd1ff38112b3e08ac360c3826',
     'Quand confier le remplacement du filtre à air à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- le voyant moteur est allumé<br>- la perte de puissance ou la fumée noire continue avec un filtre neuf<br>- le boîtier de filtre à air est fissuré ou ses fixations sont cassées</div>$np_txt$),
    ('conseil-8-S7-1771439214820', '8', 'S7', '5551da844eb74f736a5bd638bdf29199', '77f8523e700f9c365d6d27ee74bcf289',
     'Pièces à contrôler et à remplacer avec le filtre à air :',
     $np_txt$- <b><a href="/pieces/capteur-position-papillon">capteur position papillon</a></b><br>- <b><a href="/pieces/capteur-pression-du-tuyau-d-admission">capteur pression du tuyau d'admission</a></b><br>- <b><a href="/pieces/capteur-temperature-d-air-admission">capteur température d'air admission</a></b><br>- <b><a href="/pieces/debitmetre-d-air">débitmètre d'air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/valve-de-reglage-du-ralenti">valve de réglage du ralenti</a></b>$np_txt$),
    ('conseil-8-S8-1771439251387', '8', 'S8', 'b9a3c49f408ca721afed8c0d7225739a', '673164f1889c797389c47603a9372998',
     'Questions fréquentes sur le filtre à air :',
     $np_txt$<details><summary><b>Filtre à air d'origine ou « sport » : que choisir ?</b></summary><p>Pour un usage normal, prenez un filtre qui respecte la référence prévue pour votre véhicule. Un filtre « sport » lavable doit être entretenu.</p></details>
<details><summary><b>Comment savoir si mon filtre à air est encrassé ?</b></summary><p>Ouvrez le boîtier et regardez-le. Une perte de puissance, une consommation en hausse ou une fumée noire à l'échappement peuvent aussi l'indiquer.</p></details>
<details><summary><b>Tous les combien changer le filtre à air ?</b></summary><p>À l'intervalle fixé par le constructeur, indiqué dans le carnet d'entretien. Changez-le plus souvent si vous roulez sur des routes poussiéreuses.</p></details>
<details><summary><b>Peut-on changer le filtre à air soi-même ?</b></summary><p>Oui. Moteur coupé, ouvrez le boîtier (clips ou vis), retirez l'ancien filtre, nettoyez le boîtier, puis posez le filtre neuf et refermez.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à air ?</b></summary><p>Ne soufflez pas un filtre encrassé à l'air comprimé : selon Filtron, cela abîme sa matière filtrante. Ne roulez pas sans filtre à air. Vérifiez que le boîtier est bien fermé.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g8) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 69 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g8 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69 AND p.skp_pg_id = 8;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '03630ce5d7899376e52bb1e59ba09c60' THEN
    RAISE NOTICE 'mandat NP g8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'c17e6a8e949cf5815625228a06c8032a' THEN
    RAISE EXCEPTION 'mandat NP g8 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'c17e6a8e949cf5815625228a06c8032a' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g8);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g8 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g8 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g8 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g8 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g8)) THEN
    RAISE EXCEPTION 'mandat NP g8 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre à air : entretien, choix et changement'::text,
           'meta_description', 'Filtre à air encrassé ? Perte de puissance, consommation en hausse, fumée noire : les signes, quand le changer, lequel choisir et comment le remplacer.'::text)
   WHERE p.skp_id = 69 AND p.skp_pg_id = 8
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'c17e6a8e949cf5815625228a06c8032a';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 69) THEN
    RAISE EXCEPTION 'mandat NP g8 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g8$;
