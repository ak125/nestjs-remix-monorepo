-- =============================================================================
-- Retour arrière : 20261227_seo_r1_corps_papillon_texte_corrige_mandat_oz.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OZ ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $oz_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['0c0003ae535bf300fb0b60c30d1a9759'];
  c_apres   constant text := '9da0d15d00b3ad48d4ec59fb2c362ac3';
  c_guide_avant constant text := '1eed78e7518d6f26ea2f8ad481f8ab37';
  c_guide_apres constant text := '2cedbc4f4ec7fb5c4e9ea1189d61ae0b';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OZ corps_papillon R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oz_txt$<h2>Boîtier papillon : le régulateur d'air du moteur</h2>
<p>Le boîtier papillon (ou corps papillon) contrôle la quantité d'air admise dans le moteur. Sur les moteurs essence, il répond directement à l'appui sur la pédale d'accélérateur. Sur les diesels modernes, il régule l'air au ralenti et lors de la coupure moteur (anti-à-coups). Le papillon est une <strong>valve rotative</strong> pilotée par un moteur électrique (drive-by-wire) ou un câble mécanique (véhicules anciens).</p>
<p>Un boîtier papillon encrassé ou défaillant provoque des ralentis instables, des pertes de puissance, un voyant moteur allumé et des à-coups en accélération. C'est l'une des causes les plus fréquentes de codes défaut P0121, P0122, P0123 (capteur position papillon).</p>

<h2>Boîtier papillon : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le boîtier papillon est spécifique au moteur (diamètre, connecteur, type de pilotage)</li>
<li><strong>Type de pilotage</strong> : électronique (drive-by-wire, majorité depuis 2000) ou mécanique (câble)</li>
<li><strong>Diamètre du papillon</strong> : 42mm, 52mm, 60mm, 72mm selon la cylindrée</li>
<li><strong>Capteur intégré ou séparé</strong> : certains boîtiers intègrent le capteur TPS, d'autres non</li>
</ul>

<h2>Marques de boîtier papillon : Bosch, VDO, Delphi</h2>
<ul>
<li><strong>Marques en vente</strong> : Bosch, VDO et Delphi.</li>
</ul>

<h2>Boîtier papillon : ce qui fait varier le prix</h2>
<ul>
<li><strong>Boîtier papillon mécanique</strong> — véhicules anciens à câble</li>
<li><strong>Boîtier papillon électronique</strong> — véhicules modernes</li>
</ul>
<p>Après remplacement, une <strong>réadaptation du calculateur moteur</strong> est souvent nécessaire (apprentissage de la position repos/plein gaz). Cette opération se fait avec un outil diagnostic OBD en garage. Sans réadaptation, le ralenti peut rester instable.</p>

<h2>Boîtier papillon : nettoyage ou remplacement ?</h2>
<p>Avant de remplacer, un <strong>nettoyage</strong> du boîtier papillon peut suffire si le problème est un encrassement (dépôts de calamine, d'huile de réaspiration). Utilisez un nettoyant spécifique (pas de WD-40) et un chiffon doux. Si le problème persiste après nettoyage → le moteur électrique ou le capteur TPS est défaillant → remplacement.</p>

<h2>Commander votre boîtier papillon</h2>
<p>Sélectionnez votre véhicule pour les boîtiers papillon compatibles. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/debitmetre-d-air">Débitmètre d'air</a> — autre cause fréquente de ralenti instable</li>
<li><a href="/pieces/vanne-egr">Vanne EGR</a> — souvent encrassée en même temps</li>
<li><a href="/reference-auto/corps-papillon">Fiche technique boîtier papillon</a></li>
</ul>

<h2>Questions fréquentes sur le boîtier papillon</h2>
<details><summary>Boîtier papillon encrassé : quels symptômes ?</summary>
<p>Ralenti instable ou qui monte/descend tout seul, à-coups en accélération, perte de puissance intermittente, voyant moteur allumé (codes P0121-P0123). Souvent plus marqué à froid ou après un long stationnement.</p>
</details>
<details><summary>Faut-il une réadaptation après remplacement ?</summary>
<p>Oui dans la majorité des cas sur les boîtiers électroniques. Le calculateur doit apprendre la nouvelle position repos et plein gaz. Sans cette opération, le ralenti reste instable. Un outil diagnostic OBD est nécessaire (garage ou valise personnelle).</p>
</details>
<details><summary>Boîtier papillon neuf ou reconditionné ?</summary>
<p>Le reconditionné est une option valable. Vérifiez que le moteur électrique et le capteur TPS ont été testés.</p>
</details>$oz_txt$,
    sg_title = 'Boîtier papillon : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Boîtier papillon : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Boîtier papillon : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Boîtier papillon. Bosch, VDO. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '23' AND g.sg_pg_id = '158';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Boîtier papillon au meilleur prix',
    r1s_safe_table_rows = $oz_txt$[{"element": "Compatibilité Boîtier papillon avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Bosch et Delphi en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : pompe-a-injection et pompe-a-haute-pression (usure souvent simultanée)"}]$oz_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $oz_txt$[{"a": "Privilégiez l'OE ou OES (Bosch, VDO, Continental). Le boîtier papillon est calibré avec le calculateur. Un adaptable", "q": "Boîtier papillon OE ou adaptable ?"}, {"a": "Ralenti instable, accélérations saccadées, voyant moteur allumé, perte de puissance, moteur qui cale au démarrage", "q": "Comment savoir si mon boîtier papillon est HS ?"}, {"a": "Nettoyage conseillé tous les 30 000 à 50 000 km. Plus souvent si petits trajets urbains. Pas de périodicité de", "q": "Tous les combien nettoyer le boîtier papillon ?"}, {"a": "Oui, avec un spray nettoyant carburateur. Démonter le conduit d'admission, nettoyer le volet et les parois. Attention", "q": "Peut-on nettoyer le boîtier papillon soi-même ?"}, {"a": "Ne pas forcer le volet manuellement sur les boîtiers motorisés. Après nettoyage ou remplacement, une réadaptation", "q": "Quelle erreur éviter avec le boîtier papillon ?"}]$oz_txt$::jsonb,
    r1s_micro_seo_block = $oz_txt$<p>Le Boîtier papillon doser la quantite d'air admise dans le moteur en fonction de la position de l'accelerateur. Pièce essentielle du système, son fonctionnement implique : doser, reguler, contrôler.</p>
<p>Critères de sélection : Renseignez marque, modèle, type puis comparez références et dimensions. Validez ensuite les contraintes de compatibilite ; Verifier la référence OE ou equivalence constructeur pour le vehicule exact ; Controler la compatibilite avec le système d injection (common rail, TDI, HDi) ; Choisir un equipementier specialise (Bosch, Delphi, Denso, Siemens VDO).</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Bosch, Delphi, Denso.</p>
<p>Cas d'usage typiques justifiant un remplacement : Ralenti instable ou irregulier ; Accelerations saccadees ou a-coups ; Moteur qui cale au demarrage ou au ralenti. Identifiez le Boîtier papillon adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$oz_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Nettoyage avant remplacement',
    r1s_arg4_content = 'Le boîtier papillon s''encrasse avec les résidus d''huile et de calamine. Un nettoyage au carburateur cleaner peut résoudre 80% des problèmes avant d''envisager le remplacement.'
   WHERE s.r1s_pg_id = '158';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158') THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (retour) : une autre colonne a changé';
  END IF;
END
$oz_r1_retour$;
