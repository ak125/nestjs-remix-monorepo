-- =============================================================================
-- Migration : pulseur d'air d'habitacle (gamme 2669), texte servi de la page gamme R1 corrigé (mandat PE)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 2669, 1 ligne : sg_content, sg_title, sg_title_draft, sg_descrip_draft
--               (sg_descrip relu, reste vide). Aucun DDL, aucun DELETE. Grand titre et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, marques absentes de la vente, classement de marques, page très courte ;
--    titre et description Google qui citent des marques absentes de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PE.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 du texte de départ. Déjà corrigé : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_pulseur_d_air_d_habitacle_texte_corrige_mandat_pe.down.sql, à la main.
-- =============================================================================

DO $pe_r1_aller$
DECLARE
  c_avant constant text := '507764089ba6a40b0b1d7031e3c1bb1c';
  c_apres constant text := '76426464d28ac68aca305fba9bedc4d4';
  v_texte text;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' FOR UPDATE;

  IF v_texte = c_apres THEN
    RAISE NOTICE 'mandat PE pulseur_air R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (aller) : texte (%) inattendu ; rien n''est écrit', v_texte;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pe_txt$<h2>Rôle du pulseur d'air d'habitacle</h2>
<p>Le pulseur d'air d'habitacle est le ventilateur qui envoie l'air vers les aérateurs de votre voiture : chauffage, climatisation ou air frais. On l'appelle aussi pulseur de chauffage, ventilateur d'habitacle ou moteur pulseur d'air.</p>
<p>Il compte aussi pour la sécurité : l'air soufflé sur le pare-brise retire la buée. Pour le vocabulaire, consultez la <a href="/reference-auto/pulseur-d-air-d-habitacle">définition du pulseur d'air d'habitacle</a>.</p>
<p>Ne le confondez pas avec le <a href="/pieces/ventilateur-de-refroidissement-508.html">ventilateur de refroidissement</a>, placé près du radiateur : celui-là refroidit le moteur.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux pulseurs d'air proches à l'œil peuvent avoir une turbine ou une prise différente. Sélectionnez votre véhicule, puis comparez la fiche du produit avec votre pièce :</p>
<ul>
<li><strong>Véhicule</strong> : marque, modèle, motorisation et année. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><strong>Climatisation</strong> : la pièce peut changer selon que la voiture a une climatisation ou non, et selon qu'elle est manuelle ou automatique.</li>
<li><strong>Turbine</strong> : même diamètre, même hauteur et même forme que sur votre pièce.</li>
<li><strong>Prise électrique</strong> : elle doit être la même que sur votre pièce.</li>
<li><strong>Tension et puissance</strong> : les mêmes valeurs que sur la pièce d'origine.</li>
</ul>

<h2>Types de pulseurs d'air d'habitacle</h2>
<p>Les pulseurs d'air se distinguent surtout par ce qui est livré avec le moteur :</p>
<ul>
<li><strong>Pulseur sans résistance</strong> : la résistance, qui règle la vitesse de l'air, est une pièce à part. Elle se change seule.</li>
<li><strong>Pulseur avec résistance ou module intégré</strong> : le réglage de la vitesse fait partie de l'ensemble. Si ce réglage est en panne, c'est l'ensemble qui se change.</li>
</ul>
<p>Lisez aussi sur la fiche si la turbine est montée sur le moteur.</p>

<h2>Quel est le prix d'un pulseur d'air d'habitacle ?</h2>
<p>Le prix d'un pulseur d'air d'habitacle dépend du véhicule, du type de climatisation, de la marque et de ce qui est livré : moteur seul, ou ensemble avec le module de réglage. Sélectionnez votre véhicule pour voir les prix des pièces proposées.</p>
<p>Si un garage fait le montage, la main-d'œuvre dépend surtout de l'accès au pulseur, plus ou moins facile selon la voiture.</p>

<h2>Les marques de pulseurs d'air d'habitacle en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des pulseurs d'air AVA Quality Cooling, Blue Print, Bosch, Febi, Nissens, NRF, Seim ou VDO. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Contrôles d'abord</strong> : vérifiez le fusible, le relais, la prise et la résistance. Une panne de l'un d'eux ressemble à une panne du pulseur.</li>
<li><strong>Filtre d'habitacle</strong> : un filtre bouché fait forcer le moteur. Prévoyez un <a href="/pieces/filtre-d-habitacle-424.html">filtre d'habitacle</a> neuf avec le pulseur.</li>
<li><strong>Turbine</strong> : protégez-la jusqu'au montage. Une turbine déformée fait du bruit.</li>
<li><strong>Airbag passager</strong> : le montage se fait dans la zone du tableau de bord. Coupez le contact, débranchez la batterie, respectez l'attente donnée par la notice et ne touchez pas aux fils de l'airbag.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si le pulseur est difficile à atteindre.</li>
</ul>
<p>Pour savoir où se trouve la pièce, la tester et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/pulseur-d-air-d-habitacle">conseils sur le pulseur d'air d'habitacle</a>.</p>

<h2>Commander votre pulseur d'air d'habitacle</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le pulseur d'air d'habitacle</h2>
<h3>Pulseur d'air ou résistance de pulseur : que faut-il commander ?</h3>
<p>Le pulseur souffle l'air, la résistance règle sa vitesse : commandez la pièce que le contrôle a désignée. Sur certaines voitures, les deux forment un seul ensemble.</p>
<h3>Pulseur de chauffage et pulseur d'air : est-ce la même pièce ?</h3>
<p>Oui, le même ventilateur sert au chauffage, à la climatisation et à l'air frais.</p>
<h3>Qu'est-ce qui fait varier le prix d'un pulseur d'air d'habitacle ?</h3>
<p>Le véhicule, le type de climatisation, la marque et la présence du module de réglage font varier le prix. Le filtre d'habitacle et la main-d'œuvre d'un garage s'y ajoutent.</p>$pe_txt$,
    sg_title = 'Pulseur d''air d''habitacle pour votre voiture | AutoMecanik',
    sg_descrip = NULL,
    sg_title_draft = 'Pulseur d''air d''habitacle pour votre voiture | AutoMecanik',
    sg_descrip_draft = 'Pulseur d''air d''habitacle, ou ventilateur de chauffage : rôle, types, compatibilité, marques et précautions. Sélectionnez votre véhicule.'
   WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669') THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (aller) : une autre colonne a changé';
  END IF;
END
$pe_r1_aller$;
