-- =============================================================================
-- Migration : courroie d'accessoire (gamme 10), texte servi de la page gamme R1 corrigé (mandat PJ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 10, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 10, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrages et délais sans deux sources, « au meilleur prix », « premium »,
--    réponses coupées, noms de code affichés, mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PJ.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_courroie_d_accessoire_texte_corrige_mandat_pj.down.sql, à la main.
-- =============================================================================

DO $pj_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['d573f5d88480e54f516c7f31868f3ca8'];
  c_apres   constant text := '455a3e20eed2d025bc3f6c2a6563cae3';
  c_guide_avant constant text := '61317118fd600e4096aedb7da2121d03';
  c_guide_apres constant text := 'b88e6511b989b12d08f8e077fb68c050';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PJ courroie_accessoire R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pj_txt$<h2>Rôle</h2>
<p>La courroie d'accessoire transmet la force du moteur à l'alternateur et, selon la voiture, à la pompe de direction assistée, au compresseur de climatisation et à la pompe à eau.</p>
<p>Elle est souvent vendue sous le nom de courroie d'alternateur, de courroie de direction assistée ou de courroie poly-V. Son trajet dépend du moteur et des équipements : partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir une courroie différente si leur moteur ou leurs équipements ne sont pas les mêmes.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les courroies prévues pour ce véhicule s'affichent.</li>
<li><strong>Les équipements</strong> : avec ou sans climatisation, le trajet change et la courroie aussi.</li>
<li><strong>Le nombre de stries</strong> : comptez-les sur l'ancienne courroie. La neuve doit en avoir autant.</li>
<li><strong>La longueur</strong> : elle suit les lettres PK dans la référence. Par exemple, 6PK1570 veut dire 6 stries et 1 570 mm.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de courroies d'accessoire</h2>
<ul>
<li><strong>Courroie striée, ou poly-V</strong> : c'est la plus courante. Ses stries se placent dans les gorges des poulies.</li>
<li><strong>Courroie trapézoïdale</strong> : plus étroite et plus haute, elle équipe surtout des voitures anciennes.</li>
<li><strong>Courroie élastique</strong> : elle se monte sans tendeur, avec un outil de pose spécial. Elle ne remplace pas une courroie classique.</li>
<li><strong>Courroie pour alterno-démarreur</strong> : sur certaines voitures hybrides légères, elle sert aussi à démarrer le moteur.</li>
<li><strong>Kit de courroie d'accessoire</strong> : il réunit la courroie et des galets. Lisez le contenu exact dans la fiche du produit.</li>
</ul>
<p>Ne la confondez pas avec la <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a>, qui est dentée et commande l'arbre à cames. Pour en savoir plus, lisez la <a href="/reference-auto/courroie-d-accessoire">définition de la courroie d'accessoire</a>.</p>

<h2>Quel est le prix d'une courroie d'accessoire ?</h2>
<p>Le prix dépend du véhicule, de la taille de la courroie, de la marque et du contenu : courroie seule ou kit avec les galets. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès à la courroie. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de courroies d'accessoire en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des courroies ContiTech, Dayco, Gates, Hutchinson, MGA ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Tendeur et galets</strong> : faites-les contrôler avec la courroie. Un galet abîmé peut user la courroie neuve. Prévoyez au besoin un <a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">galet tendeur</a>, un <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur</a> ou une <a href="/pieces/poulie-d-alternateur-1108.html">poulie d'alternateur</a>.</li>
<li><strong>Courroie cassée</strong> : ne roulez pas. La batterie ne se recharge plus, la direction peut devenir très dure et le moteur peut surchauffer. Faites remorquer la voiture.</li>
<li><strong>Fuite d'huile ou de liquide</strong> : faites-la réparer avant de monter la courroie neuve, sinon elle s'abîmera aussi.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée. Le ressort du tendeur est puissant : il se relâche lentement, avec l'outil prévu. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Moteur en marche</strong> : gardez les mains, les cheveux et les vêtements loin de la courroie et des poulies.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si la courroie est élastique ou difficile à atteindre.</li>
</ul>
<p>Pour reconnaître les signes d'alerte et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">conseils sur la courroie d'accessoire</a>.</p>

