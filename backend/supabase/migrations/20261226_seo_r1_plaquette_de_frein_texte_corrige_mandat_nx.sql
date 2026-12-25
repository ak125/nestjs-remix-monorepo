-- =============================================================================
-- Migration : plaquette de frein, texte servi de la page gamme R1 corrigé (mandat NX)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 402, 1 ligne : sg_content, sg_descrip, sg_descrip_draft ;
--               public.__seo_r1_gamme_slots, gamme 402, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titres Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : nombres de références, prix et kilométrages écrits à la main, « 100 % compatibles »,
--    éloges et classements de marques, promesses de livraison et de retour.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; une précaution à une seule
--    source est attribuée (« Selon ATE »). Sources : rapport du mandat NX.
-- ORDRE : après 20261226_seo_gamme_promesses_livraison_vocabulaire_mandat_nu.sql, qui touche
--    aussi la 402. Le texte d'origine est admis si ce lot n'est pas passé ; mais le lot, passé
--    ensuite, s'arrêterait sur la 402 et n'écrirait rien.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_plaquette_de_frein_texte_corrige_mandat_nx.down.sql, à la main.
-- =============================================================================

DO $nx_r1_aller$
DECLARE
  -- Deux états de départ admis : texte laissé par le lot transversal NU, ou texte d'origine si ce lot n'est pas passé.
  c_avant   constant text[] := ARRAY['56a1ac437cec00cd203d5ef9824b995c', '282f6466cf6f4baf51ac15016e3cb74f'];
  c_apres   constant text := '932939b5ed1bcd1f6bd8da56260e0eed';
  c_guide_avant constant text := '8222794f63e8cc54d3526741d31262cd';
  c_guide_apres constant text := 'b7dd679b606a9c48624f0d2be2a5510d';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402' FOR UPDATE;
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat NX plaquette_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $nx_txt$<h2>Rôle</h2>
<p>Quand vous freinez, l'étrier serre les <strong>plaquettes de frein</strong> contre le disque, et la roue ralentit. Une plaquette se compose d'un support en métal et d'une garniture, la matière qui frotte. Cette garniture s'amincit à chaque freinage : c'est normal.</p>
<p>Des plaquettes trop minces allongent le freinage et peuvent abîmer le disque. Rouler ainsi peut causer un accident grave.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Un même modèle de voiture peut avoir plusieurs montages de frein. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les plaquettes prévues pour ce véhicule s'affichent.</li>
<li><strong>L'essieu</strong> : avant ou arrière.</li>
<li><strong>Les dimensions</strong> : comparez la forme, la longueur et la hauteur de l'ancienne plaquette avec celles de la fiche du produit.</li>
<li><strong>Le capteur</strong> : certaines plaquettes en ont un, relié à un voyant du tableau de bord. Regardez si votre voiture en demande un.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de plaquettes de frein : organique, semi-métallique ou céramique</h2>
<ul>
<li><strong>Garniture organique</strong> : douce et silencieuse, pour les trajets de tous les jours.</li>
<li><strong>Garniture semi-métallique</strong> : elle supporte mieux la forte chaleur, avec une charge lourde ou une conduite soutenue.</li>
<li><strong>Garniture céramique</strong> : un freinage silencieux et peu de poussière.</li>
</ul>
<p>Choisissez parmi les plaquettes prévues pour votre voiture, selon votre usage. Pour aller plus loin, lisez notre <a href="/blog-pieces-auto/guide-achat/plaquette-de-frein">guide d'achat des plaquettes de frein</a> et la <a href="/reference-auto/plaquette-de-frein">définition de la plaquette de frein</a>.</p>
<p>Ne confondez pas la plaquette avec le <a href="/pieces/disque-de-frein-82.html">disque de frein</a>, qui tourne avec la roue, ni avec la <a href="/pieces/machoires-de-frein-70.html">mâchoire de frein</a>, qui travaille dans un tambour.</p>

<h2>Quel est le prix d'un jeu de plaquettes de frein ?</h2>
<p>Le prix dépend du véhicule, de l'essieu, de la garniture et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. Regardez aussi si le jeu contient les accessoires de montage et le capteur.</p>
<p>Pour un remplacement en garage, la main-d'œuvre s'ajoute au prix du jeu, et parfois celui de deux disques neufs. Demandez un devis qui sépare ces montants.</p>

