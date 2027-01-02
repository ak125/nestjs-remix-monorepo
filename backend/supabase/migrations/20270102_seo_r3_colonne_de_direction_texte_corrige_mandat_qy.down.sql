-- =============================================================================
-- Retour de 20270102_seo_r3_colonne_de_direction_texte_corrige_mandat_qy.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- CONTENU : ce retour remet l'état laissé par le groupe 50, pas l'ancien conseil dangereux. La colonne reste confiée à un atelier,
--    avec l'arrêt et le remorquage en cas de jeu, de point dur, de bruit ou de voyant.
--    Il remet aussi des défauts anciens que le groupe 50 n'a pas corrigés : kilométrage, angles et marques sans source.
--    Ne pas lancer ensuite le retour du groupe 50 : c'est lui qui remet l'ancien conseil dangereux.
--    À lancer seulement avec l'accord de Marwane.
-- RETOUR EXACT : voir l'essai sur base jetable dans le rapport du mandat.

DO $qy_colonne_direction_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1). NULL vaut chr(2) : il ne se confond pas avec un texte vide.
  CREATE TEMP TABLE qy_colonne_direction_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qy_colonne_direction_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('549', '1211', 'S1', 'fd3b4e60c1ae4f8ca2ace901dcff11d5', 'e048b640746b5af6cc74168f105ebe72',
     'Avant de commencer',
     $qy_txt$La <b>colonne de direction</b> est située entre le volant et la <b>crémaillère de direction</b> son rôle et de transmettre le mouvement de rotation appliquée par le conducteur à la crémaillère qui va permettre l'actionnement des <b><a href="/pieces/barre-de-direction-285.html">barres de direction</a></b> en translation droite ou gauche pour le braquage des roues.<br>La <b>colonne de direction</b> est constituée d'un axe guidé à l'intérieur d'un fourreau, solidaire du volant. A l'extrémité inférieure la <b>colonne de direction</b> est liée à un cardan #LinkGamme_13# pour autoriser le renvoi d'angle à l'entrée de la <b>crémaillère de direction</b>.<br>La <b>colonne de direction</b> possède plusieurs autres fonctions dans un véhicule&nbsp;:<br>- Support des commandes au volant&nbsp;(<b><a href="/pieces/commande-d-eclairage-809.html">commande d'éclairage</a></b> et <b><a href="/pieces/commande-d-essuie-glace-751.html">commandes d'essuie-glace</a></b>).<br>- Support pour les habillages de protection.<br>- Elle intègre le&nbsp;<b><a href="/pieces/neiman #LinkGamme_1367#-1367.html">neiman</a></b> et le dispositif de réglage en hauteur et en longueur du volant.<br>- Sur les nouvelles voitures aussi la <b>colonne de direction</b> comporte aussi le capteur de couple&nbsp;et le capteur d'angle&nbsp;pour l'assistance de direction.<br>- Pour les véhicules à système de <b>direction assistée électriques</b> le&nbsp;moteur électrique&nbsp;est souvent monté sur la <b>colonne de direction</b>.<br><br><a href="/reference-auto/colonne-de-direction">En savoir plus : colonne de direction — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-colonne-de-direction">Bruit Colonne de direction : causes et diagnostic</a></p>$qy_txt$),
    ('551', '1211', 'S2', 'b9fcf71f97cbb37700b599ba33f4f332', '2d9d8d5f0908159802e747e0e5622b28',
     'Quand changer les colonne de direction :',
     $qy_txt$En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.<br><b>Symptômes d'usure :</b><br>- Jeu important du volant vertical ou latéral<br>- Craquements ou bruits secs en tournant le volant<br>- Volant qui ne revient pas seul après un virage<br>- Bruits de frottement dans la colonne<br>- Voyant direction assistée allume<br>- Sensation de points durs en tournant
<p>Un jeu vertical ou latéral du volant est le signe le plus fréquent d'usure de la colonne — ne pas confondre avec un jeu de crémaillère.</p>
<p>Le voyant direction assistée allume peut indiquer un problème électrique dans la colonne et non dans la pompe.</p>
<p>Si le volant ne revient pas seul après un virage, la colonne est probablement grippée ou le cardan interne est usé.</p>$qy_txt$),
    ('conseil-1211-S3-1771439204053', '1211', 'S3', '856f4845c908c86b0cfbe2f553bcb5b4', '95e88263689a93411e2b9540915344ae',
     'Comment choisir vos colonne de direction :',
     $qy_txt$<p>La colonne de direction est une pièce de sécurité active : un jeu excessif ou un grippage impacte directement la précision de braquage, notamment aux vitesses autoroutières. La sélection doit prendre en compte le type de direction (mécanique, assistée hydraulique, assistée électrique EPAS) car ces trois technologies utilisent des colonnes structurellement différentes et incompatibles.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><b>Type de direction assistée : mécanique, hydraulique ou électrique (EPAS) —</b> La colonne pour direction mécanique est une pièce purement mécanique sans composant électronique. La colonne pour direction hydraulique comporte des raccords de fixation différents. La colonne EPAS intègre un moteur électrique et un capteur de couple — absents d'une colonne mécanique. Ces trois types sont incompatibles entre eux.</li>
  <li><b>Colonne fixe ou à réglage (inclinable/télescopique) —</b> Les véhicules avec réglage de volant utilisent une colonne articulée avec mécanisme de blocage par came ou crémaillère. Remplacer une colonne articulée par une colonne fixe supprime les réglages d'ergonomie et peut nécessiter une adaptation des fixations.</li>
  <li><b>Cardan de direction intermédiaire : angle et longueur —</b> La colonne est reliée à la crémaillière par un cardan dont l'angle de travail (généralement 5° à 25°) détermine le type de joint compatible. Faites relever l'angle par l'atelier avant la commande si le cardan est à remplacer séparément.</li>
  <li><b>Capteur de couple et d'angle intégré (colonnes EPAS) —</b> Ces capteurs doivent être compatibles avec le protocole CAN bus du véhicule. Après remplacement, une calibration du capteur d'angle est systématiquement requise avec un outil de diagnostic constructeur ou multimarque.</li>
  <li><b>Coussinet de palier de colonne —</b> Les bruits de frottement en tournant le volant proviennent fréquemment d'un coussinet de palier plastique usé plutôt que de toute la colonne. Vérifier si ce coussinet est disponible séparément avant de commander une colonne complète.</li>
  <li><b>Compatibilité airbag et commodos —</b> La colonne supporte la bague de contact tournante (relais spiralé) de l'airbag conducteur et les connecteurs des commodos. La colonne de remplacement doit avoir les mêmes points d'ancrage pour ces équipements — vérifier la liste des options du véhicule.</li>
  <li><b>Visserie du cardan (boulon auto-freiné) —</b> Le boulon de serrage du cardan sur la crémaillière est généralement à usage unique. Vérifier si le kit inclut cette visserie ou si elle est à commander séparément.</li>
</ul>

<h4>Marques de référence</h4>
<ul>
  <li><b>Premium :</b> Lemförder (ZF), TRW — pièces de sécurité, OEM première monte</li>
  <li><b>Standard :</b> Febi Bilstein, Meyle, MOOG</li>
  <li><b>Budget :</b> Ridex, Topran — déconseillé sur pièce de sécurité</li>
</ul>$qy_txt$),
    ('552', '1211', 'S4_DEPOSE', '5587f5c0b03e80b7a695f589636a2c45', 'f87cde04ed7365ad84ca06c4bc517df8',
     'Démontage d''une colonne de direction :',
     $qy_txt$<p>Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié.</p>
<p class="text-sm mb-3">📖 Pour comprendre la pièce, lisez la <a href="/reference-auto/colonne-de-direction">fiche technique Colonne de direction</a>.</p>$qy_txt$),
    ('553', '1211', 'S4_REPOSE', '14295cc296473515997174b0f08ef217', '2d5e76fed23c94b1c8e9de790a8089a8',
     'Remontage d''une colonne de direction :',
     $qy_txt$<p>Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié.</p>
<p>Ne roulez pas si le voyant d'airbag ou de direction reste allumé. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.</p>$qy_txt$),
    ('conseil-1211-S5-1771439204117', '1211', 'S5', '1f030afa4cfa7544340a6edbceedd110', '239c3b81e9445e262ee310f4f53e34f7',
     'Erreurs à éviter avec les colonne de direction :',
     $qy_txt$<ul>
<li>Toucher au coussin gonflable ou au volant. Même batterie débranchée, ne touchez ni au coussin gonflable, ni à ses connecteurs, ni au volant pour le déposer. Confiez toute l'intervention à un professionnel formé à ce système.</li>
<li>Ne jamais forcer le volant au levier : vous risquez de casser le mécanisme de réglage en hauteur.</li>
<li>Oublier le recalibrage de l'angle volant après repose provoque un ESP défaillant et un voyant permanent.</li>
</ul>$qy_txt$),
    ('conseil-1211-S6-20260301', '1211', 'S6', '5ccd4ce5260a223d068765fd8d3a3dc7', '374dbdf9ca981a8ea5fd128584bf4eb0',
     NULL,
     $qy_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le remplacement de votre colonne de direction, l'atelier réalise ces contrôles avant de vous rendre la voiture. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.</p>

<ul>
  <li>L'atelier vérifie le serrage de l'accouplement cannelé entre la colonne et la crémaillière au couple prescrit. S'il reste un jeu axial ou angulaire, la voiture ne roule pas.</li>
  <li>L'atelier contrôle le centrage du volant, roues droites. S'il est décalé, ne roulez pas et ne démontez ni le volant ni l'airbag. Faites corriger le centrage par un professionnel formé.</li>
  <li>Si un témoin d'airbag ou de direction reste allumé, ne roulez pas et faites remorquer la voiture jusqu'à un atelier.</li>
  <li>L'atelier contrôle sur place, selon la procédure du véhicule, que le volant tourne sans craquement, point dur ni frottement. La voiture est calée dehors, loin des portes et des fenêtres, et personne n'est dessous ni près des roues. En cas de défaut, la voiture ne roule pas.</li>
  <li>L'atelier vérifie que le voyant de direction assistée s'éteint après le démarrage. S'il reste allumé ou s'il réapparaît, ne roulez pas et faites remorquer la voiture.</li>
  <li>Seul le professionnel réalise l'essai final, après tous les contrôles à l'arrêt, à faible vitesse et hors de la voie publique. Au premier défaut, la voiture reste immobilisée.</li>
</ul>

<p>Consultez également la page <a href="/reference-auto/colonne-de-direction">références colonne de direction</a> pour identifier la pièce compatible avec votre véhicule.</p>$qy_txt$),
    ('conseil-1211-S_GARAGE-1775230167930', '1211', 'S_GARAGE', '71ae03308c353e6564bf35e172fed6dd', '5214d5b37e810568cd91a3b936e1e5f1',
     'Quand confier le remplacement des colonne de direction à un professionnel :',
     $qy_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- La difficulté de remplacement est élevée (outillage spécifique requis)<br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$qy_txt$),
    ('554', '1211', 'S7', '6c137e0efae082558da76a4ffaa7f4b0', 'd5e81e0bc8f024cdd99482c3fa96b2d9',
     'Pièces à contrôler et à remplacer avec la colonne de direction',
     $qy_txt$<ul>
<li><strong><a href="/pieces/cremailliere-de-direction-286.html">Crémaillère de direction</a></strong> : Si elle a du jeu, remplacer seulement la colonne ne corrigera pas une direction imprécise.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong></li>
<li><strong><a href="/pieces/rotule-de-direction-2066.html">Rotule de direction</a></strong></li>
<li><strong><span data-gamme-link="unresolved">Cardan intermédiaire de direction</span></strong> : À faire contrôler par l'atelier : usé, il donne les mêmes signes qu'une colonne abîmée.</li>
</ul>
<p>En cas de doute sur une de ces pièces, faites-la contrôler par un professionnel avant de reprendre la route.</p>$qy_txt$),
    ('conseil-1211-S8-1771439204165', '1211', 'S8', '660c1159de6f811e313796302ca0ffec', '596a1c04a34fb3c594e064e86a4076ad',
     'Questions fréquentes sur les colonne de direction :',
     $qy_txt$<details><summary><b>Colonne de direction OE ou adaptable ?</b></summary><p>Privilégiez l'OE ou l'échange standard. C'est une pièce de sécurité critique. Les copies peuvent avoir des jeux importants.</p></details>
<details><summary><b>Comment savoir si ma colonne de direction est usée ?</b></summary><p>Jeu vertical ou latéral du volant, craquements en tournant, bruits de frottement, direction assistée qui grogne. En cas de jeu, de point dur, de bruit suspect ou de voyant de direction allumé, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne faites pas d'essai pour reproduire le défaut.</p></details>
<details><summary><b>Tous les combien changer la colonne de direction ?</b></summary><p>Pas de périodicité fixe. Durée de vie très longue (200 000+ km). Remplacement uniquement en cas de défaut avéré.</p></details>
<details><summary><b>Peut-on changer la colonne de direction soi-même ?</b></summary><p>Non. Ne démontez pas la colonne vous-même. Le coussin gonflable peut se déclencher et une liaison de direction mal fixée peut céder. Confiez la dépose, la pose et les contrôles à un atelier qualifié. Un calibrage est nécessaire sur les véhicules récents.</p></details>
<details><summary><b>Quelle erreur éviter avec la colonne de direction ?</b></summary><p>Même batterie débranchée, ne touchez ni au coussin gonflable, ni à ses connecteurs, ni au volant pour le déposer. Confiez toute l'intervention à un professionnel formé à ce système. Faites recalibrer l'angle du volant par l'atelier après l'intervention.</p></details>$qy_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qy_colonne_direction_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qy_colonne_direction_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QY colonne_direction_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  -- Titre NULL au départ : contrôlé en clair, en plus de l'empreinte.
  IF EXISTS (SELECT 1 FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN ('conseil-1211-S6-20260301') AND c.sgc_title IS NULL) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3_retour : titre NULL attendu différent ; rien n''est écrit';
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qy_colonne_direction_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qy_colonne_direction_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_r3_retour)) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_r3_retour : une autre colonne a changé';
  END IF;
END
$qy_colonne_direction_r3_retour$;
