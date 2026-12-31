-- =============================================================================
-- Retour de 20261231_seo_r1_plaquette_de_frein_page_complete.sql : remet le titre et les textes précédents
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_gamme (sg_title_draft, sg_content), une ligne ; public.__seo_equip_gamme
--             (seg_content), quatre lignes : ATE, Bosch, Brembo, Febi. Les marques restent affichées.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE  : titre exact, md5 du texte et des quatre fiches.
--          Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $r1_402_complete_r$
DECLARE
  c_titre_avant constant text := 'Plaquettes de frein Bosch, TRW, Brembo, Ferodo | AutoMecanik';
  c_titre_apres constant text := 'Plaquette de frein | BOSCH, TRW, BREMBO | AutoMecanik';
  c_md5_avant   constant text := '3d927404d18044e41df20d5d4d890769';
  c_md5_apres   constant text := 'a8d86a36d689f8cf2e01e98945c70062';
  v_titre text;
  v_md5   text;
  v_avant integer;
  v_apres integer;
BEGIN
  CREATE TEMP TABLE r1_402_complete_r (id text PRIMARY KEY, marque text, md5_avant text, md5_apres text, texte text) ON COMMIT DROP;
  INSERT INTO r1_402_complete_r (id, marque, md5_avant, md5_apres, texte) VALUES
    ('2', '380', 'd41d8cd98f00b204e9800998ecf8427e', '5d30b1d0b329f800b37e82921400ea69', $t402$<b><a href="https://www.automecanik.com/pieces/plaquette-de-frein-402.html">Les plaquettes de frein ATE sont de qualité d'origine</a></b>, il vous propose des produits avec d'excellent coefficient de frottement qui garantissent votre sécurité.<br>$t402$),
    ('27', '730', 'd41d8cd98f00b204e9800998ecf8427e', 'e7ce85f549f6209c0a43c3a3d061e9cc', $t402$<b><a href="https://www.automecanik.com/pieces/plaquette-de-frein-402.html">Les plaquettes de frein Bosch</a></b> offrent une efficacité et unesécurité à chaque freinage grâce à lastabilité de leurs matériaux de friction qui garantissent une résistance extrêmeà l'usure.<br>$t402$),
    ('65', '810', 'd41d8cd98f00b204e9800998ecf8427e', '294e9be0e943f99ab96c2e0738a38371', $t402$<b><a href="https://www.automecanik.com/pieces/plaquette-de-frein-402.html">Lesplaquettes de frein Brembo</a></b><a href="https://www.automecanik.com/pieces/plaquette-de-frein-402.html"> sont de qualité d'origine</a> fabriquées avec lesmatériaux de friction de haute performance qui réduisent les distances defreinage pour une sécurité maximale du véhicule et augmente le confort deconduite.$t402$),
    ('122', '1780', 'd41d8cd98f00b204e9800998ecf8427e', '69fbb56e34048b65b36be97f540265eb', $t402$Les plaquettes de frein FEBI sont d'une grande fiabilité,leurs utilisations peuvent être faites sans rodage.$t402$);

  SELECT sg_title_draft, md5(sg_content) INTO STRICT v_titre, v_md5
    FROM public.__seo_gamme WHERE sg_id = '52' AND sg_pg_id = '402' FOR UPDATE;
  PERFORM 1 FROM public.__seo_equip_gamme WHERE seg_pg_id = '402' FOR UPDATE;
  SELECT count(*) FILTER (WHERE md5(e.seg_content) = t.md5_avant), count(*) FILTER (WHERE md5(e.seg_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM r1_402_complete_r t JOIN public.__seo_equip_gamme e ON e.seg_id = t.id AND e.seg_pm_id = t.marque AND e.seg_pg_id = '402';

  IF v_titre = c_titre_apres AND v_md5 = c_md5_apres AND v_apres = 4 THEN
    RAISE NOTICE 'r1_402_complete_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_titre IS DISTINCT FROM c_titre_avant OR v_md5 IS DISTINCT FROM c_md5_avant OR v_avant <> 4 THEN
    RAISE EXCEPTION 'r1_402_complete_r : titre, texte ou fiche de marque différent de l''attendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_equip_gamme e SET seg_content = t.texte
    FROM r1_402_complete_r t WHERE e.seg_id = t.id AND e.seg_pm_id = t.marque AND e.seg_pg_id = '402';
  UPDATE public.__seo_gamme
     SET sg_title_draft = c_titre_apres,
         sg_content = $t402$<h2>Rôle</h2>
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
<p>Choisissez parmi les plaquettes prévues pour votre voiture, selon votre usage. Pour aller plus loin, lisez la <a href="/reference-auto/plaquette-de-frein">définition de la plaquette de frein</a>.</p>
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
<p>Le véhicule, l'essieu, la garniture, la marque et le contenu du jeu. Comparez toujours pour le même essieu, avec ou sans accessoires.</p>$t402$
   WHERE sg_id = '52' AND sg_pg_id = '402';

  -- Relecture : un déclencheur de la base peut réécrire des accents.
  SELECT sg_title_draft, md5(sg_content) INTO STRICT v_titre, v_md5
    FROM public.__seo_gamme WHERE sg_id = '52' AND sg_pg_id = '402';
  SELECT count(*) INTO v_apres FROM r1_402_complete_r t
    JOIN public.__seo_equip_gamme e ON e.seg_id = t.id AND e.seg_pm_id = t.marque AND e.seg_pg_id = '402' AND md5(e.seg_content) = t.md5_apres;
  IF v_titre IS DISTINCT FROM c_titre_apres OR v_md5 IS DISTINCT FROM c_md5_apres OR v_apres <> 4 THEN
    RAISE EXCEPTION 'r1_402_complete_r : relecture non conforme ; rien n''est écrit';
  END IF;
END
$r1_402_complete_r$;
