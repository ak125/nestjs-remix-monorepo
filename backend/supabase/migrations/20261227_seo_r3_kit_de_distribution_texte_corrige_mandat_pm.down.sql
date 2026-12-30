-- =============================================================================
-- Retour de 20261227_seo_r3_kit_de_distribution_texte_corrige_mandat_pm.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_kit_distribution_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_kit_distribution_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_kit_distribution_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('239', '307', 'S1', 'c5659cd055e4330d8713cdeee24bd3f8', '54693013ccf84701563516faef3adec4',
     'À quoi sert le kit de distribution ?',
     $pm_txt$<p>Le kit de distribution est l'ensemble mécanique qui synchronise le cycle de combustion du moteur. La <strong>courroie de distribution</strong> — courroie crantée entraînée par la roue dentée du vilebrequin — transmet le mouvement à la roue dentée de l'arbre à cames, à la roue dentée de pompe à injection sur les moteurs diesel, et à la <strong>pompe à eau</strong> lorsque celle-ci est entraînée par la courroie.</p>
<p>Chaque composant du kit joue un rôle précis et non substituable :</p>
<ul>
<li>La <strong>courroie de distribution</strong> : guide le cycle d'ouverture et de fermeture des soupapes en parfaite synchronisation avec les mouvements des pistons. Un décalage d'une seule dent peut provoquer un contact pistons-soupapes.</li>
<li>Le <strong>galet tendeur</strong> (manuel ou automatique) : maintient la tension de la courroie dans la plage prescrite par le constructeur, quelle que soit la dilatation thermique.</li>
<li>Le <strong>galet enrouleur</strong> : oriente et guide la courroie pour actionner les organes secondaires (arbre à cames, pompe à injection) sans désalignement.</li>
<li>La <strong>pompe à eau</strong> (selon motorisation) : assure la circulation du liquide de refroidissement dans le bloc moteur. Sur de nombreuses motorisations Renault, PSA, Volkswagen et Toyota, elle est entraînée directement par la courroie — sa défaillance peut provoquer la rupture de la courroie neuve en quelques secondes.</li>
</ul>
<p>Le kit de distribution est situé derrière le <strong>carter de distribution</strong>, sur la face latérale du moteur. L'accès nécessite la dépose de la courroie accessoire et du carter. Le remplacement concerne également les pièces adjacentes : <strong>poulie de vilebrequin</strong>, <strong>poulie d'arbre à cames</strong> et joints d'étanchéité d'arbre si des fuites d'huile sont détectées lors de la dépose.</p>
<p>Contrairement à la courroie d'accessoires (qui entraîne l'alternateur, la direction assistée et le compresseur de climatisation), la courroie de distribution agit directement sur la synchronisation moteur. Sa rupture — même à vitesse réduite — entraîne dans la plupart des cas une casse moteur irréparable par contact entre pistons et soupapes.</p>$pm_txt$),
    ('241', '307', 'S2', '22c3637803e66961b31c297e2e9dd887', 'c01a53c12da301df50ad27ce6d3293fe',
     'Quand changer les kit de distribution :',
     $pm_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Échéance kilométrique ou temps atteinte<br>- Bruit de roulement côté distribution galet<br>- Fuite de liquide de refroidissement pompe à eau<br>- Sifflement au ralenti côté courroie<br>- Jeu dans les galets contrôle visuel<br>- Traces d'usure sur la courroie<br>- Grincement au démarrage à froid$pm_txt$),
    ('conseil-307-S3-1771439258261', '307', 'S3', '60d08aff1cff0e4b937a6e4ab59229ab', 'b7a50db008aacb938c4cf222f24c4526',
     'Comment choisir vos kit de distribution :',
     $pm_txt$<p>Le kit de distribution regroupe des composants dont la compatibilité est liée au code moteur, pas uniquement au modèle de véhicule. Un mauvais choix de kit — courroie de pas incorrect, galets de diamètre différent, ou pompe absente — peut provoquer une rupture de la courroie et une casse moteur par contact pistons-soupapes. Contrôlez chacun des critères suivants avant toute commande.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><b>Code moteur comme référence primaire —</b> Le pas de la courroie (distance entre deux dents en mm), la largeur et le nombre de dents sont liés au code moteur, pas uniquement au modèle. Deux versions du même modèle avec des codes moteur différents (ex. 2.0 HDi DW10 vs DW12) utilisent des kits incompatibles. Relever le code moteur sur le bloc moteur, une étiquette ou une plaque avant toute commande.</li>
  <li><b>Kit avec ou sans pompe à eau —</b> Sur les motorisations où la pompe à eau est entraînée par la courroie de distribution (Renault, Peugeot, Volkswagen, Toyota selon version), elle doit être remplacée simultanément. Un kit sans pompe impose de refaire l'ensemble de la distribution pour remplacer la pompe seule — coût main-d'œuvre doublé.</li>
  <li><b>Matière de la courroie : EPDM ou néoprène —</b> Les courroies en EPDM résistent mieux aux hautes températures (jusqu'à 120 °C en zone distribution sur moteurs turbo) et aux projections d'huile. Le néoprène convient aux motorisations atmosphériques. Vérifier la préconisation constructeur.</li>
  <li><b>Type de galets : roulement intégré —</b> Les galets modernes intègrent un roulement scellé à vie. Vérifier que les galets du kit ne nécessitent pas de lubrification à l'installation. Un galet dur ou rugueux neuf signale un défaut de fabrication.</li>
  <li><b>Intervalle constructeur : km ET années —</b> La courroie de distribution se dégrade par hydrolyse indépendamment du kilométrage. Un véhicule peu roulant mais âgé de 5 à 8 ans (selon constructeur) doit remplacer son kit même si l'intervalle kilométrique n'est pas atteint.</li>
  <li><b>Contrôle des joints de vilebrequin et arbre à cames —</b> Profiter de la dépose de la distribution pour vérifier ces joints. Une fuite d'huile sur ces joints contamine la courroie neuve et réduit sa durée de vie.</li>
  <li><b>Date de fabrication du kit —</b> Les courroies vieillissent en stock. Vérifier la date inscrite sur le conditionnement : un kit stocké plus de 3 ans dans de mauvaises conditions peut être fragile même neuf.</li>
</ul>

<h4>Marques de référence</h4>
<ul>
  <li>Gates, Dayco et Contitech sont en vente dans cette gamme.</li>
</ul>$pm_txt$),
    ('242', '307', 'S4_DEPOSE', '90457348396613c357f55ba6ec343a9c', '67cec674d759e32f67d9adc56f55776a',
     'Démontage d''un kit de distribution :',
     $pm_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/kit-de-distribution">fiche technique Kit de distribution</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Levez et calez le véhicule.<br>- Démontez la roue avant droite.<br>- Démontez l'écran pare-boue avant droit.<br>- Démontez les vis de fixation de la protection sousmoteur.<br>- Démontez la protection sous moteur.<br>- Repérez le cheminement de la <b>courroie d'accessoires</b>.<br>- Démontez la <b>courroie d'accessoires</b>.<br>- Démontez la <b><a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a></b>.<br>- Soutenez le moteur à l'aide d'un cric et une cale de bois.<br>- Démontez le <b><a href="/pieces/support-moteur-247.html">support moteur #LinkGamme_247#</a></b> et la <b>>biellette de suspension moteur-boîte</b> (si nécessaire).<br>- Démontez les carters de la <b>courroie de distribution #LinkGamme_306#</b>.<br>- Repérez le cheminement de la <b>courroie de distribution</b>.<br>- Tournez le moteur à la main dans le sens horaire (côté distribution), pour positionner le trou de l'<b>arbre à cames</b> quasiment en face du trou de la culasse.<br>- Déposez le bouchon de la pige du point mort haut.<br>- Vissez la pige à fond dans le trou du point mort haut.<br>- Tournez le moteur à la main dans le sens horaire (côté distribution), jusqu'au blocage du moteur sur la pige.<br>- Immobilisez la roue dentée d'<b>arbre à cames</b> avec une pige appropriée.<br>- Vérifiez la position de calage du moteur.<br>- Desserrez la fixation du <b>galet tendeur de distribution</b>.<br>- Démontez la <b>courroie de distribution</b>.<br>- Démontez le <b>galet tendeur de distribution</b>.<br>- Démontez le <b>galet enrouleur&nbsp;</b><b>de distribution</b>.<br>- Démontez les fixations de la <b>pompe à eau #LinkGamme_1260#</b>, suivant le niveau d'équipement.<br>- Démontez la <b>pompe à eau</b>.$pm_txt$),
    ('243', '307', 'S4_REPOSE', '22f51b0db8625744967dc2915da326bc', '29a8033307673aa610a166abfa0458ff',
     'Remontage du kit de distribution :',
     $pm_txt$- Vérifier que la <b>courroie de distribution #LinkGamme_306#</b> neuve au même nombre de dents que la courroie démonté.<br>- Contrôler que les galets neufs sont identiques aux galets démontés.<br>- Contrôler que la <b>pompe à eau #LinkGamme_1260#</b> est identique à la pompe démontée.<br>- Remontez les galets tendeurs et enrouleurs.<br>- Remontez la <b>pompe à eau</b>.<br>- Serrez les fixations de la <b>pompe à eau</b>.<br>- Contrôlez la position des repères du <b>galet tendeur&nbsp;</b><b>de distribution</b>&nbsp;par rapport à la culasse.<br>- Contrôlez la position des repères de la roue dentée de l'<b>arbre à cames</b> et de la <b>roue dentée de vilebrequin</b>.<br>- Remettre en place la&nbsp;<b>courroie de distribution</b>&nbsp;en tenant compte de son cheminement.<br>- Réglez la tension de la <b>courroie de distribution</b> avec le <b>galet tendeur</b>.<br>- Si le <b>galet tendeur&nbsp;</b><b>de distribution</b>&nbsp;est automatique : il peut être équipé d'une bride de maintient qui facilite la pose de la courroie. Dans le cas d'un <b>galet tendeur</b> automatique sans bride de maintient,il faut détendre le système de poussé du galet en même temps qu'on repositionne la courroie.<br>- Si le <b>galet tendeu</b>r&nbsp;<b>de distribution</b>&nbsp;est manuel : en général une courroie correctement tendue doit pouvoir faire un quart de tour dans son épaisseur en la prenant par le bout des doigts(entre l'index et le pouce). Faire le test au milieu de la portion la plus longue entre deux équipements (arbre à cames ou vilebrequin ou tendeurs).<br>- Tournez le <b>galet tendeur</b>&nbsp;<b>de distribution&nbsp;</b>dans le sens inverse des aiguilles d'une montre.<br>- Amenez le repère mobile à côté du repère fixe du <b>galet tendeur&nbsp;</b><b>de distribution</b>.<br>- Serrez l'écrou du <b>galet tendeur&nbsp;</b><b>de distribution</b>.<br>- Tournez six fois le vilebrequin.<br>- Immobilisez le <b><a href="/pieces/volant-moteur-577.html">volant moteur #LinkGamme_577#</a></b>.<br>- Contrôlez la position des repères de vilebrequin et de l'<b>arbre à cames</b>.<br>- Démontez les outils de blocage de la roue dentée d'<b>arbre à cames</b> et du vilebrequin.<br>- Remontez les carters de la <b>courroie de distribution</b>.<br>- Remontez le <b>support moteur #LinkGamme_247#</b> et la <b>biellette de suspension moteur-boîte</b>.<br>- Remontez la <b>poulie de vilebrequin</b>.<br>- Remontez la <b>courroie d'accessoires</b>.<br>- Remontez la protection sous moteur.<br>- Remontez le pare-boue.<br>- Remontez la roue.<br>- Descendre le véhicule.<br>- Resserrez la roue.<br>- Contrôler le bonfonctionnement de la distribution.<br>- Vérifiez que la <b>courroie de distribution</b> présente une tension correcte en accélérant par à coups :<br>- Si la courroie n'est pas assez tendue, elle n'accroche pas suffisamment aux poulies lors de l'accélération et donc patine, créant ainsi un sifflement.<br>- Si la courroie est trop tendue, elle exerce une tension trop importante sur les roulements qui se font entendre (sorte de ronflement) à la décélération.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/kit-de-distribution">fiche technique Kit de distribution</a>.</p>$pm_txt$),
    ('conseil-307-S5-1771439220654', '307', 'S5', '237b83344409d1bab58630095a4225d8', '0cf0471e29a5dec9dd91cd626f2fef16',
     'Erreurs à éviter avec les kit de distribution :',
     $pm_txt$<p>Le kit de distribution est l'intervention préventive la plus critique sur les moteurs à courroie. Une erreur de montage peut provoquer une casse moteur immédiate au démarrage.</p>
<ol>
  <li><strong>Remplacement de la courroie seule sans les galets et la pompe à eau</strong> — galets et pompe à eau s'usent en même temps que la courroie → remplacer obligatoirement l'ensemble du kit en une seule intervention</li>
  <li><strong>Mauvais calage de la distribution lors du remontage</strong> — un calage décalé d'une dent détruit le moteur par contact soupapes/pistons → toujours bloquer le moteur sur le point mort haut avec les outils de calage dédiés au modèle</li>
  <li><strong>Mélange de composants de marques différentes dans le kit</strong> — les composants d'un kit doivent être issus du même fabricant pour garantir la compatibilité des tolérances → ne jamais mélanger courroie Gates avec galets SKF par exemple</li>
  <li><strong>Mauvaise tension de courroie après montage</strong> — trop tendue : usure prématurée et bruit ; trop lâche : saut de dent possible → respecter la procédure de tension spécifique au moteur (outil de tension ou méthode constructeur)</li>
  <li><strong>Oubli de remettre le liquide de refroidissement si la pompe à eau est changée</strong> — une pompe à eau neuve sans liquide provoque une surchauffe immédiate → faire la purge du circuit de refroidissement complet après tout remplacement de pompe à eau</li>
</ol>$pm_txt$),
    ('conseil-307-S6', '307', 'S6', '543426c77918dca2f67c9b8e978fe8e0', '1e58e79b0b694c70440dbeefc20f3e9b',
     'Vérifications après remplacement — Kit de distribution',
     $pm_txt$<p>Le kit de distribution regroupe courroie, tendeur, galets et pompe à eau sur de nombreux moteurs. Après pose, une série de contrôles précis garantit que la distribution est correctement synchronisée et que le moteur peut être remis en service sans risque.</p>
<ul>
<li><strong>Calage de la distribution aux repères constructeur :</strong> vérifier l'alignement des marques sur la poulie de vilebrequin, le pignon d'arbre à cames et le galet tendeur. Faire tourner le moteur à la main de deux tours complets (720 °) et reconfirmer les repères — aucune déviation acceptable.</li>
<li><strong>Tension de courroie mesurée :</strong> contrôler la tension à l'aide d'un tensiomètre si disponible ou selon la méthode constructeur (pression au doigt, déflexion de 10 à 15 mm au milieu du brin tendu). Un galet tendeur neuf doit être positionné selon le couple de serrage prescrit (valeur courante : 20 à 25 N·m selon moteur).</li>
<li><strong>Galets et tendeurs tournant librement :</strong> avant pose de la courroie, vérifier à la main que les galets neufs tournent sans jeu axial ni résistance. Un galet dur ou rugueux en neuf indique un défaut de fabrication à traiter sous garantie.</li>
<li><strong>Absence de fuite pompe à eau (si remplacée) :</strong> après démarrage et montée en température à 90 °C, inspecter visuellement la pompe sous tous les angles. Toute trace de liquide de refroidissement autour de la bride ou du joint d'étanchéité impose un démontage immédiat.</li>
<li><strong>Sifflement ou grincement au démarrage à froid absent :</strong> au premier démarrage, écouter spécifiquement la zone distribution pendant 60 secondes. Un grincement persistant signale une courroie mal tendue ou un galet en contact frottant avec le carter.</li>
<li><strong>Niveau de liquide de refroidissement vérifié :</strong> si la pompe à eau fait partie du kit, purger le circuit de refroidissement après remplissage et attendre que la température se stabilise avant de valider l'absence de bulle d'air (voyant température stable, chauffage fonctionnel).</li>
<li><strong>Scan OBD sans code de calage :</strong> vérifier l'absence de codes P0016, P0017, P0340, P0345 après le premier cycle de chauffe. Ces codes confirment un problème de synchronisation nécessitant une repose immédiate.</li>
</ul>$pm_txt$),
    ('conseil-307-S7-1771439220701', '307', 'S7', 'ece46464be55eafac6ac3c2bb4888951', 'f2210dc28f2fdc822ee952c963276ced',
     'Pièces à contrôler et à remplacer avec le kit de distribution',
     $pm_txt$<p>La distribution est démontée : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Si la courroie de distribution l'entraîne, remplacez-la en même temps. Vous évitez un deuxième démontage en cas de fuite.</li>
<li><strong><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bagues d'étanchéité moteur</a></strong> : Cherchez une fuite d'huile au vilebrequin et à l'arbre à cames, côté distribution. Remplacez une bague qui fuit : l'huile abîme la courroie neuve.</li>
<li><strong><a href="/pieces/thermostat-316.html">Thermostat</a></strong> : Sur certains moteurs, il est accessible quand la pompe à eau est retirée. Contrôlez-le si le moteur chauffe trop par moments.</li>
<li><strong><span data-gamme-link="unresolved">Liquide de refroidissement</span></strong> : La vidange est obligatoire si vous changez la pompe à eau. Mettez le liquide indiqué par la notice du constructeur, puis purgez le circuit.</li>
<li><strong><span data-gamme-link="unresolved">Galets tendeur et enrouleur</span></strong> : Ils sont fournis dans le kit. Ne remontez jamais les anciens galets avec une courroie neuve.</li>
</ul>$pm_txt$),
    ('conseil-307-S8-1771439258376', '307', 'S8', 'b5db86a805e8e13b096ae0d17965d01f', '60f92352b3215d0aad4e787e25e7f281',
     'Questions fréquentes sur les kit de distribution :',
     $pm_txt$<details><summary><b>Que contient un kit de distribution ?</b></summary><p>Courroie + galet tendeur + galet(s) enrouleur(s) + pompe à eau (selon kit). Certains kits incluent aussi les joints et vis.</p></details>
<details><summary><b>Kit avec ou sans pompe à eau ?</b></summary><p>Avec pompe recommandé. La pompe est entraînée par la courroie. Si elle grippe, elle peut bloquer la courroie et la faire casser.</p></details>
<details><summary><b>Peut-on monter un kit soi-même ?</b></summary><p>Déconseillé sans expérience. Le calage de la distribution est critique. Une dent de décalage peut endommager le moteur au démarrage.</p></details>
<details><summary><b>Quelles sont les erreurs fréquentes à éviter ?</b></summary><p>Acheter un kit sans pompe à eau pour économiser. Mal caler le moteur au remontage. Ne pas contrôler le jeu des galets avant achat.</p></details>
<details><summary><b>Comment faire un diagnostic rapide ?</b></summary><p>Kilométrage proche de l'échéance → kit complet. Bruit de roulement → galet suspect. Fuite liquide → pompe à eau. Les 3 → kit urgent.</p></details>$pm_txt$),
    ('conseil-307-S_GARAGE-1775519653930', '307', 'S_GARAGE', '8bd428d76c1874f648afefaebd4a14ef', '47c88dd5d7831b7b3219f66f4909e352',
     'Quand confier le remplacement des kit de distribution à un professionnel :',
     $pm_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_kit_distribution_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_kit_distribution_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PM kit_distribution_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_distribution_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_kit_distribution_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_kit_distribution_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_kit_distribution_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PM kit_distribution_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_kit_distribution_r3_retour$;