<h2>Commander votre courroie d'accessoire</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la courroie d'accessoire</h2>
<h3>La courroie d'alternateur est-elle la même pièce que la courroie d'accessoire ?</h3>
<p>Souvent, oui. Sur beaucoup de voitures, une seule courroie entraîne l'alternateur, la pompe de direction assistée et le compresseur de climatisation. Si votre voiture en a plusieurs, vérifiez dans la fiche du produit quels équipements la courroie entraîne.</p>
<h3>Faut-il acheter la courroie seule ou un kit avec les galets ?</h3>
<p>Un kit est utile si le tendeur ou les galets sont aussi à changer. S'ils sont en bon état, la courroie seule peut suffire. Lisez toujours le contenu exact dans la fiche du produit.</p>
<h3>Que veut dire 6PK1570 sur une courroie ?</h3>
<p>Le premier chiffre donne le nombre de stries, PK le profil et le dernier nombre la longueur en millimètres. Une courroie 6PK1570 a donc 6 stries et mesure 1 570 mm.</p>
<h3>Qu'est-ce qui fait varier le prix d'une courroie d'accessoire ?</h3>
<p>Le véhicule, la taille de la courroie, la marque et le contenu de l'offre font varier le prix : courroie seule ou kit avec les galets. En garage, la main-d'œuvre s'ajoute.</p>$pj_txt$,
    sg_title = 'Courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Courroie d''accessoire : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Courroie d''accessoire. Gates, Dayco. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '7' AND g.sg_pg_id = '10';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les courroies d''accessoire prévues pour lui.',
    r1s_safe_table_rows = $pj_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Équipements", "howToCheck": "Avec ou sans climatisation, la courroie peut être différente."}, {"element": "Nombre de stries", "howToCheck": "Comptez-les sur l'ancienne courroie : la neuve doit en avoir autant."}, {"element": "Longueur", "howToCheck": "Lisez-la après les lettres PK : 6PK1570 mesure 1 570 mm."}, {"element": "Tension", "howToCheck": "Tendeur automatique, réglage à la main ou courroie élastique : reprenez le même montage."}, {"element": "Contenu", "howToCheck": "Regardez si l'offre contient la courroie seule ou un kit avec les galets."}]$pj_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pj_txt$[{"a": "Souvent, oui. Sur beaucoup de voitures, une seule courroie entraîne l'alternateur, la pompe de direction assistée et le compresseur de climatisation. Si votre voiture en a plusieurs, vérifiez dans la fiche du produit quels équipements la courroie entraîne.", "q": "La courroie d'alternateur est-elle la même pièce que la courroie d'accessoire ?"}, {"a": "Un kit est utile si le tendeur ou les galets sont aussi à changer. S'ils sont en bon état, la courroie seule peut suffire. Lisez toujours le contenu exact dans la fiche du produit.", "q": "Faut-il acheter la courroie seule ou un kit avec les galets ?"}, {"a": "Le premier chiffre donne le nombre de stries, PK le profil et le dernier nombre la longueur en millimètres. Une courroie 6PK1570 a donc 6 stries et mesure 1 570 mm.", "q": "Que veut dire 6PK1570 sur une courroie ?"}, {"a": "Le véhicule, la taille de la courroie, la marque et le contenu de l'offre font varier le prix : courroie seule ou kit avec les galets. En garage, la main-d'œuvre s'ajoute.", "q": "Qu'est-ce qui fait varier le prix d'une courroie d'accessoire ?"}]$pj_txt$::jsonb,
    r1s_micro_seo_block = $pj_txt$<p>La courroie d'accessoire se choisit d'après le véhicule, sa motorisation exacte et ses équipements. Comparez ensuite le nombre de stries et la longueur avec ceux de l'ancienne courroie.</p>
<p>Ne la confondez pas avec la courroie de distribution, qui est dentée et commande l'arbre à cames.</p>$pj_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seules les courroies d''accessoire prévues pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'ContiTech, Dayco, Gates ou Hutchinson, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez aux galets',
    r1s_arg4_content = 'Le tendeur et les galets se contrôlent à chaque changement de courroie.'
   WHERE s.r1s_pg_id = '10';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10') THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (aller) : une autre colonne a changé';
  END IF;
END
$pj_r1_aller$;
