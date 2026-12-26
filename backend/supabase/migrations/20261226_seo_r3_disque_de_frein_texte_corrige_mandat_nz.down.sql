-- =============================================================================
-- Retour de 20261226_seo_r3_disque_de_frein_texte_corrige_mandat_nz.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Les deux clés Google ajoutées sont retirées de skp_seo_brief.
-- Un seul mot diffère du texte d'avant : « s'effectue » devient « se fait » dans S8, car le
-- déclencheur des accents de la base en ferait « s'effectué ». L'aller accepte aussi ce texte.

DO $nz_disque_de_frein_r3_retour$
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
  CREATE TEMP TABLE nz_disque_de_frein_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_disque_de_frein_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('106', '82', 'S1', '00c0a32ae362d09ca99a0a78ad7c2a5e', 'a6761a8d08c9237a346b4c697e421c4d',
     'Fonction du disque de frein :',
     $nz_txt$Le disque de frein transforme l'énergie cinétique du véhicule en chaleur par friction avec les plaquettes, afin de ralentir le véhicule de manière stable et répétable sur chaque essieu.<br><br><b>Niveau de difficulté :</b> Moyen — le disque de frein est un organe de sécurité. Travail sous le véhicule obligatoire.<br><b>Temps estime :</b> 45 min à 1h30 par essieu selon l'expérience et l'état de la boulonnerie.<br><b>Outils nécessaires :</b><br><ul><li>Cric hydraulique + chandelles de sécurité</li><li>Clé dynamométrique (pour le couple de serrage des boulons de roue et vis de colonnettes)</li><li>Repousse-piston (pour reculer le piston de l'étrier)</li><li>Nettoyant frein (pour dégraisser le disque neuf)</li><li>Brosse métallique (pour nettoyer le moyeu)</li><li>Clé Torx ou 6 pans (selon le véhicule, pour la vis de guidage du disque)</li></ul><br>Pièces liées : <b>Plaquettes de frein (s'usent avec le disque, à contrôler systématiquement)</b>, <b>Étrier de frein (presse les plaquettes contre le disque)</b>, <b>Flexible de frein #LinkGamme_83# (transmet la pression hydraulique à l'étrier)</b>, <b>Capteur ABS #LinkGamme_412# (mesure la vitesse de rotation via la cible ABS du disque)</b>, <b>Liquide de frein (à purger si le circuit a été ouvert)</b>.$nz_txt$),
    ('107', '82', 'S2', '9b342e0589b46949f946ada954682a43', 'c2041d6fe0d6a78d02af3d0bb6e44541',
     'Quand changer les disque de frein :',
     $nz_txt$Les <b>disque de frein</b> sont à remplacer tous les 60 000 à 80 000 km environ.<br>Épaisseur sous minimum constructeur = remplacement immédiat<br><b>Symptômes d'usure :</b><br>- Vibrations au volant au freinage (surtout à vitesse élevée)<br>- Pulsation dans la pédale de frein<br>- Grincement ou frottement métallique au freinage<br>- Distance de freinage allongée<br>- Traces bleutées ou rainures profondes sur la piste du disque<br>- Rainures profondes creusées dans la piste de freinage<br>- Véhicule qui tire d'un côté au freinage$nz_txt$),
    ('conseil-82-S2_DIAG-1772588500972', '82', 'S2_DIAG', '12b99d1f0fcb639e7ebb79f484e6f25d', '1dabe698d2f77591f704648779aaacea',
     'Diagnostic rapide du disque de frein :',
     $nz_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Vibrations au volant au freinage (surtout à vitesse élevée)</td><td>Usure normale (60%) — le disque s'amincit avec les kilomètres, remplacement entre 60 000 et 80 000 km en usage mixte</td><td>Inspection visuelle à travers les jantes : traces bleues, fissures, rainures profondes ?</td></tr><tr><td>Pulsation dans la pédale de frein</td><td>Disque voilé (20%) — déformation due a un échauffement excessif (descente de col, freinage appuyé répété)</td><td>Essai route : freiner progressivement à 80 km/h, vibrations dans le volant ? pulsation dans la pédale ?</td></tr><tr><td>Grincement ou frottement métallique au freinage</td><td>Montage non conforme (10%) — moyeu sale, couple de serrage incorrect, boulons serrés à la visseuse sans couple</td><td>Écoute : bruit de frottement ou grincement métallique au freinage ?</td></tr><tr><td>Distance de freinage allongée</td><td>Étrier grippé (5%) — l'étrier ne relâche pas la plaquette, le disque chauffe en permanence d'un côté</td><td>Comparaison : la distance de freinage semble-t-elle plus longue qu'avant ?</td></tr><tr><td>Traces bleutées ou rainures profondes sur la piste du disque</td><td>Mauvaise association disque/plaquette (5%) — garniture trop abrasive ou incompatible qui raye le disque</td><td>Inspection visuelle à travers les jantes : traces bleues, fissures, rainures profondes ?</td></tr><tr><td>Rainures profondes creusées dans la piste de freinage</td><td>Usure normale (60%) — le disque s'amincit avec les kilomètres, remplacement entre 60 000 et 80 000 km en usage mixte</td><td>Inspection visuelle à travers les jantes : traces bleues, fissures, rainures profondes ?</td></tr></tbody></table>$nz_txt$),
    ('105', '82', 'S3', '20fe5b1e8d65de74553c43dce72b8031', '937b1a6610679a0473f6548e8cafaea3',
     'Comment choisir vos disque de frein :',
     $nz_txt$Pour choisir les bons disque de frein pour votre véhicule :<br>- Essieu : avant (70% de l'effort de freinage, ventile standard) ou arrière (stabilité, plein ou ventilé selon véhicule)<br>- Type : plein, ventilé, perfore (sport/circuit), rainure (sport/utilitaire charge)<br>- Diamètre et épaisseur (spécifiques au véhicule)<br>- Bague ABS intégrée ou non (selon modèle)<br>- Usage : standard (urbain/mixte 40-80 EUR/paire), haute capacité (montagne 80-150 EUR), sport (150-400 EUR)$nz_txt$),
    ('108', '82', 'S4_DEPOSE', '1552170140d8c057555973b9de509565', '4558aa233d8dd0c4032ded9b24c6a08c',
     'Procédure de remplacement du disque de frein :',
     $nz_txt$<b>1.</b> Lever le véhicule, déposer la roue, sécuriser sur chandelles<br><b>2.</b> Dévisser la vis de guidage du disque (Torx ou 6 pans)<br><b>3.</b> Déposer l'étrier (2 vis de coulisse) — ne PAS laisser pendre par le flexible<br><b>4.</b> Suspendre l'étrier avec un fil de fer ou crochet<br><b>5.</b> Retirer le disque usé (frapper légèrement si collé par la corrosion)$nz_txt$),
    ('109', '82', 'S4_REPOSE', 'f94caffb58866003c61f776927f1cc52', '706fc77d406ccd0f6a9276d1b18f42c6',
     'Remontage des disques de frein',
     $nz_txt$<div class="conseil-section">
<ol>
<li>Nettoyer le moyeu de roue #LinkGamme_653# à la brosse métallique — éliminer toute trace de rouille (ceci évite les vibrations au freinage)</li>
<li>Comparer le disque neuf avec l'ancien : diamètre, épaisseur, type (plein ou ventilé), centrage</li>
<li>Pour les disques arrière avec ABS : vérifier que le roulement et la bague ABS sont intégrés si le modèle l'exige</li>
<li>Dégraisser le disque neuf au nettoyant frein (retirer la paraffine de protection de stockage)</li>
<li>Poser le disque sur le moyeu, visser les vis de guidage</li>
<li>Installer les plaquettes neuves (disque neuf = plaquettes neuves obligatoires)</li>
<li>Repousser le piston de l'étrier avec un repousse-piston adapté</li>
<li>Remonter l'étrier, serrer les vis de colonnettes au couple constructeur</li>
<li>Reposer la roue, serrer les boulons au couple (ex : 110 Nm, vérifier la valeur constructeur)</li>
<li>Descendre le véhicule des chandelles</li>
<li><strong>Pomper la pédale de frein</strong> plusieurs fois jusqu'à obtenir une pédale dure — ne jamais démarrer sans cette étape</li>
</ol>
<p><strong>Rodage :</strong> 200 à 300 km avec des freinages progressifs. Éviter tout freinage brusque pendant cette période.</p>
</div>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/disque-de-frein">fiche technique Disque de frein</a>.</p>$nz_txt$),
    ('773', '82', 'S5', 'dde01ee22357cfff9fa3c225d835e39c', '76d1ef1d0e625cd1e3350e898f18e647',
     'Erreurs à éviter avec les disque de frein :',
     $nz_txt$- Commander sans vérifier l'essieu (avant ≠ arrière)<br>- Remplacer un seul disque au lieu des deux sur le même essieu<br>- Choisir uniquement sur le prix sans vérifier marque et qualité<br>- Oublier de vérifier l'état des plaquettes au changement de disques<br>- Commander des disques perces pour un usage urbain (inutile et plus cher)<br>- Confondre plein et ventilé<br>- Ne pas vérifier si le véhicule nécessite une bague ABS intégrée$nz_txt$),
    ('774', '82', 'S6', '66c5c78a091fab41a958c873280dfdd4', '71af42950c460a041840da8345b0a63c',
     'Vérifications après remplacement des disques de frein',
     $nz_txt$<p>Après le montage de disques de frein neufs, plusieurs vérifications sont indispensables avant de reprendre la route normalement. Le freinage est un système de sécurité : une erreur de montage peut avoir des conséquences graves. Voici les points de contrôle à effectuer dans l'ordre.</p>

<h3>Vérifications immédiates avant de démarrer</h3>
<ul>
<li><strong>Pomper la pédale de frein</strong> : Avant tout démarrage, appuyez sur la pédale plusieurs fois de suite jusqu'à ce qu'elle devienne ferme et résistante. Les étriers ont besoin de rattraper le jeu avec les plaquettes neuves. Une pédale molle au premier appui est normale — elle ne doit pas rester molle.</li>
<li><strong>Niveau de liquide de frein</strong> : Vérifier que le niveau dans le bocal est entre MIN et MAX. Si le circuit a été ouvert (étrier démonté), purger les éventuelles bulles d'air, car une bulle dans le circuit entraîne une pédale spongieuse.</li>
<li><strong>Absence de fuite hydraulique</strong> : Inspecter visuellement le flexible de frein #LinkGamme_83#, les raccords d'étrier et les canalisations. Aucune trace de liquide de frein ne doit être visible sur les pièces ou sur le sol sous le véhicule.</li>
<li><strong>Fixation des boulons de roue</strong> : Contrôler le serrage au couple prescrit par le constructeur à la clé dynamométrique. Un boulon insuffisamment serré peut provoquer un voile du disque en cours de route.</li>
</ul>

<h3>Vérifications après le premier déplacement à basse vitesse</h3>
<ul>
<li><strong>Essai de freinage progressif à 30 km/h</strong> : Freiner doucement depuis 30 km/h jusqu'à l'arrêt. La pédale doit être ferme et la décélération linéaire. Aucune vibration ni déviation de trajectoire ne doit être ressentie.</li>
<li><strong>Absence de bruit anormal</strong> : Un léger bruit de frottement pendant les premiers kilomètres est acceptable (rodage de la surface du disque). Un grincement métallique persistant ou un crissement aigu signale un problème (plaquette mal positionnée, corps étranger entre disque et plaquette).</li>
<li><strong>Absence de vibrations au volant</strong> : Si des vibrations apparaissent dès le premier freinage, vérifier immédiatement le couple de serrage des boulons de roue et la propreté de la surface du moyeu. Un moyeu sale ou une rondelle oubliée crée un faux-rond immédiat.</li>
</ul>

<h3>Période de rodage : 200 km obligatoires</h3>
<ul>
<li><strong>Conduite modérée pendant 200 km</strong> : Éviter les freinages brusques et les montées en température brutales. Le rodage permet à la surface du disque et à la garniture des plaquettes de se polir mutuellement pour une surface de contact uniforme.</li>
<li><strong>Pas de freinages répétés depuis haute vitesse</strong> : Descentes de col, autoroute avec décélération d'urgence répétée — à éviter pendant la phase de rodage. Un disque neuf non rodé peut se voiler sous l'effet de la chaleur.</li>
</ul>

<h3>Vérification à 50 km</h3>
<ul>
<li><strong>Resserrage des boulons de roue au couple</strong> : Après 50 km, démonter les roues et re-serrer les boulons à la clé dynamométrique au couple prescrit. Les boulons neufs ou réinstallés peuvent légèrement se desserrer au premier usage. C'est une précaution standard pour tout remplacement de disques.</li>
<li><strong>Contrôle visuel des disques</strong> : Observer l'état de surface des disques à travers les jantes. La piste de freinage doit présenter une couleur homogène sans traces bleues localisées (points chauds). Des traces bleues signalent une surchauffe liée à un étrier grippé ou à un rodage trop agressif.</li>
</ul>$nz_txt$),
    ('conseil-82-S_GARAGE-1772588500972', '82', 'S_GARAGE', '5468db7d8c5a54d4bd3792aac3cd8943', 'e6332a1b9d4e2c10c5978842c3e146d5',
     'Quand confier le remplacement du disque de frein à un professionnel :',
     $nz_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (5 identifiées) nécessitent un diagnostic professionnel<br>- Erreurs fréquentes en atelier amateur : Ne pas nettoyer le moyeu avant montage (provoque un faux-rond) ; Serrer les boulons à la visseuse sans clé dynamométrique ; Laisser l'étrier pendre par le flexible (risque de rupture)<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$nz_txt$),
    ('110', '82', 'S7', 'e9a271b6d67f59e9bffd639afc46bce5', '7e53114636ee93da63b10244645c3ff0',
     'Pièces à contrôler et à remplacer avec les disque de frein :',
     $nz_txt$<p>Le remplacement des disques de frein s'accompagne d'un contrôle systématique des éléments associés. Négliger ces vérifications expose à une usure prématurée du disque neuf et à un freinage dégradé.</p>

<h3>Plaquettes de frein — remplacement conjoint obligatoire</h3>
<p>Les plaquettes et les disques s'usent ensemble : la surface en fonte grise du disque se rode en miroir avec la garniture de la plaquette. Des plaquettes neuves sur des disques usés — ou des disques neufs sur des plaquettes usées — ne freinent pas efficacement. Changez systématiquement les deux par paire sur le même essieu. Privilégiez des plaquettes certifiées <strong>ECE R90</strong>, la norme européenne qui garantit des performances de freinage homologuées proches de l'équipement d'origine.</p>

<h3>Étrier de frein — inspection au démontage</h3>
<p>Au démontage du disque, inspectez les pistons, les joints (en EPDM ou HNBR selon l'étrier) et les coulisseaux. Un étrier grippé exerce une pression résiduelle permanente sur le disque neuf et provoque une usure asymétrique rapide. Si un piston est bloqué ou qu'un joint présente une fuite, remplacez l'étrier ou son kit de réparation avant de refermer le circuit. Graissez les coulisseaux avec une graisse haute température adaptée au freinage.</p>

<h3>Flexible de frein — à contrôler si circuit ouvert</h3>
<p>Un flexible craquelé ou gonflé peut retenir l'étrier en position semi-serrée après relâchement de la pédale : le disque chauffe en roulage, se voile et s'use prématurément. Si le circuit hydraulique a été ouvert lors du remplacement des disques, vérifiez l'état du flexible et remplacez-le si nécessaire avant de purger.</p>

<h3>Capteur ABS — selon version du disque</h3>
<p>Certains disques intègrent une cible ABS (anneau cranté magnétique emmanchée ou soudée). Lors du démontage, protégez cette cible de tout choc. Si un code défaut ABS était signalé sur la roue concernée, le capteur de vitesse de roue est accessible avec la roue et le disque déposés : c'est le moment d'intervenir.</p>

<h3>Liquide de frein — purge obligatoire si circuit ouvert</h3>
<p>Toute ouverture du circuit hydraulique introduit de l'air. Purgez le circuit après remontage. Un liquide de frein humide a un point d'ébullition abaissé : il peut se vaporiser sous forte sollicitation en descente, produisant une pédale spongieuse. Recommandation : purge complète tous les 2 ans ou à chaque ouverture du circuit.</p>

<h3>Vis de maintien du disque</h3>
<p>Les vis de centrage du disque sur le moyeu en acier zingué se corrodent après plusieurs années. Prévoyez-les neuves au remontage pour éviter un blocage au prochain démontage.</p>

<p><em>Conseil atelier : profitez du remplacement des disques pour contrôler l'ensemble du système — disques, plaquettes, étrier, flexible, liquide. Un arrêt complet est plus économique que deux interventions séparées et garantit une cohérence de performance sur l'essieu.</em></p>$nz_txt$),
    ('775', '82', 'S8', '5f35126968c42b7c87e03622eeb433e7', '4cd0ac05c5f486caf01e90a47b6b697b',
     'Questions fréquentes sur les disque de frein :',
     $nz_txt$<details><summary><b>Faut-il changer les disques et les plaquettes ensemble ?</b></summary><p>Oui dans la plupart des cas. Des plaquettes neuves sur des disques usés ne freinent pas de manière optimale : les surfaces ne sont plus géométriquement compatibles. Prévoyez le remplacement conjoint par essieu.</p></details>

<details><summary><b>Plein ou ventilé, lequel choisir ?</b></summary><p>Pour l'essieu avant, le disque ventilé est standard (deux flasques séparées par des ailettes de refroidissement). Pour l'essieu arrière, respectez le type d'origine — plein ou ventilé selon le modèle. Notre sélecteur indique le bon type pour votre véhicule.</p></details>

<details><summary><b>Combien de temps durent les disques de frein ?</b></summary><p>En moyenne 60 000 à 80 000 km en usage mixte. En conduite urbaine intensive (nombreux freinages courts), l'usure peut être plus rapide. Le contrôle visuel (épaisseur, rainures) se fait à chaque révision ou changement de plaquettes.</p></details>

<details><summary><b>Quelle différence entre un disque à 20 EUR et un à 60 EUR ?</b></summary><p>Le prix reflète la qualité des matériaux et la précision de fabrication. Un disque de marque reconnue offre un freinage plus constant, une meilleure résistance à la chaleur et une durée de vie supérieure. Les disques certifiés ECE R90 garantissent des performances minimales définies par la réglementation européenne.</p></details>

<details><summary><b>Peut-on changer ses disques soi-même ?</b></summary><p>Le remplacement est possible pour un bricoleur équipé (cric, chandelles, clé dynamométrique). Mais le freinage est un élément de sécurité critique. En cas de doute sur la procédure ou les couples de serrage, confiez le montage à un professionnel. Prévoyez 200 km de rodage à vitesse modérée après montage.</p></details>

<details><summary><b>Faut-il changer les 2 côtés en même temps ?</b></summary><p>Oui, toujours par paire sur le même essieu. Un disque neuf d'un côté et un disque usé de l'autre crée un déséquilibre de freinage dangereux : le véhicule tire vers le côté dont le freinage est le plus puissant.</p></details>

<details><summary><b>Qu'est-ce que la norme ECE R90 pour les disques de frein ?</b></summary><p>La norme ECE R90 (règlement de la Commission Économique pour l'Europe) définit les performances minimales que doit atteindre un disque de remplacement par rapport à la pièce d'origine. Un disque certifié ECE R90 garantit une distance de freinage, une résistance thermique et une durée de vie comparables à l'équipement d'origine. Cette certification est obligatoire pour les pièces vendues comme pièces de rechange sur le marché européen.</p></details>

<details><summary><b>Quelle est la différence entre un disque en fonte grise et un disque en carbone-céramique ?</b></summary><p>Les disques standard sont en fonte grise (GJL) : robustes, abordables (31 à 145 EUR la pièce), adaptés à 95% des usages routiers. Les disques composites bi-matière ou en carbone-céramique sont réservés aux usages sport et circuit : légèreté, résistance à très haute température (>900°C), mais coût élevé (400 à 2 000 EUR) et moins efficaces à froid. Pour un usage routier, la fonte grise certifiée ECE R90 est le bon choix.$nz_txt$),
    ('111', '82', 'META', 'f1c2c58617cdd370cf2088246a627969', '238c6727f2624da1489d3ab53bab3cda',
     'Consulter nos articles sur les disques de frein :',
     '- <b><a href="/blog/articles/quand-remplacer-disques-de-frein-sur-golf-4-1-9-tdi-9.html">Quand remplacer disques de frein sur Golf 4 1.9 TDI</a></b>.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_disque_de_frein_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 6 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_disque_de_frein_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6 AND p.skp_pg_id = 82;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '55a54008ad1ba589aa210d2629c1df41' THEN
    RAISE NOTICE 'mandat NZ disque_de_frein_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '464080563533491f5412de81fea7aba6' THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '464080563533491f5412de81fea7aba6' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_disque_de_frein_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_disque_de_frein_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_disque_de_frein_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_disque_de_frein_r3_retour)) THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, absentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief - 'meta_title' - 'meta_description'
   WHERE p.skp_id = 6 AND p.skp_pg_id = 82
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '464080563533491f5412de81fea7aba6';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6)
     OR '55a54008ad1ba589aa210d2629c1df41' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 6) THEN
    RAISE EXCEPTION 'mandat NZ disque_de_frein_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$nz_disque_de_frein_r3_retour$;