<h2>Marques de plaquettes de frein en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des plaquettes ATE, Bosch, Brembo ou Febi. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Un jeu complet par essieu</strong> : les plaquettes des deux roues d'un même essieu se remplacent ensemble. Regardez les deux côtés avant de commander.</li>
<li><strong>Les mêmes plaquettes des deux côtés</strong> : selon ATE, elles doivent être de la même marque et du même type sur tout l'essieu, pour un freinage équilibré. Un mélange peut déséquilibrer le freinage et faire tirer la voiture d'un côté.</li>
<li><strong>Homologation</strong> : choisissez des plaquettes homologuées ECE R90. C'est obligatoire en Europe.</li>
<li><strong>Disques</strong> : des plaquettes neuves se montent seulement sur des disques plus épais que leur minimum, gravé dessus. Faites contrôler les disques en même temps.</li>
<li><strong>Poussière de frein</strong> : elle est nocive. Ne la soufflez pas à l'air comprimé.</li>
<li><strong>Montage</strong> : suivez la notice du constructeur et gardez la garniture et le disque sans huile ni graisse. Pompez la pédale jusqu'à ce qu'elle soit ferme avant de rouler.</li>
<li><strong>Premiers trajets</strong> : des plaquettes neuves freinent un peu moins bien au début. Gardez plus de distance et évitez les freinages brusques.</li>
<li><strong>Travail sur les freins</strong> : une erreur peut faire perdre tout le freinage. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir quand les changer et suivre les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/plaquette-de-frein">conseils sur les plaquettes de frein</a>.</p>

<h2>Commander vos plaquettes de frein</h2>
<p>Sélectionnez votre véhicule, choisissez l'essieu, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>À voir aussi pour les freins : l'<a href="/pieces/etrier-de-frein-78.html">étrier de frein</a> et le <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a>.</p>

<h2>Questions fréquentes sur les plaquettes de frein</h2>
<h3>Combien de plaquettes faut-il commander ?</h3>
<p>Un jeu complet pour un essieu, c'est-à-dire pour ses deux roues. L'autre essieu peut attendre si ses plaquettes sont encore assez épaisses.</p>
<h3>Plaquettes céramiques ou semi-métalliques : que choisir ?</h3>
<p>D'abord des plaquettes prévues pour votre voiture. Ensuite, la céramique convient si vous cherchez le silence et moins de poussière. La semi-métallique convient mieux à une charge lourde ou à une conduite soutenue.</p>
<h3>Que veut dire ECE R90 ?</h3>
<p>C'est l'homologation des plaquettes de frein de remplacement. Elle est obligatoire en Europe.</p>
<h3>Qu'est-ce qui fait varier le prix d'un jeu de plaquettes de frein ?</h3>
<p>Le véhicule, l'essieu, la garniture, la marque et le contenu du jeu. Comparez toujours pour le même essieu, avec ou sans accessoires.</p>$nx_txt$,
    sg_title = 'Plaquette de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Plaquettes de frein avant ou arrière, vendues par jeu : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.',
    sg_title_draft = 'Plaquette de frein | BOSCH, TRW, BREMBO | AutoMecanik',
    sg_descrip_draft = 'Plaquettes de frein avant ou arrière, vendues par jeu : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.'
   WHERE g.sg_id = '52' AND g.sg_pg_id = '402';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les plaquettes de frein avant et arrière prévues pour lui.',
    r1s_safe_table_rows = $nx_txt$[{"element": "Essieu", "howToCheck": "Avant ou arrière : celui où vous changez les plaquettes."}, {"element": "Garniture", "howToCheck": "Organique, semi-métallique ou céramique : regardez le type sur la fiche du produit."}, {"element": "Homologation", "howToCheck": "Choisissez des plaquettes homologuées ECE R90 et prévues pour votre voiture."}, {"element": "Quantité", "howToCheck": "Un jeu complet pour les deux roues de l'essieu, jamais un seul côté."}, {"element": "Dimensions", "howToCheck": "Comparez la forme, la longueur et la hauteur de l'ancienne plaquette avec celles de la fiche du produit."}, {"element": "Capteur", "howToCheck": "Regardez si votre voiture demande des plaquettes avec un capteur relié au tableau de bord."}]$nx_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '402';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '52' AND g.sg_pg_id = '402')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '402') THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$nx_r1_aller$;
