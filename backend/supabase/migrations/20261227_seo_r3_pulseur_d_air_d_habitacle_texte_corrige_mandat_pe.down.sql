-- =============================================================================
-- Retour de 20261227_seo_r3_pulseur_d_air_d_habitacle_texte_corrige_mandat_pe.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $pe_pulseur_air_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pe_pulseur_air_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pe_pulseur_air_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-2669-S1', '2669', 'S1', '3d7c7c54c56c4232823724a3b9884925', '7853f4a1c297e947d13a0f661b7bd0c7',
     NULL,
     $pe_txt$Le pulseur d'air d'habitacle (ou ventilateur d'habitacle) est le moteur électrique qui souffle l'air dans l'habitacle pour le chauffage, la ventilation et la climatisation. Il NE refroidit PAS le moteur — c'est le ventilateur de refroidissement qui remplit ce rôle. Le pulseur aspiré l'air extérieur (ou recirculé) à travers le filtre d'habitacle, puis le propulse à travers le radiateur de chauffage ou l'évaporateur de climatisation.<br><br><b>Niveau de difficulté :</b> Facile à intermédiaire — le pulseur est généralement accessible derrière la boîte à gants ou sous le tableau de bord côté passager. Comptez 30 min à 1h30.<br><b>Outils :</b> tournevis, douilles (fixation), outil de démontage clips plastique.<br><br>Pièces liées : <b>résistance de pulseur</b> (régule les vitesses de ventilation), <b>filtre d'habitacle</b>, <b>commande de ventilation</b>.$pe_txt$),
    ('conseil-2669-S2', '2669', 'S2', '958365444d0ac0963fca82ac477c2ba4', '67c4e1a912f57875be03feaca8c55e82',
     NULL,
     $pe_txt$Pas de périodicité fixe. Durée de vie variable — dépend de l'utilisation de la ventilation et de l'état du filtre d'habitacle.<br><b>Symptômes de défaillance :</b><br><ul><li>Aucune ventilation quelle que soit la vitesse sélectionnée — pulseur HS (moteur grillé ou connecteur coupé)</li><li>Seulement certaines vitesses de ventilation fonctionnent — résistance de pulseur grillée (pas le pulseur lui-même)</li><li>Bruit de grincement ou frottement à la mise en marche — roulement du moteur usé ou débris dans la turbine</li><li>Ventilation qui démarre puis s'arrête de façon aléatoire — moteur thermiquement fatigué, il coupe en surchauffe et reprend en refroidissant</li><li>Odeur de brûlé à l'enclenchement du chauffage — moteur électrique en court-circuit interne</li><li>Fusible pulseur qui grille — le moteur consomme trop de courant (roulement grippé)</li></ul>$pe_txt$),
    ('conseil-2669-S3', '2669', 'S3', '7e32d858b1fdd894471659890b11dd20', 'ffacb9275748f3c59b1575a7652a9652',
     NULL,
     $pe_txt$Pour choisir le bon pulseur d'air :<br><ul><li><b>Avec ou sans cage d'écureuil :</b> certains pulseurs sont vendus avec la turbine intégrée, d'autres sans — vérifier si votre véhicule nécessite l'ensemble ou le moteur seul</li><li><b>Tension et puissance :</b> 12V sur la majorité des véhicules, vérifier l'ampérage (5 à 30A selon le modèle)</li><li><b>Sens de rotation :</b> horaire ou anti-horaire selon le montage dans le boîtier de ventilation — un pulseur inversé souffle vers l'extérieur au lieu de vers l'habitacle</li><li><b>Marques :</b> Valeo, Behr/Mahle, Denso (premium OES), NRF, Nissens, Hella (standard) — les adaptables bas de gamme ont des roulements moins durables</li><li><b>Budget :</b> 50 à 200 EUR — tester la résistance de pulseur (5-15 EUR) avant de remplacer le pulseur complet</li></ul>$pe_txt$),
    ('conseil-2669-S4_DEPOSE', '2669', 'S4_DEPOSE', '961145542e8be41f89c057df5a8ec3e1', 'b723f78a8d49ebf5028879cc61be69d9',
     NULL,
     $pe_txt$<b>1.</b> Débrancher la batterie.<br><b>2.</b> Déposer la boîte à gants ou le cache sous le tableau de bord côté passager (clips + vis).<br><b>3.</b> Localiser le pulseur dans le boîtier de ventilation (cylindre noir avec connecteur électrique).<br><b>4.</b> Débrancher le connecteur électrique du pulseur.<br><b>5.</b> Dévisser les vis de fixation du pulseur sur le boîtier (2 à 3 vis ou clips quart de tour).<br><b>6.</b> Extraire le pulseur en le faisant pivoter — la turbine (cage d'écureuil) est plus large que l'ouverture, il faut trouver l'angle de sortie.<br><b>7.</b> Nettoyer le logement dans le boîtier de ventilation (feuilles, débris) avant montage du neuf.$pe_txt$),
    ('664', '2669', 'S4_REPOSE', '26e1b3cf49dbe4eedf8ae533515816fb', 'b87011a6b37f14cd0b9541619a9df651',
     'Remontage du pulseur d''air d''habitacle : procédure complète',
     $pe_txt$<p>Le remontage d'un pulseur d'air d'habitacle est une opération accessible mais qui demande de vérifier en amont que c'est bien le pulseur (moteur de ventilation) qui est défaillant, et non la résistance de pulseur — qui contrôle les vitesses de ventilation. Si seules certaines vitesses ne fonctionnent pas, c'est la résistance à remplacer, et non le pulseur. Une fois le bon diagnostic établi, le remontage suit la dépose en sens inverse.</p>
<ol>
<li><strong>Contrôler la conformité du pulseur neuf</strong> — Comparer le <b>pulseur d'air neuf</b> avec celui déposé : diamètre de la turbine, forme du connecteur électrique, sens de l'entrée d'air. Un pulseur de diamètre ou de forme différente ne s'adapte pas dans le boîtier de chauffage et vibre contre les parois.</li>
<li><strong>Vérifier l'état du boîtier de pulseur</strong> — Inspecter l'intérieur du boîtier de ventilation pour détecter d'éventuelles feuilles, insectes ou débris qui auraient causé le blocage ou l'usure prématurée de l'ancien pulseur. Nettoyer le boîtier avant d'installer le neuf.</li>
<li><strong>Contrôler ou remplacer le filtre d'habitacle</strong> — Vérifier l'état du <b>filtre d'habitacle</b> (filtre à pollen ou charbon actif). Un filtre très encrassé crée une contre-pression qui fatigue le moteur de pulseur et réduit le débit d'air. Le remplacer si nécessaire lors de cette même intervention.</li>
<li><strong>Mettre en place le pulseur dans son logement</strong> — Introduire la turbine du <b>pulseur d'air</b> dans le boîtier de chauffage en orientant le moteur selon la position d'origine. La turbine ne doit pas frotter contre les parois du boîtier.</li>
<li><strong>Visser les fixations du pulseur</strong> — Serrer les <b>vis de fixation du pulseur</b> au couple approprié. Un pulseur mal fixé vibre et génère des bruits de roulement à toutes les vitesses de ventilation, même après remplacement.</li>
<li><strong>Reconnecter le connecteur électrique</strong> — Brancher le <b>connecteur électrique du pulseur d'air</b> jusqu'au déclic de verrouillage. Un connecteur mal engagé provoque un contact intermittent et une ventilation aléatoire.</li>
<li><strong>Remonter la boîte à gants et le tableau de bord</strong> — Remettre en place la <b>boîte à gants</b> et, si déposé, le panneau de tableau de bord côté passager. Vérifier le bon engagement de tous les clips de fixation avant de fermer.</li>
<li><strong>Rebrancher la batterie et tester toutes les vitesses</strong> — Rebrancher la <b>batterie</b>. Mettre le contact et tester le pulseur sur toutes les vitesses (de 1 à 4 ou jusqu'au maximum selon modèle). Vérifier l'absence de bruit de vibration ou de frottement à chaque régime. Contrôler le bon fonctionnement du chauffage et, si équipé, de la climatisation.</li>
</ol>$pe_txt$),
    ('conseil-2669-S5', '2669', 'S5', 'e110b50abbd894b45ec4afd504db1f54', '9a8bbe9edd3aa08d71f86d5339f3099c',
     NULL,
     $pe_txt$Erreurs fréquentes avec le pulseur d'air :<br><ul><li>Remplacer le pulseur alors que seule la résistance de pulseur est en cause — si certaines vitesses fonctionnent et d'autres non, c'est la résistance (5-15 EUR) pas le moteur (50-200 EUR). Tester d'abord</li><li>Ne pas vérifier le fusible et le relais avant de tout démonter — un fusible grillé est la cause la plus fréquente et la moins coûteuse</li><li>Oublier de remplacer le filtre d'habitacle en même temps — un filtre colmaté fait forcer le pulseur neuf et réduit sa durée de vie</li><li>Forcer l'extraction du pulseur sans trouver l'angle de sortie — la turbine (cage d'écureuil) est fragile, les pales cassent si on force</li><li>Ne pas nettoyer le boîtier de ventilation des feuilles et débris — les débris aspirés par le pulseur neuf bloquent la turbine et grillent le moteur</li><li>Confondre pulseur d'air d'habitacle et ventilateur de refroidissement moteur — les deux sont des moteurs avec hélice mais n'ont rien en commun</li></ul>$pe_txt$),
    ('conseil-2669-S6', '2669', 'S6', '8be1d06b7c2489122f7e9dd515c0028b', 'b99bec9208a034758dee11f0adfd8e16',
     NULL,
     $pe_txt$Après le remplacement du pulseur :<br><ul><li><b>Test toutes vitesses :</b> vérifier que toutes les vitesses de ventilation fonctionnent (1 à 4 ou auto) — si la vitesse max fonctionne mais pas les intermédiaires, la résistance est à remplacer aussi</li><li><b>Débit d'air :</b> en vitesse max, le flux d'air doit être puissant et régulier aux bouches de ventilation</li><li><b>Bruit :</b> aucun grincement ni vibration — un bruit au premier démarrage indique un mauvais positionnement de la turbine dans le boîtier</li><li><b>Filtre d'habitacle :</b> profiter de l'accès pour installer un filtre neuf</li><li><b>Étanchéité boîtier :</b> vérifier que le joint d'étanchéité du pulseur est correctement positionné — un joint mal placé laisse passer de l'air non filtré</li></ul>$pe_txt$),
    ('conseil-2669-S7-1771439225627', '2669', 'S7', '4260e4218dbe17b869eb5461cbfe8403', '124bdb08fc6aac4b6e6672d68d2524a0',
     'Pièces à contrôler et à remplacer avec les pulseur d''air d''habitacle :',
     $pe_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un pulseur d'air d'habitacle ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le pulseur d'air d'habitacle compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon pulseur d'air d'habitacle est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un pulseur d'air d'habitacle défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/commande-de-ventilation">commande de ventilation</a></b><br>- <b><a href="/pieces/compresseur-de-climatisation">compresseur de climatisation #LinkGamme_447#</a></b><br>- <b><a href="/pieces/condenseur-de-climatisation">condenseur de climatisation #LinkGamme_448#</a></b><br>- <b><a href="/pieces/detendeur-de-climatisation">détendeur de climatisation</a></b><br>- <b><a href="/pieces/evaporateur-de-climatisation">évaporateur de climatisation</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/radiateur-de-chauffage">radiateur de chauffage #LinkGamme_467#</a></b>$pe_txt$),
    ('conseil-2669-S8-1771509165775', '2669', 'S8', '35c64cd13fc731c0e77b698f346b7944', 'f97e0aed55b86430d1a32141e0a40576',
     'Questions fréquentes sur les pulseur d''air d''habitacle :',
     $pe_txt$<details><summary><b>Comment choisir Pulseur d'air d'habitacle compatible avec mon véhicule</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Pulseur d'air d'habitacle ?</b></summary><p>En cas de aucune ventilation soit vitesse sélectionnée ou de dégradation</p></details>
<details><summary><b>Puis-je monter Pulseur d'air d'habitacle sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$pe_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pe_pulseur_air_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pe_pulseur_air_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PE pulseur_air_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pe_pulseur_air_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pe_pulseur_air_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pe_pulseur_air_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pe_pulseur_air_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air_r3_retour : une autre colonne a changé';
  END IF;
END
$pe_pulseur_air_r3_retour$;
