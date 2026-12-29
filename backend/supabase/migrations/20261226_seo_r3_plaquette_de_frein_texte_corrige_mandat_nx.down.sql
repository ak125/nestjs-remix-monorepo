-- =============================================================================
-- Retour de 20261226_seo_r3_plaquette_de_frein_texte_corrige_mandat_nx.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Les deux clés Google ajoutées sont retirées de skp_seo_brief.

DO $nx_plaquette_de_frein_r3_retour$
DECLARE
  v_total  constant integer := 12;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nx_plaquette_de_frein_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nx_plaquette_de_frein_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('292', '402', 'S1', 'd38d2066f27231485318a062430b8d3a', 'f53ee324e72d620328e014de0ac882f6',
     'Fonction des plaquettes de frein :',
     $nx_txt$La plaquette de frein est la garniture de friction pressée contre le disque par l'étrier hydraulique pour ralentir le véhicule de manière progressive et répétable.<br><br><b>Composition :</b> un support métallique + une garniture de friction collée ou rivetée. L'épaisseur minimale de la garniture est de 2 mm — en dessous, le freinage est dangereux.<br><b>Types de garnitures :</b><br><ul><li><b>Organiques :</b> souples, silencieuses, usure plus rapide — adaptées à la conduite urbaine</li><li><b>Semi-métalliques :</b> bon compromis performance/durée — les plus répandues en première monte</li><li><b>Céramiques :</b> freinage stable à haute température, moins de poussière — véhicules sportifs ou haut de gamme</li></ul><b>Contrôle visuel :</b> l'épaisseur de la garniture est visible à travers l'ouverture de l'étrier sans démontage. Si la garniture est au niveau du témoin d'usure ou en dessous de 2-3 mm, le remplacement est immédiat.<br><br>Pièces liées : <b>Disques de frein (à contrôler systématiquement au changement de plaquettes)</b>, <b>Étrier de frein (presse les plaquettes contre le disque)</b>, <b>Flexible de frein #LinkGamme_83# (transmet la pression hydraulique à l'étrier)</b>, <b>Capteur d'usure (alerte quand la garniture atteint l'épaisseur minimale)</b>, <b>Liquide de frein (à purger si le circuit a été ouvert)</b>.$nx_txt$),
    ('294', '402', 'S2', '1ce937365875b21a64ac1c9b0745e45b', 'acb58e547951990ccda565b8e27290f4',
     'Quand changer les plaquettes de frein :',
     $nx_txt$Les <b>plaquettes de frein</b> sont à remplacer tous les 30 000 à 50 000 km environ.<br>Variable selon style de conduite, type de garniture et conduite urbaine vs route<br><b>Symptômes d'usure :</b><br>- Grincement métallique au freinage<br>- Témoin d'usure allume au tableau de bord<br>- Distance de freinage allongée$nx_txt$),
    ('conseil-402-S2_DIAG-1772763764725', '402', 'S2_DIAG', 'd4fc7de1b1a4a06a0c394fb4c9d82845', 'f22f78a067c6923950c28707e9e07c41',
     'Diagnostic rapide des plaquettes de frein :',
     $nx_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Grincement métallique au freinage</td><td>Usure normale de la garniture (kilométrage)</td><td>Inspection visuelle à travers la jante (épaisseur de garniture visible)</td></tr><tr><td>Témoin d'usure allume au tableau de bord</td><td>Freinage intensif répété (conduite urbaine, descentes prolongées)</td><td>Écouter un grincement métallique au freinage léger</td></tr><tr><td>Distance de freinage allongée</td><td>Usure mécanique progressive</td><td>Inspection visuelle à travers la jante (épaisseur de garniture visible)</td></tr></tbody></table>$nx_txt$),
    ('291', '402', 'S3', '28890a7738813481b4dc8bdac97e234c', 'd0bf08837d77fbf3bfedc181bf9adb79',
     'Comment choisir vos plaquettes de frein :',
     $nx_txt$Pour choisir les bons plaquette de frein pour votre véhicule :<br>- Essieu : avant (supporte 70% de l'effort de freinage) ou arrière (stabilité)<br>- Matériau : semi-métallique (polyvalent), céramique (silencieux, peu de poussière), organique (souple, confort)<br>- Dimensions et référence OE (spécifiques au véhicule et à l'étrier)<br>- Usage : standard (urbain/mixte 20-50 EUR/jeu), haute capacité (montagne 50-80 EUR), sport (80-120 EUR)<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/plaquette-de-frein">guide d'achat plaquette de frein</a> — comparatif marques, critères de choix et prix.</p>$nx_txt$),
    ('295', '402', 'S4_DEPOSE', 'e42ab4b89636acb0618db20789d39304', '502389ff2040b569ff673191ed4d9333',
     'Procédure de remplacement des plaquettes de frein :',
     $nx_txt$<b>1.</b> Desserrez les boulons de roue, levez et calez le véhicule sur chandelles.<br><b>2.</b> Démontez la roue.<br><b>3.</b> Retirez les vis ou clips de maintien des plaquettes.<br><b>4.</b> Repoussez le piston de l'étrier à l'aide d'un repousse-piston (vérifiez le niveau de liquide de frein au fur et à mesure).<br><b>5.</b> Déclipsez ou dévissez l'étrier et suspendez-le sans tendre le flexible de frein.<br><b>6.</b> Retirez les anciennes plaquettes et nettoyez le support d'étrier au nettoyant frein.$nx_txt$),
    ('296', '402', 'S4_REPOSE', 'efe41537e2642cf85c24fe345c9af354', 'ba906bbea1398c44caa5bf794b144756',
     'Remontage des plaquettes de frein : procédure complète',
     $nx_txt$<p>Le remontage des plaquettes de frein conditionne directement la sécurité au freinage. Après avoir nettoyé l'étrier et repris les pistons, chaque étape de remise en place doit être effectuée avec soin : un mauvais sens de montage, un piston non remis en position ou une pédale non purgée peuvent conduire à une défaillance du freinage. Remplacer systématiquement par essieu complet — les 4 plaquettes d'un même essieu simultanément.</p>
<ol>
<li><strong>Contrôler l'état des disques avant remontage</strong> — Inspecter les <b>disques de frein</b> gauche et droit : présence de rainures profondes, de traces bleues thermiques ou d'épaisseur sous le seuil minimal gravé sur la tranche. Des plaquettes neuves montées sur des disques usés ne freinent pas correctement et s'usent prématurément. Remplacer les disques si nécessaire.</li>
<li><strong>Vérifier l'état des étriers</strong> — Contrôler que les <b>étriers de frein</b> ne sont pas grippés et que les pistons se rétractent librement. Nettoyer les glissières de guidage des plaquettes à la brosse métallique. Un étrier grippé génère une usure dissymétrique et surchauffe la plaquette intérieure.</li>
<li><strong>Nettoyer le système et repousser les pistons</strong> — Dépoussiérer l'ensemble du système de freinage avec un <b>nettoyant frein</b> dégraissant. Repousser le(s) piston(s) de l'<b>étrier</b> à l'aide d'un repousse-piston, après avoir ouvert légèrement le bocal de liquide de frein pour éviter le débordement.</li>
<li><strong>Monter les nouvelles plaquettes</strong> — Insérer les <b>plaquettes de frein neuves</b> dans les glissières de l'étrier en respectant scrupuleusement le sens de montage (flèche ou marquage « R » côté rotation du disque). Vérifier que les ressorts anti-vibration et les cales anti-bruit sont correctement positionnés.</li>
<li><strong>Remplacer les accessoires et témoins d'usure</strong> — Changer systématiquement les <b>accessoires de plaquettes</b> (ressorts, clips de retenue) et les <b>témoins d'usure</b> gauche et droit. Brancher les connecteurs des témoins d'usure avant de refermer l'étrier.</li>
<li><strong>Graisser et remonter l'étrier</strong> — Appliquer de la graisse haute température sur les vis de colonette et les points de contact des glissières (jamais sur la piste du disque ni sur la garniture). Repositionner l'<b>étrier de frein</b> sur les plaquettes et serrer les boulons au couple prescrit (généralement 25 à 35 Nm selon modèle).</li>
<li><strong>Remonter la roue</strong> — Remettre la roue en place et serrer les écrous à la croix au couple constructeur (généralement 110 à 130 Nm). Rebrancher la <b>batterie</b> si elle avait été déconnectée pour réinitialiser le témoin ABS.</li>
<li><strong>Pomper la pédale et descendre le véhicule</strong> — Avant de descendre le véhicule, pomper plusieurs fois la <b>pédale de frein</b> jusqu'à ce qu'elle soit ferme et résistante. Les pistons de l'étrier reprennent leur position de travail au contact des nouvelles plaquettes. Descendre le véhicule et resserrer les écrous de roue au couple après remontage du véhicule au sol.</li>
<li><strong>Rodage sur les 200 premiers kilomètres</strong> — Effectuer 5 à 6 freinages progressifs de 80 km/h à 30 km/h en laissant les disques refroidir entre chaque décélération. Éviter tout freinage d'urgence pendant le rodage : la surface de contact entre la garniture et le disque doit se former progressivement. Contrôler le bon fonctionnement du système de freinage.</li>
</ol>$nx_txt$),
    ('083ca3bd-1ba3-454b-988e-c6d25a5c429f', '402', 'S5', '4fdde606ee9df85c44db44694185f8ed', 'f01b0c38ec2669c8a96218cdfe8fbc00',
     'Erreurs à éviter avec les plaquettes de frein :',
     $nx_txt$- Commander pour le mauvais essieu (avant ≠ arrière)<br>- Mélanger des garnitures de matériaux différents sur un même essieu<br>- Oublier de contrôler l'état des disques au changement de plaquettes<br>- Choisir uniquement sur le prix sans vérifier marque et qualité<br>- Ne pas respecter la période de rodage (200 km de freinage progressif)$nx_txt$),
    ('b0f760c7-7d42-45f4-8148-3b87fdccec48', '402', 'S6', 'e53757c0b58db9b414228f24c1efab15', 'ebd946f79e00339af71326a37c69ccee',
     'Vérifications après remplacement des plaquettes de frein',
     $nx_txt$<p>Après avoir remplacé vos plaquettes de frein, ces vérifications techniques sont indispensables avant toute reprise de la route. Un contrôle rigoureux garantit l'efficacité du freinage et évite tout incident.</p>
<ul>
<li><strong>Pomper la pédale avant de démarrer</strong> — Appuyer et relâcher la pédale de frein 5 à 8 fois jusqu'à ce qu'elle soit ferme et ne descende plus. Si la pédale reste molle ou descend jusqu'au plancher, le circuit hydraulique est mal purgé ou il y a une fuite à inspecter immédiatement.</li>
<li><strong>Contrôler le niveau du liquide de frein</strong> — Vérifier le niveau dans le bocal après avoir repoussé les pistons (le niveau remonte). S'il déborde, retirer l'excédent. Le niveau doit se situer entre MIN et MAX.</li>
<li><strong>Vérifier l'absence de bruit au premier démarrage</strong> — Rouler doucement à 5 km/h et freiner légèrement. Aucun grincement métallique ne doit être audible. Un léger sifflement initial (1-2 frenages) est normal avec des plaquettes neuves.</li>
<li><strong>Contrôler qu'aucune fuite hydraulique n'est présente</strong> — Inspecter visuellement les flexibles, l'étrier et les raccords après le premier trajet. Toute trace humide ou colorée signe une fuite à traiter avant de rouler.</li>
<li><strong>Contrôle visuel des boulons d'étrier</strong> — Vérifier visuellement que les boulons de guidage de l'étrier sont bien en place et serrés. Un étrier mal fixé provoque des vibrations au freinage et peut se bloquer.</li>
<li><strong>Respecter le rodage sur 200 km</strong> — Durant les 200 premiers kilomètres, éviter tout freinage d'urgence. La garniture neuve doit se "roder" progressivement contre le disque pour atteindre sa pleine capacité de friction. En cas de freinage trop violent avant rodage, les plaquettes peuvent se vitrifier.</li>
<li><strong>Re-contrôler les couples de serrage après 50 km</strong> — Après le premier rodage, vérifier le serrage des boulons de roue à la clé dynamométrique au couple constructeur.</li>
<li><strong>Vérifier l'absence de tirage latéral au freinage</strong> — Sur une route droite et dégagée, freiner progressivement. Le véhicule ne doit pas dévier d'un côté. Un tirage signale un étrier grippé ou des plaquettes déséquilibrées entre les deux côtés de l'essieu.</li>
</ul>$nx_txt$),
    ('conseil-402-S_GARAGE-1772763764726', '402', 'S_GARAGE', '91064a9c8a81f205cd5545e8c929ec63', '9a6df1958dccf0858a64caffcf26f34b',
     'Quand confier le remplacement des plaquettes de frein à un professionnel :',
     $nx_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (5 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$nx_txt$),
    ('297', '402', 'S7', '99d46565fafde8e6bf12a2433aee3e50', '251f3de0135f0449047d27244c67c5da',
     'Pièces à contrôler et à remplacer avec les plaquettes de frein :',
     $nx_txt$<p>Le remplacement des plaquettes de frein impose un contrôle systématique des éléments associés. Négliger ces vérifications peut compromettre l'efficacité du freinage et réduire la durée de vie des plaquettes neuves.</p>

<h3>Disques de frein — contrôler, remplacer si usés</h3>
<p>Les plaquettes et les disques s'usent ensemble. Une garniture neuve en NAO, composite ou céramique appliquée sur un disque rainuré, voilé ou sous l'épaisseur minimale ne freine pas efficacement et s'use prématurément. Mesurez l'épaisseur résiduelle au pied à coulisse : si elle approche la cote mini gravée sur le disque, remplacez disques et plaquettes ensemble. Les disques certifiés <strong>ECE R90</strong> garantissent des performances de freinage homologuées conformes à l'équipement d'origine.</p>

<h3>Étrier de frein — inspection des pistons et joints</h3>
<p>Un étrier grippé ou un piston bloqué use la plaquette neuve de manière asymétrique en quelques milliers de kilomètres. Lors du démontage, vérifiez que les pistons coulissent librement. Inspectez les joints d'étanchéité en EPDM ou HNBR : toute trace de fuite de liquide de frein indique un joint défaillant à remplacer. Ne jamais utiliser une pince-étau pour repousser un piston — risque de déchirure du joint.</p>

<h3>Capteur d'usure — inclus ou séparé selon modèle</h3>
<p>Certaines plaquettes sont livrées avec un capteur d'usure intégré. Si votre véhicule est équipé d'un voyant d'usure, le capteur doit être remplacé en même temps que les plaquettes — notamment s'il a déclenché l'alerte. Vérifiez la compatibilité du capteur avec votre modèle de plaquette et le câblage côté véhicule.</p>

<h3>Flexible de frein — inspection visuelle</h3>
<p>Un flexible craquelé, gonflé ou dont la paroi interne est collapsée peut agir comme un clapet unidirectionnel : l'étrier reste partiellement fermé sur le disque après relâchement de la pédale. Ce phénomène use les plaquettes neuves rapidement et surchauffe le circuit de freinage. Remplacez tout flexible présentant des craquelures ou un gonflement visible.</p>

<h3>Liquide de frein — purge si circuit ouvert</h3>
<p>Si le circuit hydraulique a été ouvert lors du remplacement, purgez le circuit après remontage. Un liquide de frein dégradé par l'humidité a un point d'ébullition abaissé dangereux sous forte sollicitation. Profitez du remplacement pour vérifier la teneur en eau avec un hygromètre brake fluid.</p>

<p><em>Conseil atelier : lors du remplacement des plaquettes, graissez les zones de contact entre la plaquette et l'étrier (jamais les surfaces de friction) avec une graisse haute température. Un grincement de plaquettes neuves est souvent dû à l'absence de graisse sur les coulisseaux.</em></p>$nx_txt$),
    ('4213a26a-8aa2-4440-9228-c9b68ea84759', '402', 'S8', '93fe8560721a1c0763f24aec81b57209', 'c6ff7ec7e56365142610444f9bd1e2bb',
     'Questions fréquentes sur les plaquettes de frein :',
     $nx_txt$<details><summary><b>Faut-il changer les 4 plaquettes en même temps ?</b></summary><p>On remplace les plaquettes par essieu (les 2 de l'essieu avant ou les 2 de l'essieu arrière). Il n'est pas nécessaire de changer avant et arrière simultanément sauf si les deux sont usés.</p></details>

<details><summary><b>Plaquettes céramiques ou semi-métalliques ?</b></summary><p>Les céramiques sont plus silencieuses et génèrent moins de poussière de frein (avantage sur les jantes claires). Les semi-métalliques offrent un meilleur mordant à haute température (sport, montagne). Pour un usage urbain standard, les deux conviennent. Évitez de mixer les deux matériaux sur le même essieu.</p></details>

<details><summary><b>Combien de temps durent les plaquettes ?</b></summary><p>Entre 30 000 et 50 000 km en usage mixte. En conduite urbaine intensive, l'usure peut être plus rapide (nombreux freinages courts). Le témoin d'usure (voyant tableau de bord ou grincement métallique) signale le seuil minimal d'épaisseur à 3 mm.</p></details>

<details><summary><b>Peut-on changer ses plaquettes soi-même ?</b></summary><p>Le remplacement est accessible à un bricoleur équipé, mais le freinage est un élément de sécurité critique. Vérifiez les couples de serrage dans la documentation constructeur. En cas de doute, confiez le montage à un professionnel. Prévoyez 200 km de rodage à vitesse modérée après montage.</p></details>

<details><summary><b>Qu'est-ce que les plaquettes NAO ?</b></summary><p>NAO (Non-Asbestos Organic) désigne les plaquettes à garniture organique sans amiante — le standard actuel. Elles combinent des fibres (aramide, verre, acier) liées à une résine. Elles sont silencieuses, douces pour les disques et adaptées à l'usage quotidien. Moins performantes sous très haute température que les semi-métalliques.</p></details>

<details><summary><b>Qu'est-ce que la norme ECE R90 pour les plaquettes de frein ?</b></summary><p>La norme ECE R90 est la certification européenne obligatoire pour les plaquettes de remplacement. Elle garantit que les performances de freinage (distance d'arrêt, comportement thermique, durée de vie) sont équivalentes à celles des plaquettes d'origine constructeur. Exigez cette certification pour toute plaquette de remplacement.</p></details>

<details><summary><b>Pourquoi les joints d'étrier sont-ils importants lors du montage des plaquettes ?</b></summary><p>Lors du repousse des pistons d'étrier pour monter les nouvelles plaquettes (plus épaisses), les joints en EPDM ou HNBR peuvent être sollicités. Un joint abîmé laisse fuir le liquide de frein. Utilisez toujours un outil dédié (pas de pince-étau) et inspectez visuellement les joints au démontage.$nx_txt$),
    ('298', '402', 'META', '2d86d22fa7f2df5206138727ba97bf13', 'c0da5cdfeb940372a45829d92efeec5a',
     'Consulter nos articles sur les plaquettes de frein :',
     '-&nbsp;<b><a href="/blog/articles/changer-vos-plaquettes-de-frein-golf-4-1-9-tdi-8.html">Changer vos plaquettes de frein Golf 4 1.9 TDI</a></b>.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 3 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nx_plaquette_de_frein_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3 AND p.skp_pg_id = 402;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN
    RAISE NOTICE 'mandat NX plaquette_de_frein_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '5d0725f4e28020cca8312da3c8e6fe3f' THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '5d0725f4e28020cca8312da3c8e6fe3f' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nx_plaquette_de_frein_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nx_plaquette_de_frein_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nx_plaquette_de_frein_r3_retour)) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, absentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief - 'meta_title' - 'meta_description'
   WHERE p.skp_id = 3 AND p.skp_pg_id = 402
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '5d0725f4e28020cca8312da3c8e6fe3f';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3)
     OR '55a54008ad1ba589aa210d2629c1df41' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 3) THEN
    RAISE EXCEPTION 'mandat NX plaquette_de_frein_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$nx_plaquette_de_frein_r3_retour$;
