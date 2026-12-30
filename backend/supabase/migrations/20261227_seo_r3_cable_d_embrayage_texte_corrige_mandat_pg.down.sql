-- =============================================================================
-- Retour de 20261227_seo_r3_cable_d_embrayage_texte_corrige_mandat_pg.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_cable_embrayage_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_cable_embrayage_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_cable_embrayage_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('385', '478', 'S1', '239e032717b521911b114fac70d51175', '7431993f9eb6d537f274205b66abea06',
     'Rôle et fonctionnement d''un câble d''embrayage :',
     $pg_txt$Le <b>câble d'embrayage</b> relie la <b>pédale d'embrayage</b> à la <b>fourchette</b>. Il est composé d'un câble métallique à l'intérieur d'une gaine. Lorsqu'on appui sur la <b>pédale d'embrayage</b> le câble qui est fixé à la <b>fourchette</b> actionne (appuie ou tire) la <b><a href="/pieces/butee-d-embrayage-48.html">butée d'embrayage #LinkGamme_48#</a></b> qui va à son tour permettre le passage du rapport de vitesses en appuyant sur le diaphragme du <b>mécanisme d'embrayage #LinkGamme_261#</b>&nbsp;pour le séparer du <b>disque d'embrayage #LinkGamme_262#</b>.<br>Il y a deux types de <b>câbles d'embrayage</b>&nbsp;:<br>- <b>Câble d'embrayage</b> à réglage automatique.<br>- <b>Câble d'embrayage</b> à réglage manuel.<br><br><a href="/reference-auto/cable-d-embrayage">En savoir plus : câble d'embrayage — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-cable-d-embrayage">Bruit Câble d'embrayage : causes et diagnostic</a></p>$pg_txt$),
    ('387', '478', 'S2', '7c949dd75375467e7ab2571008f9c093', '2d5e59609b970814084a49d4744ccfe9',
     'Symptômes et pannes d''un câble d''embrayage :',
     $pg_txt$Un <b>câble d'embrayage</b> usé présente plusieurs symptômes&nbsp;:<br>- Passage de vitesses difficile.<br>- <b>Pédale d'embrayage</b> dur à cause du grippage du câble.<br>Un <b>câble d'embrayage</b> défaillant et qu'il n'est remplacé à temps&nbsp;peut entraîner plusieurs pannes&nbsp;:<br>- Usure de la <b>butée d'embrayage #LinkGamme_48#</b> et de la <b><a href="/pieces/fourchette-d-embrayage-3419.html">fourchette d'embrayage</a></b>.<br>- Usure du <b>kit d'embrayage #LinkGamme_479#</b>.<br><br><a href="/diagnostic-auto/bruit-cable-d-embrayage">Diagnostic complet : identifier une panne de câble d'embrayage</a>

<br><br><b>Symptômes détaillés et vérifications</b><br>
Un <b>câble d'embrayage cassé ou en fin de vie</b> envoie des signaux de plus en plus nets avant de lâcher complètement. Voici les symptômes caractéristiques à ne pas négliger&nbsp;:<br>
<ul>
<li><b>Pédale d'embrayage dure ou difficile à enfoncer&nbsp;:</b> signe typique d'un câble qui se grippe dans sa gaine, souvent dû à la corrosion ou à l'usure des fils internes.</li>
<li><b>Point de patinage très haut ou très bas&nbsp;:</b> un câble détendu ou partiellement cassé modifie le point d'engagement, rendant les départs hésitants.</li>
<li><b>Craquement ou grincement à la pédale&nbsp;:</b> peut indiquer un câble effiloché en frottement dans la gaine, ou une gaine elle-même détériorée.</li>
<li><b>Câble visible effiloché ou rouillé&nbsp;:</b> une inspection sous capot ou sous véhicule permet parfois de constater directement l'usure des fils.</li>
<li><b>Embrayage qui ne débraye pas complètement&nbsp;:</b> le câble ne tire plus suffisamment la fourchette, entraînant des difficultés à passer les vitesses.</li>
<li><b>Pédale qui reste enfoncée au plancher&nbsp;:</b> signe d'une rupture franche du câble — le véhicule est immobilisé.</li>
</ul>
<br><b>Hypothèses à explorer</b><br>
Ces symptômes peuvent indiquer&nbsp;: un câble effiloché progressivement, une gaine fendue laissant entrer l'humidité, un réglage de tension inadapté, ou une rupture complète. Un câble usé peut également accélérer l'usure de la butée d'embrayage et de la fourchette.<br>
<br><b>Vérifications non-invasives (à faire soi-même)</b><br>
<ul>
<li>Évaluer la résistance à la pédale&nbsp;: une résistance irrégulière ou une pédale qui accroche en cours de course signale un câble à inspecter.</li>
<li>Inspecter le câble visible (côté pédale et côté boîte) à la recherche de fils dénudés, de rouille ou d'effilochage.</li>
<li>Vérifier le réglage de la tension du câble&nbsp;: un jeu excessif ou une tension trop forte peut être rectifié avant remplacement si le câble est encore sain.</li>
<li>Contrôler l'état de la gaine&nbsp;: une gaine fendue ou écrasée compromet la lubrification du câble et accélère son usure.</li>
</ul>
<br>Pour un diagnostic personnalisé adapté à votre véhicule, utilisez notre <a href="/diagnostic-auto">outil de diagnostic gratuit</a>.$pg_txt$),
    ('389', '478', 'S4_REPOSE', 'ca2b478832099023e2b53b39abc0f70e', '451fe159a45192cddcb0114cb9121959',
     'Remontage d''un câble d''embrayage :',
     $pg_txt$- Vérifiez que le <b>câble d'embrayage</b> neuf est de la même longueur que celui démonté.<br>- Contrôlez l'état d'usure de la <b>butée d'embrayage #LinkGamme_48#</b> et la remplacée si nécessaire.<br>- Contrôlez l'état d'usure du <b>kit d'embrayage #LinkGamme_479#</b> et le remplacé si nécessaire.<br>- Faire passer le <b>câble d'embrayage</b> dans l'orifice allant côté pédalier.<br>- Accrochez le câble à la <b>pédale d'embrayage</b>.<br>- Mettre en place l'arrêt de gaine de câble dans l'orifice.<br>- Remontez l'arrêt de gaine côté boîte de vitesses.<br>- Mettre en place le <b>câble d'embrayage</b> sur la biellette de la <b>fourchette d'embrayage #LinkGamme_3419#</b>.<br>- Contrôlez que le <b>câble d'embrayage</b> est bien mis en place.<br>- Remontez le bac de la <b>batterie</b>.<br>- Remontez la <b>batterie</b>.<br>- Remontez le <b>filtre à air #LinkGamme_8#</b>.<br>- Rebranchez la <b>batterie</b>.<br>- Contrôlez le bon fonction du <b>système d'embrayage</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/cable-d-embrayage">fiche technique Câble d'embrayage</a>.</p>$pg_txt$),
    ('conseil-478-S3-1771439237630', '478', 'S3', 'a28bf5cd9fb1bb5d106d09d155be5772', '4c5ca29548b6f2cc1a6bdb500683418f',
     'Comment bien choisir — Câble d''embrayage',
     $pg_txt$<p>Le câble d'embrayage transmet mécaniquement l'effort de la pédale vers la fourchette d'embrayage sur les véhicules à commande mécanique (par opposition aux systèmes hydrauliques). Ce composant est soumis à des milliers de cycles de traction par an, et son usure se manifeste progressivement avant la rupture. Un câble mal dimensionné en longueur ou en diamètre fausse le réglage du jeu de pédale et peut rendre le débrayage incomplet.</p>
<ul>
<li><strong>Longueur totale du câble (gaine + toron) — mesure sur l'original</strong> — La longueur du câble est spécifique au véhicule et au positionnement du point de fixation sur le mécanisme. Un câble trop court impose une tension permanente sur la fourchette et use prématurément la butée d'embrayage ; un câble trop long dépasse les possibilités de réglage de la patte de tension.</li>
<li><strong>Diamètre du toron acier et charge de rupture minimale</strong> — Le toron est l'âme métallique tressée qui supporte la charge. Les câbles d'embrayage courants ont un toron de 3 à 5 mm de diamètre avec une charge de rupture entre 8 et 15 kN. Utiliser un câble de diamètre inférieur à l'origine réduit la marge de sécurité avant rupture, particulièrement sur les véhicules à moteur puissant ou avec embrayage renforcé.</li>
<li><strong>Type de terminal (olive) aux deux extrémités : rotule, tige filetée ou embout cylindrique</strong> — L'extrémité côté pédale et l'extrémité côté fourchette utilisent des terminaux différents selon le constructeur. Un mauvais type d'embout côté fourchette empêche l'encliquetage ou crée un jeu axial qui génère un retour d'effort sous le pied et une course de pédale instable.</li>
<li><strong>Matériau de la gaine et revêtement intérieur</strong> — La gaine externe protège le toron et guide sa course. Les gaines modernes sont tressées acier avec revêtement intérieur PTFE (polytétrafluoroéthylène) qui supprime la nécessité de lubrification. Les gaines sans PTFE (câbles d'origine ancienne génération) nécessitent un graissage au montage avec une graisse câble spécifique.</li>
<li><strong>Compatibilité avec le système de réglage : réglage automatique ou manuel</strong> — Certains véhicules équipent un réglage automatique du câble (tendeur à cliquet intégré à la gaine). Ce système absorbe l'allongement progressif du câble neuf au rodage. Ces câbles ont un embout de gaine spécifique et ne peuvent pas être remplacés par un câble à réglage manuel sans modifier la fixation côté carrosserie.</li>
<li><strong>État de la gaine de guidage au passage de carrosserie — vérifier avant montage</strong> — Le câble passe dans un passe-cloison en caoutchouc qui le protège de l'humidité et de la chaleur. Si ce passe-cloison est craquelé ou absent, l'humidité pénètre dans la gaine, corrode le toron depuis l'intérieur et provoque une rupture sur le câble neuf dans les 12 à 24 mois.</li>
<li><strong>Câble avec ou sans gaine pré-montée — vérifier ce qui est fourni</strong> — Certains câbles sont vendus toron seul (pour réutiliser la gaine d'origine en bon état) ; d'autres sont livrés avec gaine complète. Si la gaine d'origine est froissée, coudée ou corrodée, il faut impérativement commander un câble avec gaine neuve intégrée.</li>
</ul>$pg_txt$),
    ('conseil-478-S7-1771439202173', '478', 'S7', 'edf88016ea02e06b9e6eebcb30395817', '536271a1117f02afb03352a59249864f',
     'Pièces à contrôler et à remplacer avec le câble d''embrayage',
     $pg_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Comment régler un câble d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Le réglage se fait via l'<strong>écrou de réglage</strong> situé sur la fourchette d'embrayage (côté boîte de vitesses) ou au niveau de la pédale. Tournez l'écrou pour obtenir un jeu de <strong>1 à 2 cm</strong> en haut de course de pédale. Sur les câbles à rattrapage automatique, appuyez à fond sur la pédale 10 fois puis vérifiez le point de patinage — il doit être au tiers inférieur de la course.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Câble ou commande hydraulique : quelle différence ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Le <strong>câble</strong> est mécanique (gaine + câble acier) — simple, léger, pas de purge. La <strong>commande hydraulique</strong> utilise un émetteur + récepteur + liquide de frein — plus douce mais nécessite une purge en cas d'intervention. Les véhicules récents (post-2005) utilisent majoritairement l'hydraulique. Le câble reste courant sur les utilitaires et les citadines d'entrée de gamme.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quel est le prix d'un câble d'embrayage ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Un câble d'embrayage coûte entre <strong>15 € et 60 €</strong> selon le véhicule. La main-d'œuvre est de 30 minutes à 1h30 selon l'accessibilité. Au total, comptez <strong>50 à 150 €</strong> tout compris. C'est l'une des réparations d'embrayage les moins chères.</p>
</div></div>
<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question">
<h3 itemprop="name">Quels sont les signes d'un câble d'embrayage à remplacer ?</h3>
<div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer">
<p itemprop="text">Les signes typiques : <strong>pédale dure ou qui accroche</strong>, point de patinage très haut, pédale qui ne revient pas seule, bruits de frottement. Un câble effiloché peut lâcher sans prévenir — si vous sentez des à-coups à la pédale ou des brins visibles sur la gaine, remplacez sans attendre.</p>
</div></div>
</div>
<hr>
<p>Contrôlez aussi ces pièces lors du remplacement du câble d'embrayage :</p>
<ul>
<li><strong><a href="/pieces/butee-d-embrayage-48.html">Butée d'embrayage</a></strong> : Si le câble était dur, elle a pu trop forcer. Vérifiez son état et son jeu.</li>
<li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d'embrayage</a></strong> : Si le câble a cassé en roulant, faites contrôler l'usure du disque et du mécanisme.</li>
<li><strong><a href="/pieces/volant-moteur-577.html">Volant moteur</a></strong> : Sur un volant bimasse, en deux parties, un à-coup d'embrayage peut révéler une usure. Faites-le contrôler.</li>
<li><strong><span data-gamme-link="unresolved">Fourchette d'embrayage</span></strong> : Vérifiez l'usure de son point d'appui et l'absence de fissure.</li>
<li><strong><span data-gamme-link="unresolved">Pédalier et axe</span></strong> : Vérifiez que l'axe de la pédale n'est pas grippé : la pédale devient dure, comme avec un câble usé.</li>
</ul>
<p>Un câble effiloché peut lâcher sans prévenir : remplacez-le sans attendre.</p>$pg_txt$),
    ('conseil-478-S_GARAGE-1775229751798', '478', 'S_GARAGE', '1a156d855d61562e72e8fec8de7d50b5', '37ef6e3833e28fd5ec7de40c8ac466a0',
     'Quand confier le remplacement des câble d''embrayage à un professionnel :',
     $pg_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pg_txt$),
    ('conseil-478-S5-1771439202121', '478', 'S5', '225131f7974889dec01a0dc19a9db871', 'a8ada66e71cc6381f67398cf5d90752c',
     'Erreurs à éviter avec les câble d''embrayage :',
     $pg_txt$<b>Erreurs fréquentes avec le câble d'embrayage :</b><br><br>- ❌ <b>Ne pas graisser la gaine</b> — un câble neuf dans une gaine sèche durcira rapidement. Graisser les deux extrémités au montage.<br>- ❌ <b>Mal régler le jeu de garde</b> — trop de jeu = embrayage qui patine. Pas assez = embrayage qui ne débraye pas complètement. Le jeu typique à la pédale est de 10 à 20 mm.<br>- ❌ <b>Plier le câble lors du passage</b> — un rayon de courbure trop serré provoque un effort excessif et une usure prématurée.<br>- ❌ <b>Oublier de vérifier la fourchette d'embrayage</b> — si la fourchette est usée ou fissurée, le câble neuf cassera rapidement. Vérifier aussi la rotule d'appui.<br>- ❌ <b>Monter un câble de longueur incorrecte</b> — vérifier la longueur totale et le type d'embouts (rotule, chape, clip). Les câbles OES Cofle ou TRW sont les plus fiables.$pg_txt$),
    ('conseil-478-S6-20260301', '478', 'S6', '3c5e52afcb812940c311d7289bc972b3', '090dae6968c098584d857a660c7e3e07',
     NULL,
     $pg_txt$<p>Après le remplacement de votre câble d'embrayage, effectuez ces vérifications dans l'ordre.</p>
<ul>
  <li>Contrôler la tension du câble à froid : la pédale ne doit pas être dure ni présenter de jeu excessif supérieur à 20 mm en début de course</li>
  <li>Vérifier le point de patinage : il doit se trouver à mi-course de la pédale, ni en tout début ni en fin de course</li>
  <li>Lubrifier les extrémités du câble et la gaine selon les préconisations constructeur pour éviter le grippage prématuré</li>
  <li>Effectuer 10 manœuvres complètes pédale enfoncée/relâchée pour confirmer l'absence de craquement ou grincement</li>
  <li>Inspecter visuellement le cheminement du câble : aucun coude brutal, aucun frottement sur une pièce mobile</li>
  <li>Contrôler la fixation aux deux extrémités (côté pédale et côté fourchette) : les goupilles ou clips doivent être correctement engagés</li>
</ul>
<p>Retrouvez les spécifications techniques sur <a href="/reference-auto/cable-d-embrayage">la fiche référence câble d'embrayage</a>.</p>$pg_txt$),
    ('conseil-478-S8-1771439237677', '478', 'S8', '86b319d3b5732a369392baefb7e5a954', 'ee57ff8628aa9817c74bbebe32ddc8c2',
     'Questions fréquentes sur les câble d''embrayage :',
     $pg_txt$<details><summary><b>Câble d'embrayage OE ou adaptable ?</b></summary><p>Les câbles OES (Cofle, TRW) sont fiables. Vérifiez la longueur exacte et le type d'embouts (rotule, chape). Un câble mal adapté cassera rapidement ou donnera une course de pédale incorrecte.</p></details>
<details><summary><b>Comment savoir si mon câble d'embrayage est usé ?</b></summary><p>Pédale dure ou point de patinage très haut, craquement en appuyant sur la pédale, câble effiloché visible sous le capot, embrayage qui accroche ou ne débraye pas complètement.</p></details>
<details><summary><b>Tous les combien régler le câble d'embrayage ?</b></summary><p>Contrôle du jeu de garde tous les 30 000 km. Le câble s'étire naturellement avec l'usage. Quand le réglage est en butée (plus de marge), il faut le remplacer.</p></details>
<details><summary><b>Peut-on changer le câble d'embrayage soi-même ?</b></summary><p>Oui, opération accessible. Déconnecter côté pédale et côté fourchette, passer le nouveau câble dans la gaine, graisser, régler le jeu. Compter 30 min à 1h selon l'accès.</p></details>
<details><summary><b>Quel est le prix d'un câble d'embrayage ?</b></summary><p>Entre 15 € et 80 € pour la pièce. Main-d'œuvre : 30 min à 1h en atelier. Vérifier aussi l'état de la fourchette et de la butée pour éviter de démonter deux fois.</p></details>$pg_txt$),
    ('388', '478', 'S4_DEPOSE', '61a3fbc06e28e94f06e1f2a507831ba9', 'cd70d519108c02e2abe2a7a68bc78a15',
     'Démontage d''un câble d''embrayage',
     $pg_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/cable-d-embrayage">fiche technique Câble d'embrayage</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Dégagez l'accès à la boîte de vitesses si nécessaire pour faciliter le travail et pour avoir un accès facile au <b>câble d'embrayage </b>côté moteur.<br>- Démontez le boîtier du <b><a href="/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>, si nécessaire.<br>- Démontez la <b>batterie</b>.<br>- Démontez le bac de <b>batterie</b>.<br>- Libérez le <b>câble d'embrayage</b> de la biellette de la <b>fourchette</b>.<br>- Déboîtez l'arrêt de gaine du <b>câble d'embrayage</b>.<br>- Sortez le <b>câble d'embrayage</b> par l'encoche.<br>- Dans l'habitacle au niveau du pédalier, poussez la gaine du <b>câble d'embrayage</b> vers le compartiment moteur.<br>- Retirez le <b>câble d'embrayage</b>.$pg_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_cable_embrayage_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_cable_embrayage_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PG cable_embrayage_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_cable_embrayage_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_cable_embrayage_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_cable_embrayage_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_cable_embrayage_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_cable_embrayage_r3_retour$;
