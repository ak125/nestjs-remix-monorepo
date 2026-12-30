-- =============================================================================
-- Retour de 20261227_seo_r3_interrupteur_des_feux_de_freins_texte_corrige_mandat_oo.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_contacteur_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_contacteur_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_contacteur_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-806-S5-1771439218255', '806', 'S5', '1676183c37736337b27170e12acf024a', 'f404a2d35832441f010899155b0af9ae',
     'Erreurs fréquentes avec l''interrupteur des feux de freins',
     $oo_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Ne pas vérifier le réglage de la course du contacteur après montage</td>
  <td>Un contacteur mal positionné laisse les feux stop allumés en permanence (décharge batterie) ou ne les allume plus du tout (danger routier)</td>
  <td>Ajuster la position jusqu'à entendre le clic caractéristique dès le premier millimètre d'enfoncement de la pédale ; vérifier avec un assistant en observant les feux stop depuis l'extérieur</td>
</tr>
<tr>
  <td>Oublier de débrancher la batterie avant l'intervention</td>
  <td>Le circuit des feux est sous tension permanente ; risque de court-circuit sur les cosses du connecteur lors de la dépose</td>
  <td>Débrancher la borne négative de la batterie avant toute manipulation de l'interrupteur ou du connecteur</td>
</tr>
<tr>
  <td>Confondre un problème d'ampoule ou de fusible avec un défaut de contacteur</td>
  <td>Remplacement inutile du contacteur sans résoudre la vraie cause de panne</td>
  <td>Tester d'abord les ampoules des feux stop et vérifier le fusible du circuit avant de remplacer le contacteur ; utiliser un multimètre pour confirmer la continuité</td>
</tr>
<tr>
  <td>Ne pas vérifier l'état et le déverrouillage du connecteur électrique</td>
  <td>L'oxydation des cosses ou un connecteur mal clipsé provoque des faux contacts intermittents, difficiles à diagnostiquer</td>
  <td>Nettoyer les cosses avec un spray contact, s'assurer du clic de verrouillage du connecteur ; sur les modèles à 2 connecteurs (ESP + stop), ne pas les inverser</td>
</tr>
<tr>
  <td>Monter un interrupteur avec un nombre de broches incorrect (2 vs 3 vs 4 broches)</td>
  <td>Les fonctions ESP, régulateur de vitesse ou déverrouillage de boîte automatique peuvent être désactivées sans voyant explicite</td>
  <td>Compter les broches sur l'ancien interrupteur et vérifier la référence constructeur (ex. 6Q0945511 sur VAG, 4545.G9 sur Peugeot) avant commande</td>
</tr>
<tr>
  <td>Insérer l'interrupteur avec la pédale de frein enfoncée</td>
  <td>Le réglage automatique du plongeur est faussé ; les feux stop peuvent rester allumés en permanence à l'issue du montage</td>
  <td>S'assurer que la pédale est en position repos (non enfoncée) avant d'engager et de verrouiller l'interrupteur par rotation à 45 degrés dans le sens horaire</td>
</tr>
<tr>
  <td>Ignorer des feux stop qui restent allumés moteur à l'arrêt</td>
  <td>Décharge silencieuse de la batterie pendant la nuit, et risque de confusion pour les conducteurs suiveurs</td>
  <td>Vérifier immédiatement le réglage de la garde de pédale ; si le symptôme persiste après réglage, remplacer l'interrupteur</td>
