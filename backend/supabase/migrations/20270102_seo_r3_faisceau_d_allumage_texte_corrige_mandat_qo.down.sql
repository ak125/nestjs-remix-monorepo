-- =============================================================================
-- Retour de 20270102_seo_r3_faisceau_d_allumage_texte_corrige_mandat_qo.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qo_r3_faisceau_allumage_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE qo_r3_faisceau_allumage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qo_r3_faisceau_allumage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('450', '685', 'S1', 'f93be40f4252319b2c1a52945e00b653', 'a124da82d3cdd5ee857d539b2a74b1b9',
     'Avant de commencer',
     $qo_txt$Le <b>faisceau d'allumage</b> nommé aussi <b>faisceau haute tension</b> est le jeu de câbles électriques qui relient les <b>bougies d'allumage</b> aux <b><a href="/pieces/bobine-d-allumage-689.html">bobines d'allumage</a></b>.<br>Le <b>faisceau d'allumage</b> transfert l'impulsions électriques de la <b>bobine d'allumage</b> directement sur la <b>bougie d'allumage</b> pour garantir un démarrage optimal du moteur.<br>Pour optimiser la combustion, les <b>faisceaux d'allumage</b> doivent être capables de délivrer des tensions qui peuvent atteindre 40 000 Volts.<br>Certains moteurs n'ont pas besoin de <b>faisceau d'allumage</b> car la <b>bougie d'allumage</b> et la <b>bobine d'allumage</b> sont directement connectées.<br>Les <b>faisceaux d'allumage</b> possèdent différents types de résistances antiparasites selon les technologies et les matériaux utilisés.<br><br><a href="/reference-auto/faisceau-d-allumage">En savoir plus : faisceau d'allumage — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-faisceau-d-allumage">Bruit Faisceau d'allumage : causes et diagnostic</a></p>$qo_txt$),
    ('453', '685', 'S2', '64d1c2d0a04f258206aaffbd674d035e', '54dd9863931930348a1670af90a95143',
     'Quand changer les faisceau d''allumage :',
     $qo_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le faisceau d'allumage (aussi appelé câbles de bougies ou fils haute tension) transmet l'impulsion haute tension de la bobine d'allumage jusqu'à chaque bougie, permettant l'étincelle dans le cylindre. L'isolation extérieure se dégrade avec le temps sous l'effet de la chaleur, des vibrations et de l'humidité. Un câble qui perd son isolation provoque des fuites de courant électrique, particulièrement visibles par temps humide. La durée de vie recommandée est généralement inférieure à 80 000 km, à vérifier selon le constructeur.</p>
<ul>
  <li><strong>Ratés moteur à l'accélération ou au ralenti</strong> — Le moteur trébuche, notamment à l'accélération franche ou à vitesse stabilisée. Cause : un ou plusieurs câbles haute tension défaillants qui ne transmettent plus correctement l'étincelle à la bougie. Un raté dans un cylindre précis génère un code OBD P0300 (raté aléatoire) ou P030x (cylindre x). Action : lire les codes défaut avec un outil OBD pour identifier le cylindre concerné, puis tester les câbles en commençant par celui du cylindre fautif.</li>
  <li><strong>Démarrage difficile, surtout par temps humide ou pluvieux</strong> — Le moteur démarre mal après une nuit de pluie ou par temps de brouillard. Cause : l'humidité s'infiltre dans les microfissures de l'isolation des câbles et crée des courts-circuits locaux, particulièrement sur les câbles vieillissants. Symptôme qui disparaît en roulant (la chaleur assèche les câbles). Action : ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier. La haute tension peut provoquer un choc grave.</li>
  <li><strong>Arc électrique visible sur les câbles dans l'obscurité</strong> — Des crépitements lumineux bleutés ou violets peuvent apparaître sur un ou plusieurs câbles. C'est le signe d'une fuite de courant à travers l'isolation dégradée. Action : ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier. Faire remplacer l'ensemble du faisceau (ne jamais remplacer un seul câble — les autres sont au même stade d'usure et la résistance de câble varie selon l'ancienneté).</li>
  <li><strong>Consommation de carburant anormalement élevée</strong> — Un cylindre qui rate systématiquement consomme du carburant non brûlé qui passe directement dans l'échappement. La consommation peut augmenter notablement sans autre cause identifiée. Action : vérifier l'absence de ratés d'allumage et l'état des câbles avant tout autre diagnostic de consommation.</li>
  <li><strong>Odeur d'essence ou d'ozone à l'échappement</strong> — Une odeur caractéristique d'essence incomplètement brûlée ou d'ozone (odeur électrique) dans les gaz d'échappement indique une combustion incomplète due à des ratés d'allumage. Cause : câbles défaillants ou bougies associées en fin de vie. Action : remplacer simultanément les câbles et les bougies — les deux composants ont une durée de vie similaire.</li>
  <li><strong>Kilométrage supérieur à 80 000 km sans remplacement</strong> — Même sans symptôme visible, les câbles haute tension d'un moteur à allumage commandé dépassant ce kilométrage sont en fin de vie préventive. L'isolation vieillit et la résistance électrique des câbles augmente. Action : planifier le remplacement lors de la prochaine révision, simultanément avec les bougies d'allumage, pour éviter une panne imprévue.</li>
</ul>$qo_txt$),
    ('conseil-685-S3-1771439247880', '685', 'S3', 'cd9c1fda563cc0d6c79187a3f3ce4128', '93d19a4ef7433921034bafe7bc998daf',
     'Comment choisir vos faisceau d''allumage :',
     $qo_txt$<p>Le faisceau d'allumage transporte la haute tension de la bobine à chaque bougie. Un câble de longueur ou de résistance incorrecte perturbe le timing d'allumage et génère des rates moteur, une surconsommation et des démarrages difficiles par temps humide. Sur les véhicules récents à calage électronique précis, la qualité du faisceau est déterminante.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — les longueurs et la géométrie des câbles sont spécifiques à l'implantation du moteur</li>
  <li><strong>Motorisation et nombre de cylindres</strong> — le faisceau comprend autant de câbles que de cylindres, avec des longueurs différentes</li>
  <li><strong>Type de coiffe</strong> — droite, coudée à 45° ou 90° selon l'accès aux bougies et la bobine</li>
  <li><strong>Résistance par câble</strong> — à vérifier selon les préconisations constructeur, une résistance inadaptée perturbe le calculateur</li>
  <li><strong>Changer bougies et faisceau simultanément</strong> — les deux pièces s'usent ensemble, un faisceau neuf sur des bougies usées ne résout pas les rates</li>
  <li><strong>Éviter les kits universels coupés à longueur</strong> — sur les moteurs à calage électronique, préférer les faisceaux dédiés au véhicule</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Bosch, Valeo — faisceaux dédiés au véhicule, isolation haute tension conforme aux normes OE</li>
  <li><strong>Standard :</strong> Febi, Meyle — équivalents OES pour les applications courantes</li>
  <li><strong>Budget :</strong> Ridex, Topran — adaptables, vérifier longueurs de câbles et types de coiffes avant commande</li>
</ul>

$qo_txt$),
    ('454', '685', 'S4_DEPOSE', '70d63417a214c581c57d3e9597aa1c5b', 'd65bde714a91afbd15251df3e15ba573',
     'Démontage d''un faisceau d''allumage :',
     $qo_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/faisceau-d-allumage">fiche technique Faisceau d'allumage</a> pour connaître les spécifications.</p>
- Arrêtez le moteur et le laissez refroidir.<br>- <b>Débranchez la batterie</b>.<br>- Localisez l'emplacement des <b>faisceaux d'allumage</b>.<br>- Libérez l'accès aux <b>faisceaux d'allumage</b> suivant l'équipement de votre véhicule : cache moteur, collecteur d'admission, boîtier de <b><a href="/pieces/filtre-a-air-8.html">filtre à air</a></b>...<br>- Utilisez un outil spécial pour le démontage des faisceaux d'allumage en le tournant d'un quart de tour.<br>Attention&nbsp;:Tirez sur le <b>faisceau d'allumage</b> peut l'endommager ou l'arracher.<br>- Démontez les <b>faisceaux d'allumage</b>.$qo_txt$),
    ('455', '685', 'S4_REPOSE', '28b4d2e0ac893ffb8882767a433ba2ce', '8c4c8e20cf756cf49d30b223e831790c',
     'Remontage d''un faisceau d''allumage :',
     $qo_txt$- Vérifiez que les <b>faisceaux d'allumage</b> neuf sont identiques à ceux démontés. Les <b>faisceaux d'allumage </b>ont de différentes longueurs dans ce cas il est essentiel d'utiliser le câble dédié, dont la longueur permet d'atteindre la <b>bougie d'allumage</b> correspondante.<br>- Contrôlez le bon <b><a href="/pieces/bobine-d-allumage-689.html">fonctionnement des bobines d'allumage</a></b> et les remplacées si nécessaire.<br>- Contrôlez si les <b><a href="/pieces/bougie-d-allumage-686.html">bougies d'allumage sont usées</a></b> et les remplacés si nécessaire.<br>- Remontez les <b>faisceaux d'allumage</b> à l'aide d'un outil spécialisé.<br>- Il faut s'assurer que les <b>faisceaux d'allumage</b> ne soient pas trop tendus ou écrasés. Éviter le contact avec des parties chaudes ou en marche du moteur.<br>- Remontez toutes les pièces démontées.<br>- <b>Rebranchez la batterie</b>.<br>- Contrôlez le fonctionnement du moteur.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/faisceau-d-allumage">fiche technique Faisceau d'allumage</a>.</p>$qo_txt$),
    ('conseil-685-S5-1771439211724', '685', 'S5', 'ba704aa174f6b9ea8763c644d16269da', '6cd39bfc2fba2b48bf2dcbc115e6bf53',
     'Erreurs à éviter avec les faisceau d''allumage :',
     $qo_txt$<p>Le remplacement d'un faisceau d'allumage comporte plusieurs pièges qui peuvent conduire à des ratés d'allumage persistants même avec des pièces neuves.</p>
<ol>
  <li><strong>Confusion entre câbles de longueurs proches</strong> — chaque câble a une longueur et un trajet précis dans le compartiment moteur → remplacer un câble à la fois pour ne pas mélanger l'ordre de montage</li>
  <li><strong>Mauvais type de coiffe (droite vs coudée à 45° ou 90°)</strong> — une coiffe droite montée à la place d'une coiffe coudée crée des tensions mécaniques sur la tige de bougie → vérifier le type de coiffe requis sur chaque cylindre</li>
  <li><strong>Câble de résistance inadaptée à la bobine</strong> — une résistance par câble incorrecte perturbe le calage électronique sur les moteurs récents → choisir un faisceau avec la résistance nominale préconisée par le constructeur</li>
  <li><strong>Câbles posés trop près des pièces chaudes</strong> — l'isolation haute tension se dégrade rapidement au contact des collecteurs chauds → guider les câbles dans leurs supports d'origine ou utiliser des gaines thermiques</li>
  <li><strong>Faisceau universel non adapté aux moteurs à calage électronique</strong> — les moteurs récents sont sensibles à la résistance et au blindage électromagnétique → préférer un faisceau spécifique au véhicule plutôt qu'un kit universel</li>
</ol>$qo_txt$),
    ('conseil-685-S6-20260301', '685', 'S6', 'b66432697302efee1139a4b049a88337', 'f0c2ece5f7c3d1cf134281b654e37633',
     'Vérifications après remplacement — Faisceau d''allumage',
     $qo_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après la pose du nouveau faisceau d'allumage, procédez à ces vérifications dans l'ordre pour confirmer que chaque câble délivre correctement la haute tension à son cylindre.</p><ul><li><b>Connexions bougies — déclic obligatoire</b> — Enfichez chaque embout de câble à fond sur la bougie correspondante jusqu'au déclic de verrouillage. Un connecteur mal serti est la première cause de raté moteur après ce remplacement.</li><li><b>Ordre d'allumage respecté</b> — Vérifiez que chaque câble est branché sur le bon cylindre selon la séquence constructeur (ex. 1-3-4-2 sur moteur 4 cylindres inline). Un câble inversé provoque des ratés francs dès le démarrage.</li><li><b>Isolation du faisceau</b> — Ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier.</li><li><b>Fixation et dégagement thermique des câbles</b> — Avant de démarrer, moteur froid, contact coupé et redémarrage empêché, faites vérifier la fixation et le cheminement des câbles. Ne touchez jamais le faisceau contact mis ou moteur tournant. Les câbles ne doivent toucher ni le collecteur d'échappement, ni les courroies, ni les arêtes métalliques vives. Tous les colliers de maintien d'origine doivent être en place.</li><li><b>Ralenti stable entre 700 et 850 tr/min</b> — Le régime de ralenti doit être stable sans à-coups ni ratés. Une oscillation du régime ou un raté persistant sur un cylindre précis implique de contrôler la bougie et la connexion correspondante.</li><li><b>Absence d'odeur de carburant à l'échappement</b> — Après 5 minutes de fonctionnement, aucune odeur d'essence non brûlée ne doit être perceptible à l'arrière du véhicule. Une odeur persistante indique qu'un cylindre ne s'enflamme pas correctement.</li></ul>$qo_txt$),
    ('conseil-685-S_GARAGE-1775229679049', '685', 'S_GARAGE', '4095c07d6a6aa6245522b7f87a7f52bb', '6df880ec7efc7f0564c97e76bc93aa37',
     'Quand confier le remplacement des faisceau d''allumage à un professionnel :',
     $qo_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$qo_txt$),
    ('456', '685', 'S7', 'deb5a0359e6bea37416b119d93bd14d9', '270ab6638e4eed869148c3f33c71ef1a',
     'Pièces à contrôler et à remplacer avec le faisceau d''allumage',
     $qo_txt$<p>Le faisceau relie la bobine aux bougies. Contrôlez aussi ces pièces de l'allumage :</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : Remplacez-les en même temps si elles sont usées. L'intervalle est dans la notice du constructeur.</li>
<li><strong><a href="/pieces/bobine-d-allumage-689.html">Bobine d'allumage</a></strong> : Elle produit la haute tension qui passe dans le faisceau. Faites-la contrôler pendant le même démontage.</li>
<li><strong><span data-gamme-link="unresolved">Allumeur</span></strong> : Si votre moteur en a un, regardez sa tête. Remplacez-la si elle est fissurée ou si ses contacts sont oxydés.</li>
<li><strong><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></strong> : Vérifiez qu'il n'est pas bouché et remplacez-le si besoin.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Si les ratés continuent avec un faisceau et des bougies neufs, faites contrôler les injecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Module d'allumage</span></strong> : S'il y en a un et que les ratés continuent, faites-le contrôler : un faisceau neuf ne corrige pas cette panne.</li>
</ul>$qo_txt$),
    ('conseil-685-S8-1771439247971', '685', 'S8', '204c2f1d43712845d16540a651103a6a', 'a8ccc6736ccc754901fd1bcb7aaee3a2',
     'Questions fréquentes sur les faisceau d''allumage :',
     $qo_txt$<details><summary><b>Faisceau d'allumage OE ou adaptable ?</b></summary><p>Les faisceaux OES (NGK, Bosch, Beru) sont fiables. Vérifiez la longueur et le type de connecteur. Évitez les copies bas de gamme qui chauffent.</p></details>
<details><summary><b>Comment savoir si mes faisceaux d'allumage sont HS ?</b></summary><p>Ratés moteur à l'accélération, difficulté au démarrage, consommation excessive. Ne cherchez pas d'arc électrique vous-même et ne touchez pas aux fils moteur tournant.</p></details>
<details><summary><b>Tous les combien changer les faisceaux d'allumage ?</b></summary><p>Entre 60 000 et 100 000 km selon qualité. À vérifier si ratés moteur ou lors du changement des bougies.</p></details>
<details><summary><b>Peut-on changer les faisceaux d'allumage soi-même ?</b></summary><p>Seulement si la notice du véhicule le permet. Avant de toucher aux fils, immobilisez la voiture, arrêtez le moteur, coupez le contact et empêchez tout redémarrage selon la notice. Retirez la clé s'il y en a une. Laissez refroidir le moteur et respectez les consignes du constructeur pour isoler la batterie. Remplacez un seul fil à la fois pour conserver l'ordre de branchement. Clipser fermement sur la bougie. 15 à 30 minutes.</p></details>
<details><summary><b>Quelle erreur éviter avec les faisceaux d'allumage ?</b></summary><p>Ne pas tirer sur le câble mais sur le capuchon. Respecter l'ordre de branchement. Vérifier l'absence de fissures avant remontage.</p></details>$qo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qo_r3_faisceau_allumage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QO r3_faisceau_allumage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qo_r3_faisceau_allumage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qo_r3_faisceau_allumage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage_retour)) THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage_retour : une autre colonne a changé';
  END IF;
END
$qo_r3_faisceau_allumage_retour$;
