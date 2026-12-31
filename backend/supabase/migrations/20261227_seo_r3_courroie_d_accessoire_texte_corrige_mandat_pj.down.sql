-- =============================================================================
-- Retour de 20261227_seo_r3_courroie_d_accessoire_texte_corrige_mandat_pj.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_courroie_accessoire_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_courroie_accessoire_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_courroie_accessoire_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('35', '10', 'S1', '0692e1faa8177df0f250f896b8976115', '361102d959dfe2fdf4a95ba875b8f138',
     'Fonction des courroie d''accessoire :',
     $pj_txt$La courroie d'accessoire (aussi appelée courroie d'alternateur ou courroie trapézoïdale) entraîne les accessoires moteur à partir de la poulie de vilebrequin : alternateur, pompe de direction assistée, pompe à eau (selon équipement) et compresseur de climatisation.<br><br><b>Types de courroies :</b><br><ul><li><b>Courroie trapézoïdale :</b> section en forme de trapèze, utilisée sur les anciens véhicules</li><li><b>Courroie poly-V :</b> la plus répandue, plus efficace et plus silencieuse grâce à ses nervures multiples</li></ul><br>La courroie est guidée par des <b>galets tendeurs</b> (réglage de tension) et des <b>galets enrouleurs</b> (cheminement). Le nombre de galets varie selon la longueur de la courroie et les équipements entraînés.<br><br><b>Attention :</b> sans courroie d'accessoires, la batterie ne se recharge plus et aucun composant électrique du véhicule ne fonctionne. Sur certains véhicules, la rupture de la courroie peut entraîner la surchauffe moteur si elle entraîne la pompe à eau.<br><br>Pièces liées : <b>courroie de distribution</b>, <b>kit de distribution</b>, <b>galet tendeur de courroie de distribution</b>, <b>galet enrouleur de courroie de distribution</b>, <b>pompe à eau</b>.$pj_txt$),
    ('37', '10', 'S2', 'fd87545cbe020eaf6b1e4a3c212dc177', 'a12a4f6fbfb8bae2ac67ea0c4addb6d3',
     'Quand changer les courroie d''accessoire :',
     $pj_txt$<p>La courroie d'accessoire entraîne l'alternateur, la pompe de direction assistée et, selon l'équipement, le compresseur de climatisation et la pompe à eau. Son état conditionne directement l'alimentation électrique du véhicule et l'assistance à la direction. Une détérioration progressive se manifeste par des signes audibles et visuels avant la rupture franche. Voici les principaux signaux d'alerte à surveiller.</p>
<ul>
  <li><strong>Sifflement aigu au démarrage ou à l'accélération</strong> — La courroie patine sur ses poulies, signe de perte de tension ou de surface de contact dégradée (glaçage). Action : vérifier visuellement l'état de la courroie et contrôler la tension ; un spray d'eau froide projeté sur la courroie en marche confirme le patinage si le bruit disparaît temporairement.</li>
  <li><strong>Craquelures ou effilochage visible sur la courroie</strong> — Le caoutchouc vieillit et se fissure sous l'effet de la chaleur et de l'ozone. Une courroie craquelée sur plus d'un tiers de sa surface ou effilochée sur les flancs doit être remplacée sans attendre. Action : inspecter la courroie sur toute sa longueur, côté rainures et côté plat.</li>
  <li><strong>Voyant batterie allumé en roulant</strong> — Si l'alternateur n'est plus entraîné correctement (courroie détendue, cassée ou sautée de la poulie), la charge de batterie chute et le témoin s'allume. Action : vérifier que la courroie est en place sur toutes ses poulies et que la tension est correcte avant toute autre diagnostic électrique.</li>
  <li><strong>Perte soudaine de direction assistée hydraulique</strong> — La pompe de direction est entraînée par la même courroie sur beaucoup de véhicules. Un claquement suivi d'un volant qui devient très lourd signale souvent une courroie cassée ou sortie de poulie. C'est une situation de sécurité : s'arrêter et ne pas rouler sans assistance direction.</li>
  <li><strong>Odeur de caoutchouc brûlé sous le capot</strong> — Une courroie qui frotte contre un galet bloqué ou qui patine en charge dégage une odeur caractéristique. Action : couper le moteur, localiser la source ; un galet tendeur grippé peut casser la courroie en quelques minutes si l'on continue à rouler.</li>
  <li><strong>Kilométrage supérieur à 60 000 km ou plus de 5 ans sans remplacement</strong> — La durée de vie de la courroie d'accessoire est limitée dans le temps comme en kilométrage. Même sans symptôme visible, un remplacement préventif est recommandé à cette échéance pour éviter une rupture imprévisible, selon les recommandations constructeur.</li>
</ul>$pj_txt$),
    ('conseil-10-S3-1771439244162', '10', 'S3', '458e5380f700de9e0d38a5287d8a45f4', 'd786201a70780644b282d08af2da77c0',
     'Comment choisir vos courroie d''accessoire :',
     $pj_txt$<p>La courroie d'accessoire entraîne l'alternateur, la pompe de direction assistée et le compresseur de climatisation. Un mauvais choix de longueur ou de profil peut empêcher la courroie de se poser correctement sur les poulies, générant sifflement, patinage ou casse prématurée qui immobilise le véhicule.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence garantit la longueur, le profil (poly-V, lisse) et le nombre de nervures exacts</li>
  <li><strong>Motorisation et équipements</strong> — une courroie sans climatisation est plus courte que celle avec climatisation</li>
  <li><strong>Année de mise en circulation</strong> — des évolutions de motorisation peuvent modifier la configuration des accessoires</li>
  <li><strong>Remplacer le galet tendeur simultanément</strong> — un galet usé détruit une courroie neuve en quelques milliers de kilomètres</li>
  <li><strong>Ne pas confondre</strong> avec la courroie de distribution — ce sont deux circuits distincts, la courroie d'accessoire est moins critique mais son casse immobilise le véhicule</li>
  <li><strong>Intervalle de remplacement</strong> — selon les recommandations constructeur, à vérifier dans le carnet d'entretien</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Gates, Continental/Contitech — fabricants de référence pour les courroies d'entraînement, équipementiers d'origine</li>
  <li><strong>Standard :</strong> Dayco, SKF, INA — qualité OES fiable pour la grande majorité des véhicules</li>
  <li><strong>Budget :</strong> Ridex — adaptables, vérifier longueur et profil avant commande</li>
</ul>

$pj_txt$),
    ('38', '10', 'S4_DEPOSE', '6cad72f0be385b542013b11c21e02d63', 'c419fb9a3a3fc7bb351e46036f5b6e13',
     'Démontage de la courroie d''accessoires :',
     $pj_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/courroie-d-accessoire">fiche technique Courroie d'accessoire</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Levez et calez le véhicule.<br>- Démontez la roue avant droite.<br>- Démontez l'écran pare-boue avant droit.<br>- Démontez les vis de fixation de la protection sousmoteur.<br>- Démontez la protection sous moteur.<br>- Identifiez le type de <b>galet tendeur</b> (manuel ou automatique).<br>Note&nbsp;: Les <b>galets tendeurs</b> peuvent avoir différents systèmes de réglage de la tension. Certains sont à tension automatique via un ressort ou un vérin hydraulique. D'autres nécessitent une tension manuelle.<br>- Repérez le cheminement de la <b>courroie d'accessoires</b>.<br>- Relâchez la tension de la <b>courroie d'accessoires</b>.<br>Note&nbsp;: La tension peut être réalisée soit par les <b>galets tendeurs</b>, ou par les différents équipements entraînés par la <b>courroie d'accessoires</b> (<b>alternateurs</b> ou <b>pompe de direction assistée #LinkGamme_12#</b>). Dans ce cas il est indispensable de consulter la revue technique, car chaque cas est différent.<br>- Démontez la <b>courroie d'accessoires</b>.<br>- Déposer le <b>galet tendeur</b> et le <b>galet enrouleur</b>.$pj_txt$),
    ('39', '10', 'S4_REPOSE', 'feb9844a6f4388f09c9da476ca59a632', '941f103f5871acf2d190de238f253835',
     'Remontage de la courroie d''accessoires :',
     $pj_txt$- Vérifier que la longueur de la <b>courroie d'accessoires</b> neuve est identique à la courroie démontée.<br>- Contrôlez l'état de la <b>poulie d'alternateur #LinkGamme_1108# #LinkGamme_4#,</b> de la <b>poulie de vilebrequin </b>et de la poulie de <b>compresseur de climatisation #LinkGamme_447#</b>, s'il y a présence de jeu dans les poulies.<br>- Contrôlez l'état de la <b>pompe à eau #LinkGamme_1260# </b>si elle entraînée par la <b>courroie d'accessoires</b> et la remplacée en cas de présence de fuite de liquide de refroidissement.<br>- Remontez le <b>galet tendeur</b> et le <b>galet enrouleur</b>.<br>- Mettre en place la <b>courroie d'accessoires</b> en tenant compte de son cheminement.<br>- Réamorcer le <b>galet tendeur</b> pour retendre la <b>courroie d'accessoires</b>.<br>- Ajuster la tension suivant le type de tendeur.<br>- Si le <b>galet tendeur </b>est automatique : il peut être équipé d'une bride de maintient qui facilite la pose de la courroie. Dans le cas d'un <b>galet tendeur</b> automatique sans bride de maintient,il faut détendre le système de poussé du galet en même temps qu'on repositionne la courroie.<br>- Si le <b>galet tendeur</b> est manuel : en général une courroie correctement tendue doit pouvoir faire un quart de tour dans son épaisseur en la prenant par le bout des doigts(entre l'index et le pouce). Faire le test au milieu de la portion la plus longue (entre deux équipements ou tendeurs).<br>- Rebrancher la <b>batterie</b>.<br>- Démarrez la voiture.<br>- Vérifiez que la <b>courroie d'accessoires</b> présente une tension correcte en accélérant par à coups :<br>- Si la courroie n'est pas assez tendue, elle n'accroche pas suffisamment aux poulies lors de l'accélération et donc patine, créant ainsi un sifflement.<br>- Si la courroie est trop tendue, elle exerce une tension trop importante sur les roulements qui se font entendre (sorte de ronflement) à la décélération.<br>- Remontez la protection sous moteur.<br>- Remontez le pare-boue.<br>- Remontez la roue.<br>- Redescendre le véhicule.<br>- Resserrez la roue.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/courroie-d-accessoire">fiche technique Courroie d'accessoire</a>.</p>$pj_txt$),
    ('conseil-10-S5-1771439207984', '10', 'S5', 'fe4c63e2673223710886d0fcf4526ca3', 'df00f92131220f2d46cdd97219dcf459',
     'Erreurs à éviter avec les courroie d''accessoire :',
     $pj_txt$<p>Lors du remplacement d'une courroie d'accessoire, voici les erreurs fréquentes :</p>
<ol>
<li><strong>Remplacer la courroie sans remplacer le galet tendeur</strong> — Le galet tendeur s'use en même temps que la courroie. Un galet usé fait siffler une courroie neuve et peut provoquer sa rupture prématurée → Remplacer systématiquement le kit complet (courroie + galet tendeur) lors de chaque intervention.</li>
<li><strong>Monter une courroie de mauvaise largeur ou longueur</strong> — La courroie d'accessoire doit correspondre exactement aux poulies du moteur. Une courroie trop large ou trop courte glisse, siffle ou casse rapidement → Vérifier la référence OE ou les cotes exactes (longueur, largeur, nombre de gorges) avant commande.</li>
<li><strong>Ne pas libérer complètement la tension avant dépose</strong> — Forcer la courroie sans relâcher le galet tendeur risque d'endommager les poulies d'accessoires → Utiliser la clé de tension pour libérer le galet avant de retirer la courroie.</li>
<li><strong>Mal placer la courroie dans les gorges des poulies</strong> — Une courroie mal centrée dans les gorges déraille à l'utilisation ou s'use anormalement sur un côté → Vérifier que la courroie est correctement engagée dans toutes les gorges de chaque poulie avant de libérer le tendeur.</li>
<li><strong>Omettre de vérifier l'état des poulies d'accessoires</strong> — Des poulies d'alternateur, de direction assistée ou de compresseur voilées ou rouillées usent rapidement la courroie neuve → Inspecter chaque poulie et les faire tourner à la main pour détecter tout jeu ou roulement usé.</li>
</ol>$pj_txt$),
    ('conseil-10-S6-20260301', '10', 'S6', 'd9a975d7e0f3d9da8ff48ac47832144f', '644e22cfa3419f80f954fa514dfdc31f',
     'Vérifications après remplacement — Courroie d''accessoire',
     $pj_txt$<p>Une courroie d'accessoire mal posée ou mal tendue peut lâcher en quelques dizaines de kilomètres, entraînant la perte simultanée de l'alternateur, de la direction assistée hydraulique et du compresseur de climatisation. Les contrôles post-montage prennent moins de 5 minutes et évitent une panne en route.</p>
<ul>
<li><strong>Vérifier le guidage de la courroie sur toutes les poulies</strong> : avant le démarrage, s'assurer que la courroie est centrée sur chaque gorge de poulie (vilebrequin, alternateur, compresseur, pompe de direction assistée). Une courroie décalée de 2 mm frotte sur le flanc et s'effiloche rapidement.</li>
<li><strong>Contrôler la tension après montage à froid</strong> : sur les systèmes à galet tendeur automatique, vérifier que le galet est en butée correcte et que la flèche de courroie est nulle. Sur les systèmes à réglage manuel, la flèche admissible est généralement de 10 à 15 mm sous une force de 10 N appliquée au milieu du brin le plus long.</li>
<li><strong>Démarrer le moteur et écouter les premières secondes</strong> : au démarrage, aucun sifflement ni couinement ne doit apparaître. Un sifflement persistant après 30 secondes signale une courroie mal tendue ou un galet tendeur défectueux.</li>
<li><strong>Vérifier la tension à chaud après 10 minutes</strong> : sur les systèmes à galet automatique, contrôler que le galet tendeur se repositionne correctement une fois le moteur à température. La courroie se détend légèrement à chaud — c'est normal — mais ne doit pas claquer.</li>
<li><strong>Contrôler l'état de charge de la batterie</strong> : après 10 minutes de fonctionnement, la tension aux bornes de la batterie doit être entre 13,8 V et 14,4 V, confirmant que l'alternateur est bien entraîné. En dessous de 13,5 V, la courroie patine sur la poulie d'alternateur.</li>
<li><strong>Tester la direction assistée hydraulique si présente</strong> : braquer à fond dans les deux sens à l'arrêt. La direction doit rester légère sans bruit de pompe. Un grincement ou une résistance accrue indique que la courroie de la pompe de direction patine.</li>
<li><strong>Inspecter visuellement la courroie après 500 km</strong> : contrôler l'absence de fissures transversales, de bords effilochés ou de brillance anormale sur la face intérieure, signes d'une mauvaise tension ou d'un galet défectueux.</li>
</ul>$pj_txt$),
    ('conseil-10-S7-1771439208049', '10', 'S7', '7ea665b51a5a1bb8e0d050488e7de95b', '63f94a9893c610a75369006eedc7bd5f',
     'Pièces à contrôler et à remplacer avec la courroie d''accessoire',
     $pj_txt$<p>La courroie d'accessoire entraîne l'alternateur, la pompe de direction assistée et parfois la pompe à eau. Contrôlez ces pièces pendant qu'elle est démontée.</p>
<ul>
<li><strong><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></strong> : Il garde la courroie tendue. S'il a du jeu, s'il est bruyant ou s'il tourne mal, remplacez-le en même temps que la courroie.</li>
<li><strong><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">Galet enrouleur de courroie d'accessoire</a></strong> : Il guide la courroie. Faites-le tourner à la main : s'il a du jeu ou un point dur, remplacez-le.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : Sur une direction hydraulique, vérifiez qu'elle ne fuit pas. Après le remontage, écoutez si elle fait du bruit quand vous tournez le volant.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : Faites tourner sa poulie à la main avant de refermer. Cherchez un point dur ou un claquement.</li>
<li><strong><a href="/pieces/poulie-d-alternateur-1108.html">Poulie d'alternateur</a></strong> : Certaines amortissent les à-coups du moteur et protègent la courroie. Contrôlez-la à chaque changement de courroie.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Sur certains moteurs, cette courroie l'entraîne. Vérifiez alors qu'elle ne fuit pas et qu'elle tourne librement.</li>
</ul>$pj_txt$),
    ('conseil-10-S8-1771439244204', '10', 'S8', '17fb54fe69b6eb03086cbca07106a83a', '119a8aeed2ac914dc945ba7bbb6ab89f',
     'Questions fréquentes sur les courroie d''accessoire :',
     $pj_txt$<details><summary><b>Peut-on rouler sans courroie d'accessoire ?</b></summary><p>Quelques kilomètres seulement. Sans alternateur, la batterie se vide. Sans pompe de direction, le volant devient très dur. Dépannage uniquement.</p></details>
<details><summary><b>Comment savoir si elle est usée ?</b></summary><p>Visuellement : craquelures, effilochage, brillance (glaçage). Au son : sifflement au démarrage ou quand vous braquez à fond.</p></details>
<details><summary><b>Faut-il changer le galet tendeur ?</b></summary><p>Recommandé si plus de 100 000 km ou si bruit de roulement. Le galet coûte peu et peut bloquer la courroie s'il gripe.</p></details>
<details><summary><b>Quelles sont les erreurs fréquentes à éviter ?</b></summary><p>Mettre du produit "anti-sifflement" au lieu de changer la courroie. Trop ou pas assez tendre. Oublier de vérifier les galets.</p></details>
<details><summary><b>Comment faire un diagnostic rapide ?</b></summary><p>Sifflement → courroie usée ou mal tendue. Témoin batterie → courroie cassée ou alternateur. Direction dure soudaine → courroie à vérifier.</p></details>$pj_txt$),
    ('conseil-10-S_GARAGE-1774724203771', '10', 'S_GARAGE', '9a4702b15034425e357c98284c0879b9', '03c2d62b36d68ec447a16b0a7faf2723',
     'Quand confier le remplacement des courroie d''accessoire à un professionnel :',
     $pj_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pj_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_courroie_accessoire_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PJ courroie_accessoire_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_courroie_accessoire_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_courroie_accessoire_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_courroie_accessoire_r3_retour$;