</tr>
</tbody>
</table>$oo_txt$),
    ('474', '806', 'S1', 'a6115be64fedd510903a89f0bbbff63c', '9b58d2a6a91ab4d41e0d76f2afd41fe1',
     'Avant de commencer',
     $oo_txt$L'<b>interrupteur des feux de frein</b> est placé derrière la pédale de frein qui appuie directement sur son bouton poussoir. Il s'agit la plupart du temps d'un bouton-poussoir, équipé d'un ressort de rappel en contact avec la pédale de frein.<br>L'<b>interrupteur des feux de frein</b> est nommé aussi contacteur de feu de stop parce qu'il ouvre ou ferme un circuit électrique.<br>Dés que le conducteur appuie sur la pédale de frein, l'<b>interrupteur des feux de frein</b> va actionner le bouton poussoir qui établit un contact entre deux voies électriques, pour alimenter le circuit des feux stop. Le bouton poussoir du <b>contacteur des feux de stop</b> est amené par un ressort en position repos et coupe le circuit des feux stop désque le conducteur relâche la pédale de frein.<br>Il existe trois types d'<b>interrupteur des feux de frein</b> selon le type de commande du contacteur :<br>- <b>Interrupteur des feux de frein mécaniques</b>.<br>- <b>Interrupteur des feux de frein hydrauliques</b>.<br>- <b>Interrupteur des feux de frein pneumatiques</b>.<br><br><a href="/reference-auto/interrupteur-des-feux-de-freins">En savoir plus : interrupteur des feux de freins — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-interrupteur-des-feux-de-freins">Bruit Interrupteur des feux de freins : causes et diagnostic</a></p>$oo_txt$),
    ('475', '806', 'S2', 'b621892a1dcdf4f8c1131bbc0188a650', '0b2507de23206c7c4d08b1585166c51b',
     'Quand changer les interrupteur des feux de freins :',
     $oo_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- feux stop qui restent allumés moteur éteint<br>- feux stop qui ne s'allument plus du tout<br>- régulateur de vitesse qui ne fonctionne plus<br>- message d'erreur système esp au tableau de bord<br>- batterie décharge feux stop restes<br>- clic audible absent quand on appuie sur la pédale<br>- odeur de plastique brûlé court-circuit<br>- plus de 150 000 km sans vérification<br>- **Message d'erreur système esp au tableau de bord**<br>- **Clic audible absent quand on appuie sur la pédale**$oo_txt$),
    ('conseil-806-S3-1771509130284', '806', 'S3', '195d7a42c806a22b700a23d519222e3e', 'f99b2f894440a4b6000ee1f744abd7a2',
     'Comment bien choisir — Interrupteur des feux de freins',
     $oo_txt$<p>L'interrupteur des feux de freins est une pièce électrique dont la compatibilité dépend à la fois du connecteur, de la plage de tension de commutation et de la géométrie de fixation sur la pédale. Un interrupteur inadapté peut laisser les feux stop allumés en permanence ou les rendre totalement inactifs, deux situations qui génèrent un risque routier immédiat et peuvent déclencher des codes défaut sur les systèmes ESP et régulateur de vitesse.</p><ul><li><strong>Référence constructeur ou équivalence OEM vérifiée</strong> — L'interrupteur est souvent vendu sous plusieurs références croisées. Identifiez la référence d'origine (ex. : 6Q0945511 sur Volkswagen, 4545.G9 sur Peugeot) et vérifiez la liste des équivalences de l'équipementier (Hella, Bosch, Febi) pour confirmer la compatibilité.</li><li><strong>Type de connecteur et nombre de broches</strong> — Les interrupteurs se déclinent en version 2, 3 ou 4 broches selon que le circuit commande uniquement les feux stop ou pilote également le régulateur de vitesse et le système ESP. Comptez les broches sur l'ancien interrupteur avant de commander.</li><li><strong>Tension de commutation : 12 V DC</strong> — La quasi-totalité des véhicules de tourisme fonctionnent en 12 V, mais vérifiez que l'interrupteur supporte une intensité suffisante pour le circuit concerné (généralement 10 A minimum). Les interrupteurs sous-dimensionnés brûlent rapidement leurs contacts internes.</li><li><strong>Mécanisme d'activation : pression ou dépression</strong> — Certains interrupteurs s'activent à l'enfoncement de la pédale (contact normalement ouvert, NO), d'autres s'activent au relâchement (contact normalement fermé, NC). L'inversion de ces deux types rend les feux stop systématiquement allumés au repos.</li><li><strong>Réglage de la longueur d'activation (plongeur)</strong> — De nombreux interrupteurs modernes disposent d'un plongeur réglable permettant d'ajuster la course d'activation après montage. Vérifiez que la pièce choisie offre ce réglage si le véhicule requiert une calibration après pose (nécessite souvent un déplacement de 2 à 5 mm).</li><li><strong>Compatibilité avec les systèmes électroniques associés</strong> — Sur les véhicules récents, l'interrupteur des feux de freins est intégré dans la stratégie du BSI / UCH. Une pièce sans la bonne résistance interne peut déclencher des alertes résiduelles même après montage. Vérifiez la compatibilité avec le calculateur via la documentation technique du véhicule.</li><li><strong>Au-delà de 150 000 km</strong> — L'interrupteur est actionné plusieurs milliers de fois par an. Au-delà de 150 000 km sans contrôle, un remplacement préventif est cohérent même sans symptôme déclaré, notamment lors d'une révision complète du circuit de freinage.</li></ul>$oo_txt$),
    ('476', '806', 'S4_DEPOSE', 'b0d5050dd7338528a136b05fe872eeec', '10426209a1c69d8e99834b1b750edd96',
     'Démontage d''un interrupteur des feux de frein :',
     $oo_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/interrupteur-des-feux-de-freins">fiche technique Interrupteur des feux de freins</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Localisez l'emplacement de l'<b>interrupteur des feux de frein</b>.<br>- Débranchez le connecteur électrique de l'<b>interrupteur des feux de frein</b>.<br>- Tournez l'<b>interrupteur des feux de frein vers la gauche</b> (à peut prêt 45degrés).<br>- Retirez l'<b>interrupteur des feux de frein</b>.$oo_txt$),
    ('477', '806', 'S4_REPOSE', '4424d896c1d90f04a82486f89ee6bf47', '4aef76009179b229c8b0c38dde157857',
     'Repose et remontage : interrupteur des feux de freins',
     $oo_txt$<p>La repose de l'interrupteur des feux de frein est une opération courte mais qui conditionne la sécurité de plusieurs systèmes en cascade : feux stop, régulateur de vitesse, ESP et même le déverrouillage de la sélectrice automatique sur certains modèles. Un réglage précis de la garde de pédale est obligatoire après montage.</p>
<ol>
<li>Vérifiez que le nouvel <b>interrupteur des feux de frein</b> correspond à la référence constructeur du véhicule. Sur les véhicules modernes, l'interrupteur pilote simultanément les feux stop, le régulateur de vitesse et le calculateur ESP : une référence inadaptée peut désactiver ces fonctions sans déclencher de voyant explicite.</li>
<li>Assurez-vous que la <b>pédale de frein</b> est en position repos (non enfoncée) avant d'insérer l'interrupteur. La plupart des interrupteurs se règlent automatiquement lors du premier appui sur la pédale : introduire l'interrupteur pédale enfoncée fausse ce réglage.</li>
<li>Engagez le corps de l'<b>interrupteur</b> dans son support de pédalier en poussant le tire-poussoir contre la butée de la pédale de frein, puis tournez l'interrupteur de 45 degrés dans le sens horaire pour le verrouiller dans son logement.</li>
<li>Tirez doucement l'<b>interrupteur</b> vers l'arrière pour vérifier qu'il est correctement verrouillé dans son support. Un interrupteur mal encliqueté peut se déloger lors d'un freinage brusque et rendre les feux stop inopérants.</li>
<li>Rebranchez le <b>connecteur électrique</b> jusqu'au clic de verrouillage. Sur les modèles à deux connecteurs (signal stop + signal ESP/régulateur), branchez les deux connecteurs sans les inverser — un repérage couleur ou une forme différente vous guide.</li>
<li>Rebranchez la <b>batterie</b> (borne + en premier), puis mettez le contact sans démarrer le moteur.</li>
<li>Demandez à un assistant de surveiller les <b>feux stop arrière</b> depuis l'extérieur du véhicule pendant que vous appuyez progressivement sur la pédale de frein. Les feux doivent s'allumer dès le début de la course de pédale, sans délai.</li>
<li>Vérifiez que les <b>feux stop s'éteignent immédiatement</b> au relâchement de la pédale, sans rester allumés. Un interrupteur trop avancé dans son logement maintient les feux allumés en permanence et décharge la batterie à l'arrêt.</li>
<li>Si le véhicule est équipé d'un <b>régulateur de vitesse</b>, testez-le sur route pour confirmer son fonctionnement correct. Contrôlez également l'absence de message d'erreur ESP ou ABS dans l'instrumentation de bord.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/interrupteur-des-feux-de-freins">fiche technique Interrupteur des feux de freins</a>.</p>$oo_txt$),
    ('conseil-806-S6', '806', 'S6', 'bceaf2cbb51636344d161d9580d0ed94', 'e696eb8c865bff52497e09f2e9c20293',
     'Vérifications après remplacement — Interrupteur des feux de freins',
     $oo_txt$<p>L'interrupteur des feux de freins commande à la fois les feux stop, le régulateur de vitesse, le système ESP et parfois la gestion de la boîte automatique. Après le remplacement, les vérifications suivantes garantissent que tous ces systèmes fonctionnent correctement avant de reprendre la route.</p>
<ul>
<li><strong>Réglage de la position de l'interrupteur :</strong> l'interrupteur doit être positionné de façon à s'activer dès le premier millimètre d'enfoncement de la pédale de frein. Trop éloigné, les feux stop ne s'allument pas ; trop proche, les feux restent allumés en permanence. Ajuster jusqu'à entendre le clic caractéristique à chaque appui.</li>
<li><strong>Test des feux stop à deux personnes :</strong> demander à quelqu'un d'observer les feux arrière pendant que vous appuyez sur la pédale de frein. Les deux feux stop doivent s'allumer simultanément dès le premier contact sur la pédale, et s'éteindre immédiatement à son relâchement.</li>
<li><strong>Vérification avec le moteur coupé :</strong> contact mis (sans démarrer), appuyer et relâcher la pédale plusieurs fois. Les feux doivent s'allumer et s'éteindre sans délai. S'assurer qu'ils ne restent pas allumés moteur coupé — risque de décharge de batterie.</li>
<li><strong>Test du régulateur de vitesse :</strong> sur route, activer le régulateur de vitesse et vérifier qu'il se désactive immédiatement lors de l'appui sur la pédale de frein. Si le régulateur reste actif lors du freinage, l'interrupteur est mal réglé ou défectueux.</li>
<li><strong>Contrôle du tableau de bord :</strong> vérifier l'absence de message d'erreur ESP ou d'ABS au tableau de bord après démarrage. Ces systèmes interrogent l'interrupteur de frein et un défaut de signal peut déclencher un voyant.</li>
<li><strong>Vérification du connecteur électrique :</strong> inspecter que le connecteur est correctement verrouillé sur l'interrupteur. Un connecteur mal clipsé provoque des contacts intermittents et des dysfonctionnements aléatoires — particulièrement sensible aux vibrations moteur.</li>
<li><strong>Test sur 50 km de conduite variée :</strong> effectuer un trajet incluant freinages doux, freinages d'urgence et arrêts complets. Vérifier l'absence de comportement erratique du régulateur de vitesse et l'absence de voyant ESP qui s'allumerait de façon intempestive.</li>
</ul>$oo_txt$),
    ('conseil-806-S7-1771439218293', '806', 'S7', '6edb5a96f96fdcf86f700d0d15a09a4d', '1f25238b6328a0139f450e01265fef6c',
     'Pièces à contrôler et à remplacer avec les interrupteur des feux de freins :',
     $oo_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un interrupteur des feux de freins ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver l'interrupteur des feux de freins compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si l'interrupteur des feux de freins est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un interrupteur des feux de freins défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/detecter">détecter</a></b><br>- <b><a href="/pieces/signaler">signaler</a></b><br>- <b><a href="/pieces/activer">activer</a></b>$oo_txt$),
    ('conseil-806-S8-1771509130323', '806', 'S8', '4f0ad32cfc2cdfa0b2108bc1574a9d5a', '77f6eebf3c0e44266f3d444c703ebe51',
     'Questions fréquentes sur les interrupteur des feux de freins :',
     $oo_txt$<details><summary><b>Comment choisir Interrupteur des feux de freins compatible avec mon</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Interrupteur des feux de freins ?</b></summary><p>En cas de feux stop qui restent allumés moteur éteint ou de dégradation</p></details>
<details><summary><b>Puis-je monter Interrupteur des feux de freins sans vérification atelier</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$oo_txt$),
    ('conseil-806-META-20260321', '806', 'META', 'b203966b27f13943d9d5eea934f981b8', 'cb2b41bd9add3c7708e996bb51c65108',
     'Meta SEO',
     $oo_txt${"meta_title":"Interrupteur feux de frein : stop bloqués ou HS ? | AutoMecanik","meta_description":"Feux stop restés allumés ou qui ne s'allument plus ? Ce guide explique quand changer l'interrupteur des feux de freins et comment tester et remplacer la pièce soi-même en 10 min.","meta_title_length":58,"meta_description_length":157,"primary_intent":"diagnostic","target_symptoms":["feux stop qui restent allumes moteur eteint","feux stop qui ne s allument plus du tout","message d erreur système esp au tableau de bord"],"category":"capteurs","severity_note":"symptome_securite_present"}$oo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_contacteur_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 277 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_contacteur_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277 AND p.skp_pg_id = 806;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '7b469db8ac2d21e62cbf9471158c5fa9' THEN
    RAISE NOTICE 'mandat OO contacteur_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'f9f3bd8f2d761cf3dda4a02df299014d' THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'f9f3bd8f2d761cf3dda4a02df299014d' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_contacteur_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_contacteur_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Interrupteur feux stop : feux restent allumés'::text,
           'meta_description', 'Feux stop restent allumés, ne s''allument plus, erreur ESP ? Diagnostic de l''interrupteur des feux de freins, symptômes, remplacement en 10 min guidé par véhi...'::text)
   WHERE p.skp_id = 277 AND p.skp_pg_id = 806
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'f9f3bd8f2d761cf3dda4a02df299014d';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277)
     OR '7b469db8ac2d21e62cbf9471158c5fa9' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 277) THEN
    RAISE EXCEPTION 'mandat OO contacteur_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oo_contacteur_r3_retour$;
