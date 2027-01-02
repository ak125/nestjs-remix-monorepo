-- =============================================================================
-- Retour de 20270102_seo_r3_cremailliere_de_direction_texte_corrige_mandat_qx.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- CE RETOUR REMET LES TEXTES DU LOT DE SÉCURITÉ 49 (S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8), avec leur arrêt
--    et leur remorquage, et non les anciens passages dangereux. S1, S3, S5, S7 et S_GARAGE ne sont pas dans ce lot :
--    ils reviennent comme avant. Reviennent aussi des kilométrages sans source et le changement de pompe systématique.
--    À lancer seulement avec l'accord de Marwane.
-- RETOUR EXACT : voir l'essai sur base jetable dans le rapport du mandat.

DO $qx_cremailliere_direction_r3_retour$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1). NULL vaut chr(2) : il ne se confond pas avec un texte vide.
  CREATE TEMP TABLE qx_cremailliere_direction_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qx_cremailliere_direction_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('218', '286', 'S1', '72934361d4d43ad2f54eadc6e49e00dc', 'c5da16a14f3715f5cd16b573949c85ba',
     'A quoi sert la crémaillière de direction ?',
     $qx_txt$La crémaillère de direction est le composant central du train avant qui convertit la rotation du volant en translation latérale (mouvement linéaire) via un mécanisme pignon-crémaillère dentée. Elle assure la liaison entre la colonne de direction et les roues directrices, conditionnant la précision de trajectoire et la sécurité du véhicule. Elle s'insère dans un ensemble comprenant les rotules axiales, les biellettes et les soufflets protecteurs. On distingue trois familles : crémaillère non assistée (rare, sur voitures légères anciennes), crémaillère assistée hydrauliquement (pompe + circuits huile) et crémaillère à assistance électrique (moteur électromécanique intégré, EPS). La durée de vie moyenne est de 150 000 km, conditionnée à l'intégrité des soufflets et joints.<br>Pièces liées : <b>barre de direction</b>, <b>colonne de direction</b>, <b>pompe de direction assistée</b>, <b>rotule de direction</b>, <b>soufflet de direction</b>, <b>biellette de direction</b>.
<p>trois familles : mécanique (rare), hydraulique (DA/HPS) et électrique (EPS/EPAS) — non interchangeables</p>
<p>durée de vie moyenne de 150 000 km conditionnée à l'intégrité des soufflets et joints</p>$qx_txt$),
    ('219', '286', 'S2', 'f3def048eebeb5d459050e08d5591fd2', 'f066c4968f432e0d7c9b3386712f8a36',
     'Quand changer les crémaillière de direction :',
     $qx_txt$Les <b>crémaillière de direction</b> sont à remplacer tous les 150 000 km environ.<br>Durée de vie moyenne de 150 000 km, conditionnée à l'intégrité des soufflets et joints. Contrôler à chaque révision les soufflets et le niveau de liquide.<br>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.<br><b>Symptômes d'usure :</b><br>- Fuite liquide direction visible sous le véhicule<br>- Direction dure ou assistance intermittente<br>- Jeu excessif dans le volant<br>- Bruit de grincement ou de couinement en tournant<br>- Soufflets de crémaillère fissurés ou déchirés<br>- Niveau de liquide de direction qui baisse régulièrement$qx_txt$),
    ('conseil-286-S2_DIAG-1775229736465', '286', 'S2_DIAG', '9e4380a644d8daad95a59d192dc72ee7', '642e609c8f9cccce9b47c43ed45af18c',
     'Diagnostic rapide des crémaillière de direction :',
     $qx_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Fuite liquide direction visible sous le véhicule</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.</td></tr><tr><td>Direction dure ou assistance intermittente</td><td>Fuite hydraulique : joints d'étanchéité détériorés, soufflets fissurés laissant entrer eau/poussière</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.</td></tr><tr><td>Niveau de liquide de direction qui baisse régulièrement</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même. Faites contrôler la pièce avant de la remplacer.</td></tr></tbody></table>$qx_txt$),
    ('776', '286', 'S3', 'ffb9e22fae8501d091c34006bb159c7d', '3c779e9bdb5c2c72d718824b760507b2',
     'Comment choisir la crémaillière de direction adaptée à votre véhicule',
     $qx_txt$Pour choisir les bons crémaillière de direction pour votre véhicule :<br>- Type d'assistance : Identifier si le véhicule est équipé d'une direction sans assistance (rare), hydraulique (DA/HPS) ou électrique (EPS/EPAS). Les pièces ne sont pas interchangeables. Présence d'une pompe = hydraulique ; absence de pompe + moteur sur crémaillère ou colonne = électrique.<br>- Référence OEM constructeur : Vérifier la référence constructeur sur l'ancienne pièce ou dans le catalogue technique. Les crémaillères sont fortement spécifiques au modèle, à l'année et à la motorisation. Correspondance par immatriculation (TecDoc, ETAI) recommandée.<br>- Cotes de fixation et filetage des rotules : Contrôler le taraudage des rotules (ex. M14x1,50), la longueur totale de la tige de crémaillère (en mm) et les points de fixation au berceau. Une erreur sur ces cotes rend la pièce inutilisable.<br>- Pièce OE / Équivalent OE / Adaptable / Reconditionnée : OE (TRW/ZF, Lemförder, Bosch, JTEKT, Delphi) = qualité garantie, prix élevé. Équivalent OE (RIDEX, NTY, LIZARTE, Febi Bilstein) = mêmes specs, prix intermédiaire. Reconditionnée (échange standard GPA26, Cevam) = prix bas, garantie réduite.<br>- Compatibilité ABS/ESP : Sur certaines crémaillères électriques, le capteur de couple ou d'angle de braquage est intégré. La nouvelle pièce doit être compatible avec le système ESP/ABS et peut nécessiter une reprogrammation par valise diagnostic.<br>- Type et longueur des soufflets : Vérifier si les soufflets sont fournis avec la crémaillère ou à commander séparément. Les dimensions (diamètre d'entrée/sortie, longueur comprimée) varient selon le véhicule.
<ul>
<li>identifier si le véhicule est équipé direction hydraulique (pompe DA) ou électrique (EPS) — pièces non interchangeables</li>
<li>vérifier la référence OEM constructeur via TecDoc ou ETAI en croisant avec l'immatriculation</li>
<li>sur certaines crémaillières électriques, le capteur de couple intégré nécessite une compatibilité ABS/ESP et peut nécessiter une reprogrammation</li>
</ul>$qx_txt$),
    ('220', '286', 'S4_DEPOSE', '9b5784956a00c54477dd214d7e34f604', 'da3172a5168c69d112efcfff50174d1b',
     'Comment déposer une crémaillière de direction : procédure étape par étape',
     $qx_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><b>1.</b> Confiez ce travail dès le départ à un atelier. Les étapes suivantes décrivent son travail : ne les réalisez pas vous-même. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.<br><b>2.</b> Avant de désaccoupler la colonne, le professionnel immobilise le volant en position centrale et met le système de retenue en sécurité selon la procédure du constructeur.<br><b>3.</b> Le professionnel utilise les points d'appui prévus et soutient les pièces avant tout desserrage.<br><b>4.</b> Direction hydraulique : le professionnel vérifie l'absence de pression avant d'ouvrir le circuit. En cas de doute, il n'ouvre aucun raccord. En présence de particules métalliques, l'atelier recherche la cause et vérifie les prescriptions de remplacement de la pompe avant la pose.<br><b>5.</b> Le professionnel applique seulement les couples et verrouillages du véhicule. L'atelier remplace les joints prescrits et remet le clapet à l'endroit prévu si le montage en comporte un.<br><b>6.</b> Ne roulez pas avant la fin des contrôles sur place. Si l'atelier ne peut pas les réaliser sur place, faites transporter la voiture.<br><b>7.</b> Purge du circuit hydraulique (direction hydraulique) : Faites réaliser la purge de la direction selon la procédure du véhicule, avec les appuis prévus. Personne ne doit se trouver sous la voiture ni près des roues pendant qu'on braque.<br><b>8.</b> Géométrie obligatoire : Après tout remplacement de crémaillère, un contrôle et réglage de la géométrie du train avant (parallélisme, carrossage) est impératif. À réaliser en atelier équipé.<br><b>9.</b> Ce n'est qu'après le remontage complet, la purge si le circuit est hydraulique et les contrôles satisfaisants de direction, d'étanchéité et de géométrie que le professionnel réalise l'essai en zone fermée à la circulation.$qx_txt$),
    ('221', '286', 'S4_REPOSE', 'a554517386e1fab49861dc8929157d62', 'f5eecfe7efabd9501a3271b958598f25',
     'Repose et remontage : crémaillière de direction',
     $qx_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p><strong>Confiez ce travail dès le départ à un atelier. Les étapes suivantes décrivent le travail de l'atelier. Ne les réalisez pas vous-même.</strong></p><p>L'atelier vérifie que la crémaillère correspond au véhicule et au montage d'origine : longueur hors-tout, type de direction (assistée hydraulique ou électrique), position des fixations sur le berceau. Un écart de quelques millimètres sur la longueur des biellettes compromet le parallélisme des roues.</p>
<ol>
  <li>L'atelier contrôle les <b>rotules</b> et les <b>biellettes de direction</b>. En cas de jeu ou de soufflet fissuré, il remplace les éléments défectueux avant la pose.</li>
  <li>L'atelier vérifie les <b><a href="/pieces/soufflet-de-direction-191.html">soufflets de crémaillère</a></b> neufs et les pose sans les tordre.</li>
  <li>L'atelier met la crémaillère en place sur le <b>berceau</b>. Il applique seulement les couples et verrouillages du véhicule. Il garde le volant maintenu au centre et ne le libère qu'une fois la liaison avec la colonne serrée et verrouillée selon la procédure, avant tout braquage.</li>
  <li>L'atelier fixe la <b>rotule de direction</b> au porte-fusée, serre la fixation au couple prescrit et pose le verrouillage prévu, avec une goupille neuve si le montage l'exige.</li>
  <li>L'atelier remet les <b>roues avant</b>. Si la purge exige les roues levées, la voiture reste stable sur les appuis prévus. À la descente, moteur arrêté, voiture calée et personne dessous, l'atelier reprend la charge aux points prévus avant de retirer les chandelles, puis abaisse le véhicule et vérifie le serrage des roues selon la procédure.</li>
  <li>Direction hydraulique : avant toute alimentation de la pompe, l'atelier remplit le circuit d'<b>huile de direction assistée hydraulique</b> comme le prévoit le constructeur. Avant la remise en service, pendant la purge et avant tout braquage, personne ne se trouve dessous ni près des roues, de la courroie ou des pièces mobiles. Si la procédure exige de démarrer, la voiture est dehors, loin des portes et des fenêtres.</li>
  <li>L'atelier purge ensuite le circuit selon la procédure du véhicule, avec les appuis prévus, puis vérifie le niveau comme l'indique la notice.</li>
  <li>Pour vérifier l'absence de fuite, l'atelier observe à distance, moteur arrêté, contact coupé et remise en marche empêchée. Il n'approche ni le visage, ni la main, ni un chiffon des raccords. Au moindre doute, il interrompt le contrôle et la voiture reste immobilisée.</li>
  <li>Ne roulez pas avant les contrôles de direction, d'étanchéité et de géométrie sur place. Sinon, faites transporter la voiture. Un défaut de <b>parallélisme</b> entraîne une usure rapide des pneumatiques et un tirage de direction.</li>
  <li>Ce n'est qu'après le remontage complet, la purge si le circuit est hydraulique et les contrôles satisfaisants de direction, d'étanchéité et de géométrie que le professionnel réalise l'essai en zone fermée à la circulation.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/cremailliere-de-direction">fiche technique Crémaillière de direction</a>.</p>$qx_txt$),
    ('777', '286', 'S5', '7253d24bf5c0b08f4de0729cc26db90f', '225bc283e6cbbb61480be22c901cbd89',
     'Erreurs fréquentes lors du remplacement de la crémaillière de direction',
     $qx_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus et sans personne sous la voiture.<br>- Ne pas refaire la géométrie du train avant : c'est l'erreur la plus fréquente. Un remplacement de crémaillère modifie systématiquement le parallélisme. Sans correction géométrique, les pneus s'usent anormalement (usure en biseau) et la voiture dérive à haute vitesse.<br>- Forcer sur les rotules avec un marteau : utiliser un marteau pour déposer les rotules abîme le filetage et le cône. Toujours utiliser un extracteur de rotule (chasse-rotule) adapté.<br>- Confondre crémaillère mécanique et assistée : les pièces ne sont pas interchangeables. Vérifier impérativement le type d'assistance avant commande.<br>- Ne pas vérifier les flexibles de servo-direction avant montage : la détérioration interne des flexibles libère des particules de caoutchouc dans le circuit, cause principale de panne des crémaillères et pompes neuves<br>- Laisser tourner la pompe à sec lors de la purge : maintenir le niveau de liquide dans le réservoir en permanence pendant toute la procédure. Une pompe tournant à sec s'abîme immédiatement<br>- Ne pas remplacer les deux flexibles quand un seul est défectueux : si un flexible est rigide, dur ou spongieux, l'autre est certainement détérioré aussi. Toujours remplacer la paire
<ul>
<li>ne pas vérifier les flexibles de servo-direction avant montage : la deterioration interne libere des particules de caoutchouc dans la cremaillere et le bloc de soupapes — cause n1 de panne des cremail</li>
<li>laisser tourner la pompe a sec lors de la purge l'abîme immédiatement — maintenir le niveau de liquide en permanence (BT-110 Da Silva)</li>
<li>ne pas remplacer la paire de flexibles : si un flexible est rigide, dur ou spongieux, l autre est certainement détérioré — toujours remplacer les deux (BT-110 Da Silva)</li>
</ul>$qx_txt$),
    ('778', '286', 'S6', 'e7c306d20f6f97408749c75adb3126af', '987fc78767aa999207ec75715c4dc9c8',
     'Entretien de la crémaillière de direction : bonnes pratiques',
     $qx_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>
  <li><strong>Géométrie du train avant obligatoire</strong> — Réaliser le contrôle et le réglage du parallélisme et du carrossage en atelier équipé après tout remplacement de crémaillère de direction ou de rotule de direction #LinkGamme_2066#. Sans ce réglage, les pneus s'usent en biseau et le véhicule dérive à haute vitesse.</li>
  <li><strong>Purge complète du circuit hydraulique</strong> — Faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus et sans personne sous la voiture. Le réservoir doit rester rempli en permanence. Une pompe tournant à sec s'abîme immédiatement : surveiller le niveau pendant toute la purge.</li>
  <li><strong>Contrôle des flexibles de servo-direction</strong> — Confiez à l'atelier le contrôle des flexibles et du liquide. Ne cherchez pas la fuite et ne prélevez pas de liquide vous-même. Utiliser uniquement le fluide recommandé par le constructeur ; consulter le manuel utilisateur ou les spécifications constructeur.</li>
  <li><strong>Vérification des particules métalliques</strong> — L'atelier examine le liquide récupéré lors de la dépose. Si des particules métalliques sont visibles, remplacer simultanément la pompe de direction assistée #LinkGamme_12# pour éviter la contamination de la crémaillère neuve.</li>
  <li><strong>Contrôle du niveau de liquide de direction</strong> — Vérifier le niveau à chaque révision ou tous les 20 000 km. Une baisse régulière peut signaler une fuite. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</li>
  <li><strong>Inspection visuelle des soufflets de crémaillère</strong> — À chaque contrôle technique ou révision : rechercher fissures, déchirures, gonflement. Une fissure = remplacement immédiat pour éviter l'entrée d'eau et de poussière.</li>
  <li><strong>Reset capteur angle de braquage (direction électrique EPS)</strong> — Sur direction électrique, effectuer un reset du capteur d'angle de braquage via valise OBD après remplacement. Vérifier l'absence de voyant direction assistée allumé.</li>
  <li><strong>Essai routier</strong> — Ne roulez pas avant les contrôles de direction, d'étanchéité et de géométrie sur place. Sinon, faites transporter la voiture. Seul le professionnel procède ensuite à l'essai en zone fermée à la circulation.</li>
</ul>$qx_txt$),
    ('conseil-286-S_GARAGE-1772492740676', '286', 'S_GARAGE', '6ad0df89fd3b547b3fe5ae7fb3afa819', '0ac403487a22ceb959001ff9ed1bfb24',
     'Quand confier le remplacement des crémaillière de direction à un professionnel :',
     $qx_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- La difficulté de remplacement est élevée (outillage spécifique requis)<br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$qx_txt$),
    ('779', '286', 'S7', 'ae046c256777d1335b7506cce15b6aac', 'e1f06737a873a811f9de418467f108a4',
     'Pièces à contrôler et à remplacer avec les crémaillière de direction :',
     $qx_txt$- <b><a href="/pieces/barre-de-direction">barre de direction</a></b><br>- <b><a href="/pieces/colonne-de-direction">colonne de direction</a></b><br>- <b><a href="/pieces/pompe-de-direction-assistee">pompe de direction assistée</a></b><br>- <b><a href="/pieces/rotule-de-direction">rotule de direction</a></b><br>- <b><a href="/pieces/soufflet-de-direction">soufflet de direction</a></b><br>- <b><a href="/pieces/biellette-de-direction">biellette de direction</a></b><br>- <b><a href="/pieces/bras-de-suspension">bras de suspension</a></b><br>- <b><a href="/pieces/rotule-de-suspension">rotule de suspension</a></b>$qx_txt$),
    ('780', '286', 'S8', 'c475c72e9a4a0b78fcfe12c5970767b3', 'e959d29e4dd1a88e3797f9c17841b118',
     'Questions fréquentes sur les crémaillière de direction :',
     $qx_txt$<details><summary><b>Comment choisir la crémaillère de direction compatible avec mon véhicule ?</b></summary><p>Vérifiez d'abord le type d'assistance (hydraulique, électrique ou mécanique), puis la référence OEM constructeur. Croisez avec l'immatriculation via TecDoc ou ETAI. Contrôlez les cotes de fixation et le filetage des rotules.</p></details>
<details><summary><b>Quand remplacer la crémaillère de direction ?</b></summary><p>Durée de vie moyenne : 150 000 km. Après diagnostic, l'atelier détermine si la crémaillère doit être remplacée. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p></details>
<details><summary><b>Faut-il refaire la géométrie après remplacement de la crémaillère ?</b></summary><p>Oui, c'est obligatoire. Un remplacement de crémaillère modifie systématiquement le parallélisme. Sans réglage géométrique, les pneus s'usent anormalement et la voiture dérive.</p></details>
<details><summary><b>Quelle différence entre crémaillère hydraulique et électrique ?</b></summary><p>La crémaillère hydraulique utilise une pompe et du liquide sous pression. La crémaillère électrique intègre un moteur électromécanique (EPS), sans liquide. Les pièces ne sont pas interchangeables.</p></details>
<details><summary><b>Peut-on rouler avec une crémaillère de direction défectueuse ?</b></summary><p>C'est dangereux. Une crémaillère défectueuse compromet la direction du véhicule : perte d'assistance, jeu au volant, risque de blocage. Si la direction durcit, si l'assistance se coupe, en cas de jeu, de claquement de direction ou de fuite suspectée, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. Ne recherchez pas la fuite vous-même.</p></details>$qx_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qx_cremailliere_direction_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QX cremailliere_direction_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qx_cremailliere_direction_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qx_cremailliere_direction_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_r3_retour)) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_r3_retour : une autre colonne a changé';
  END IF;
END
$qx_cremailliere_direction_r3_retour$;
