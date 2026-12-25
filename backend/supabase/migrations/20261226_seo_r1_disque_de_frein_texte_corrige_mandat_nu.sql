-- =============================================================================
-- Migration : disque de frein, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 82, 1 ligne : sg_content, sg_descrip, sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main (« dès 31€ » compris), chiffres et promesses sans source,
--    éloges de marques, marque non vendue (Valeo), lien « tambour de frein » qui menait aux mâchoires.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : affichées sur la page et en vente
--    au 25 déc. 2026, par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Précautions : fiche WIKI disque-de-frein et captures, deux éditeurs, ou « Selon … ».
-- À GARDER MOT POUR MOT : « Un disque usé », « Sa durée de vie moyenne est » et la question
--    « Qu'est-ce qui fait varier le prix d'un disque de frein ? » : la page les cherche (#2210).
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_disque_de_frein_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_disque_de_frein_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_disque_de_frein_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_disque_de_frein_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('19', '82', 'b0d97e77019bded9f150cd61a6139dfe', '9ac4a2196b996d24cc30e0046b40aa59',
     $nu_txt$<h2>Disque de frein voiture : son rôle</h2>
<p>Le <strong>disque de frein</strong> tourne avec la roue. Au freinage, les plaquettes le serrent et la roue ralentit. Ce frottement chauffe le disque et l'use, comme les plaquettes.</p>
<p>Un disque usé freine moins bien, et un disque voilé peut faire vibrer le volant ou la pédale. Sa durée de vie moyenne est variable : elle dépend de la conduite, de la charge et des trajets.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Partez toujours du véhicule, jamais de l'apparence du disque.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les disques prévus pour ce véhicule s'affichent.</li>
<li><strong>L'essieu</strong> : avant ou arrière.</li>
<li><strong>Les dimensions</strong> : comparez le diamètre et la hauteur de l'ancien disque avec ceux de la fiche du produit.</li>
<li><strong>La piste ABS</strong> : certains disques portent l'anneau lu par le capteur de l'ABS. Vérifiez si votre voiture en demande un.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de disque de frein : plein, ventilé, percé ou rainuré</h2>
<ul>
<li><strong>Disque plein</strong> : le modèle simple, d'un seul bloc.</li>
<li><strong>Disque ventilé</strong> : des canaux d'air dans son épaisseur le refroidissent mieux.</li>
<li><strong>Disque percé</strong> : de petits trous traversent sa surface de freinage.</li>
<li><strong>Disque rainuré</strong> : des rainures sont creusées dans sa surface de freinage.</li>
<li><strong>Disque revêtu</strong> : une couche le protège de la rouille.</li>
</ul>
<p>Gardez le type prévu pour votre voiture. Pour comparer les disques, consultez notre <a href="/blog-pieces-auto/guide-achat/disque-de-frein">guide d'achat du disque de frein</a> et la <a href="/reference-auto/disque-de-frein">définition du disque de frein</a>.</p>
<p>Ne confondez pas le disque avec la <a href="/pieces/plaquette-de-frein-402.html">plaquette de frein</a>, qui frotte contre lui, ni avec le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a>, un système fermé qui contient des <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>.</p>

<h2>Quel est le prix d'un disque de frein ?</h2>
<p>Le prix dépend du véhicule, de l'essieu, du type de disque et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. Regardez s'il est donné pour un disque ou pour deux.</p>
<p>Pour un remplacement en garage, les plaquettes neuves et la main-d'œuvre s'ajoutent au prix des deux disques. Demandez un devis qui sépare ces montants.</p>

<h2>Marques de disque de frein en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des disques ATE, Bosch, Brembo, Ferodo, TRW ou Zimmermann. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Toujours par deux</strong> : les deux disques d'un même essieu se remplacent ensemble. Sinon, le freinage est déséquilibré et la voiture peut tirer d'un côté.</li>
<li><strong>Avec des plaquettes neuves</strong> : les anciennes ont pris la forme de l'ancien disque.</li>
<li><strong>Homologation</strong> : choisissez un disque homologué ECE R90 et prévu pour votre voiture.</li>
<li><strong>Épaisseur minimale</strong> : elle est gravée sur le disque (MIN TH). Selon ATE, un disque plus mince peut casser : ne roulez pas avec.</li>
<li><strong>Étrier resté serré</strong> : il fait surchauffer le disque. Faites-le contrôler avant de poser des disques neufs.</li>
<li><strong>Poussière de frein</strong> : elle est nocive. Ne la soufflez pas à l'air comprimé.</li>
<li><strong>Montage</strong> : suivez la notice du constructeur et gardez disques et plaquettes sans huile ni graisse. Pompez la pédale jusqu'à ce qu'elle soit ferme avant de rouler.</li>
<li><strong>Premiers trajets</strong> : des disques neufs freinent moins bien au début. Roulez moins vite et évitez les freinages brusques.</li>
<li><strong>Travail sur les freins</strong> : une erreur peut faire perdre tout le freinage. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/disque-de-frein">conseils sur le disque de frein</a>.</p>

<h2>Commander vos disques de frein</h2>
<p>Sélectionnez votre véhicule, choisissez l'essieu, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>À voir aussi pour les freins : l'<a href="/pieces/etrier-de-frein-78.html">étrier de frein</a> et le <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a>.</p>

<h2>Questions fréquentes sur le disque de frein</h2>
<h3>Les plaquettes se remplacent-elles avec les disques ?</h3>
<p>Oui. Des disques neufs demandent des plaquettes neuves, car les anciennes ont pris la forme de l'ancien disque.</p>
<h3>Disque plein ou ventilé : lequel choisir ?</h3>
<p>Celui que le constructeur a prévu pour votre voiture. Sélectionnez votre véhicule, puis l'essieu, et regardez le type sur la fiche du produit.</p>
<h3>Faut-il acheter un ou deux disques ?</h3>
<p>Deux, pour le même essieu. Vérifiez sur la fiche si le produit contient un disque ou la paire avant de choisir la quantité.</p>
<details><summary>Qu'est-ce qui fait varier le prix d'un disque de frein ?</summary>
<p>Le véhicule, l'essieu, les dimensions, le type de disque et la marque. Comparez toujours pour la même quantité : un disque seul ou la paire.</p>
</details>
$nu_txt$,
     'Disques de frein : sélectionnez votre véhicule | AutoMecanik',
     'Disque de frein avant ou arrière, plein ou ventilé : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.',
     'Disque de frein | Brembo, ATE, TRW, Bosch | AutoMecanik',
     'Disque de frein avant ou arrière, plein ou ventilé : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_disque_de_frein_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_disque_de_frein_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU disque_de_frein (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_disque_de_frein_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_disque_de_frein_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_disque_de_frein_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_disque_de_frein_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU disque_de_frein (aller) : une autre colonne a changé';
  END IF;
END
$nu_disque_de_frein_aller$;
