-- =============================================================================
-- Retour de 20261227_seo_r3_courroie_distribution_texte_corrige_mandat_pn.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_courroie_distribution_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_courroie_distribution_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_courroie_distribution_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('234', '306', 'S1', '114bbf84b49ee2831a28a405396a7017', '148df0c37f0bc8acaf8b1d00d0b4c446',
     'Rôle et fonctionnement d''une courroie de distribution :',
     $pn_txt$La <b>courroie de distribution </b>est une <b>courroie crantée</b>, entraînée par la <b>roue dentée de vilebrequin</b>.&nbsp;La <b>courroie de distribution</b> fait le lien entre la <b><a href="/pieces/pompe-a-injection-3904.html">pompe injection</a></b> (pour les moteurs diesels),&nbsp;le vilebrequin, la <b><a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a></b> (suivant le niveau d'équipement de votre motorisation) et les <b><a href="/pieces/arbre-a-came-566.html">arbres à cames</a></b> qui commandent les <b><a href="/pieces/soupape-d-admission-1269.html">soupapes d'admission </a></b>et les <b><a href="/pieces/soupape-d-echappement-1270.html">soupapes d'échappement</a></b>.&nbsp;La <b>courroie de distribution</b> est donc très sollicitée, notamment aux démarrages. On démarrant le moteur la <b>courroie de distribution</b> est entraînée en mouvement depuis le vilebrequin par l'intermédiaire de la roue dentée et le mouvement arrivera à la <b><a href="/pieces/poulie-d-arbre-a-came-1067.html">poulie d'arbre à cames</a></b> en fonction de la <b>courroie de distribution</b> et du <b>galet tendeur</b>.<br>- <b><a href="/pieces/poulie-tendeur-de-courroie-de-distribution-308.html">Le&nbsp;galet tendeur de distribution</a></b>, sa fonction est de mettre sous tension la courroie et de préserver son alignement. Le réglage du galet est indiqué par le constructeur.<br>- La&nbsp;<b>pompe à eau #LinkGamme_1260#</b>, elle a pour fonction de faire circuler le liquide de refroidissement. Sans elle, le moteur chauffe et casse.<br><br><a href="/reference-auto/courroie-de-distribution">En savoir plus : courroie de distribution — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-courroie-de-distribution">Bruit Courroie de distribution : causes et diagnostic</a></p>$pn_txt$),
    ('236', '306', 'S2', '2a3135e467fa85303a49ff170087a22e', '17717da368129f1363fba5a846c75647',
     'Quand changer les courroie de distribution :',
     $pn_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Aucun symptôme visible courroie casse<br>- Échéance kilométrique ou temps dépassée<br>- Traces de craquelures sur la courroie si visible<br>- Bruit de claquement côté distribution<br>- Fuite de liquide de refroidissement pompe à eau<br>- Jeu dans le galet tendeur<br>- Courroie effilochée sur les bords$pn_txt$),
    ('conseil-306-S3-1771439208605', '306', 'S3', '7ebb6d605d60902c48311a828851d7eb', '38616583eaa0ed30882612d86f77ad77',
     'Comment choisir vos courroie de distribution :',
     $pn_txt$<p>La courroie de distribution synchronise la rotation du vilebrequin et de l'arbre à cames. Un mauvais choix de référence — largeur, pas de denture ou longueur incorrects — peut conduire à une casse moteur immédiate par interférence pistons-soupapes. C'est l'une des pièces les plus critiques du moteur.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence constructeur est obligatoire, aucune approximation n'est acceptable</li>
  <li><strong>Motorisation exacte</strong> — cylindrée, code moteur, variante (TDI, HDI, TFSI) : des différences de quelques millimètres changent toute la référence</li>
  <li><strong>Année de mise en circulation</strong> — des évolutions de distribution peuvent modifier la courroie en cours de production</li>
  <li><strong>Remplacer en kit complet</strong> — courroie + galets tendeurs + galet enrouleur, pompe à eau si entraînée : les galets usés détruisent une courroie neuve</li>
  <li><strong>Ne pas réutiliser les pièces démontées</strong> — les galets et la courroie ne doivent jamais être remontés après dépose</li>
  <li><strong>Ne pas confondre</strong> avec la courroie d'accessoire (moins critique) ni avec la chaîne de distribution (métal, durée de vie plus longue)</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Gates, Continental/Contitech — standards de référence pour la distribution, utilisés en première monte par les constructeurs</li>
  <li><strong>Standard :</strong> Dayco, SKF, INA — kits complets de qualité OES pour la quasi-totalité des motorisations</li>
  <li><strong>Budget :</strong> Ridex — adaptables, uniquement si la référence exacte peut être confirmée</li>
</ul>

$pn_txt$),
    ('237', '306', 'S4_DEPOSE', '1096fc0e64577089a6e96417f3aeef45', '91a3c3310d49d34a9b418d09c7d09672',
     'Démontage d''une courroie de distribution :',
     $pn_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/courroie-de-distribution">fiche technique Courroie de distribution</a> pour connaître les spécifications.</p>
- <b>Débranchez la batterie</b>.<br>- Levez et calez le véhicule.<br>- Démontez la roue avant droite.<br>- Démontez l'écran pare-boue avant droit.<br>- Démontez les vis de fixation de la protection sous moteur.<br>- Démontez la protection sous moteur.<br>- Repérez le <b><a href="/pieces/courroie-d-accessoire-10.html">cheminement de la&nbsp;courroie d'accessoires</a></b>.<br>- <b><a href="/pieces/courroie-d-accessoire-10.html">Démontez la&nbsp;courroie d'accessoires</a></b>.<br>- <b><a href="/pieces/poulie-vilebrequin-3213.html">Démontez la&nbsp;poulie de vilebrequin</a></b>.<br>- Soutenez le moteur à l'aide d'un cric et une cale de bois.<br>- Démontez le&nbsp;<b><a href="/pieces/support-moteur-247.html">support moteur</a></b>&nbsp;et la&nbsp;biellette de suspension moteur-boîte&nbsp;(si nécessaire).<br>- Démontez les carters de la&nbsp;<b>courroie de distribution</b>.<br>- Repérez le cheminement de la&nbsp;<b>courroie de distribution</b>.<br>- Tournez le moteur à la main dans le sens horaire (côté distribution), pour positionner le trou de l'arbre à cames&nbsp;quasiment en face du trou de la culasse.<br>- Déposez le bouchon de la pige du point mort haut.<br>- Vissez la pige à fond dans le trou du point mort haut.<br>- Tournez le moteur à la main dans le sens horaire (côté distribution), jusqu'au blocage du moteur sur la pige.<br>- <b><a href="/pieces/poulie-d-arbre-a-came-1067.html">Immobilisez la poulie d'arbre à cames</a></b>&nbsp;avec une pige appropriée.<br>- Vérifiez la position de calage du moteur.<br>- Desserrez la <b><a href="/pieces/poulie-tendeur-de-courroie-de-distribution-308.html">fixation du&nbsp;galet tendeur de distribution</a></b>.<br>- Démontez la&nbsp;<b>courroie de distribution</b>.<br>- <b><a href="/pieces/poulie-tendeur-de-courroie-de-distribution-308.html">Démontez le galet tendeur de distribution</a></b>.<br>- <b><a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">Démontez le galet enrouleur de distribution</a></b>.$pn_txt$),
    ('238', '306', 'S4_REPOSE', 'e938472b111e74a6f815189dbc1e3975', '210f5041e5d114970c954dc4cd074402',
     'Repose et remontage : courroie de distribution',
     $pn_txt$<p>Le remontage de la courroie de distribution est l'opération de précision la plus critique sur un moteur à courroie. Un écart d'une dent sur les pignons de calage provoque un désynchronisation de l'allumage et de l'injection. Sur les moteurs à pistons interférents (majorité des diesels et de nombreux essences), une dent de décalage suffit à provoquer un contact soupapes-pistons au premier démarrage.</p>
<ol>
  <li>Vérifiez que la <b>courroie de distribution neuve</b> a le même nombre de dents que celle démontée. Comptez les dents sur les deux courroies avant de procéder au montage. Un écart annule la garantie constructeur sur le moteur.</li>
  <li>Changez systématiquement le <b>galet tendeur de distribution</b> et le <b>galet enrouleur de distribution</b> en même temps que la courroie. Des galets neufs sur une courroie usée, ou des galets usés sur une courroie neuve, sont tous deux sources de défaillance précoce.</li>
  <li>Contrôlez le bon fonctionnement de la <b>pompe à eau</b> : tournez-la à la main — elle doit tourner sans jeu ni résistance anormale. Si la pompe présente un roulement rugueux ou une fuite de l'axe, remplacez-la maintenant (l'accès est libre et le coût marginal).</li>
  <li>Remontez les <b>galets tendeur et enrouleur</b> et contrôlez la position des repères du galet tendeur par rapport à la culasse (selon constructeur, flèche ou trait de référence aligné).</li>
  <li>Contrôlez la position des repères de la <b>poulie d'arbre à cames</b> et de la <b>roue dentée de vilebrequin</b> avec les piges de calage constructeur. Ne procédez au montage de la courroie que si le moteur est en position point mort haut cylindre 1 confirmée.</li>
  <li>Remettez en place la <b>courroie de distribution neuve</b> en respectant scrupuleusement le cheminement et le sens de montage (flèche imprimée sur la courroie indique le sens de rotation). Commencez par le pignon de vilebrequin, puis l'enrouleur, puis l'arbre à cames, puis le tendeur.</li>
  <li>Réglez la tension de la courroie avec le galet tendeur selon la méthode constructeur. Sur les tendeurs automatiques : relâchez la bride de blocage et laissez le tendeur prendre sa position libre. Sur les tendeurs manuels : amenez le repère mobile jusqu'au repère fixe puis serrez l'écrou au couple prescrit.</li>
  <li>Tournez le vilebrequin 6 tours à la main dans le sens horaire (côté distribution). Vérifiez que les piges de calage se réengagent sans forcer dans les trous constructeur. Si les piges refusent de s'engager, le calage est incorrect — recommencez depuis l'étape 5.</li>
  <li>Démontez les piges et outils de calage. Remontez les <b>carters de distribution</b>, le <b>support moteur</b>, la <b>poulie de vilebrequin</b> (au couple prescrit, souvent 100 à 150 N·m + angle), la <b>courroie d'accessoires</b>, le pare-boue et la roue.</li>
  <li>Descendez le véhicule. <b>Rebranchez la batterie</b>. Démarrez et vérifiez l'absence de bruit anormal (claquement, sifflement). Après 500 km, vérifiez la tension de la courroie si le galet est manuel. Contrôlez l'absence de code défaut de calage (P0016, P0017, P0018, P0019) à la valise OBD.</li>
</ol>$pn_txt$),
    ('conseil-306-S5-1771439208648', '306', 'S5', '829dcac0e91a521c7e178a021c1015ee', 'a2e940bbb8cccfbd2817843ca1451c23',
     'Erreurs à éviter avec les courroie de distribution :',
     $pn_txt$<p>Lors du remplacement d'une courroie de distribution, les erreurs suivantes peuvent avoir des conséquences graves :</p>
<ol>
<li><strong>Remplacer la courroie seule sans les galets ni la pompe à eau</strong> — Les galets tendeurs et enrouleurs s'usent au même rythme que la courroie. Un galet défaillant peut casser une courroie neuve → Toujours remplacer le kit complet (courroie + galets + pompe à eau si entraînée par la courroie).</li>
<li><strong>Ne pas respecter le calage de distribution</strong> — Un décalage même faible entre les repères de l'arbre à cames et du vilebrequin entraîne une perte de puissance, des ratés, voire la destruction du moteur (moteur interférent) → Utiliser les outils de calage spécifiques au moteur et vérifier la concordance de tous les repères avant de retirer les outils.</li>
<li><strong>Faire tourner le moteur à la main avant de vérifier le calage</strong> — Faire tourner un moteur non calé provoque un choc pistons/soupapes sur les moteurs interférents → Vérifier le calage visuel et avec les outils appropriés avant tout mouvement du moteur.</li>
<li><strong>Réutiliser la courroie déposée même temporairement</strong> — Une courroie de distribution qui a travaillé ne doit jamais être remontée, même pour un essai → Monter la courroie neuve définitivement dès la dépose de l'ancienne.</li>
<li><strong>Ne pas vérifier la tension de la courroie après montage</strong> — Une courroie trop tendue détruit les galets et la pompe à eau ; trop lâche, elle peut sauter de ses repères → Vérifier la tension selon la méthode constructeur (tendeur automatique ou clic selon les systèmes).</li>
</ol>$pn_txt$),
    ('conseil-306-S6-20260301', '306', 'S6', 'e92a8c09f9c1a9167395b316039d7336', '3840f0202f948108847f601f076a5c67',
     'Vérifications après remplacement — Courroie de distribution',
     $pn_txt$<p>Le remplacement de la courroie de distribution est l'intervention la plus critique en termes de conséquences en cas d'erreur. Une courroie mal calée de quelques dents suffit à provoquer une collision soupapes/pistons et détruire le moteur au premier démarrage. Les vérifications suivantes sont non négociables.</p>
<ul>
<li><strong>Contrôler le calage de la distribution avant le premier démarrage</strong> : avec le moteur en position PMH (point mort haut), vérifier que tous les repères de calage sont alignés simultanément — repère du vilebrequin sur le carter inférieur et repères des arbres à cames sur le cache-culasse. Toute discordance d'un seul cran impose de recommencer le calage.</li>
<li><strong>Vérifier le couple de serrage des galets</strong> : le galet tendeur et le galet enrouleur doivent être serrés aux couples préconisés par le constructeur (généralement 20 à 45 Nm selon le moteur). Un galet sous-serré se desserre en fonctionnement et fait perdre la tension de courroie.</li>
<li><strong>Contrôler la tension de la courroie après le premier démarrage</strong> : sur les systèmes à tendeur hydraulique, vérifier que le témoin de position du tendeur est dans la plage verte. Sur les tendeurs mécaniques, la courroie ne doit pas vibrer ni claquer entre les galets.</li>
<li><strong>Écouter les premiers tours moteur</strong> : les 30 premières secondes de fonctionnement sont déterminantes. Tout claquement sec ou bruit métallique à froid impose un arrêt immédiat et un contrôle du calage. Ne pas dépasser 1 000 tr/min lors de ce premier démarrage.</li>
<li><strong>Vérifier l'absence de fuite de liquide de refroidissement</strong> : si la pompe à eau a été remplacée simultanément (ce qui est fortement conseillé), inspecter la bride de pompe et les durites adjacentes après 5 minutes de chauffe. Toute fuite sur la pompe neuve impose un arrêt avant que le moteur ne surchauffe.</li>
<li><strong>Contrôler le niveau d'huile moteur</strong> : lors du démontage de la distribution, des projections d'huile peuvent réduire le niveau. Vérifier la jauge avant le premier démarrage et compléter si nécessaire. Un moteur insuffisamment lubrifié après une distribution neuve est une cause fréquente de casse précoce.</li>
<li><strong>Effectuer un premier trajet court à régime modéré</strong> : les 50 premiers km, maintenir le régime sous 3 000 tr/min et éviter les fortes accélérations. Après ce trajet, contrôler visuellement la courroie depuis les trappes d'accès pour détecter tout déplacement latéral ou usure de bord.</li>
</ul>$pn_txt$),
    ('conseil-306-S_GARAGE-1775149366260', '306', 'S_GARAGE', '89cbd2d6279c9a5950f587d7ab9890ae', 'dbf76089db4f813609ab66f6dfeed21c',
     'Quand confier le remplacement des courroie de distribution à un professionnel :',
     $pn_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pn_txt$),
    ('conseil-306-S7-1771439208715', '306', 'S7', '53942ec47cf95b01e58328a323a5ae19', '4bde21ddf3c0e35ec50307f2ce6f307c',
     'Pièces à contrôler et à remplacer avec les courroie de distribution :',
     $pn_txt$- <b><a href="/pieces/courroie-d-accessoire">courroie d'accessoire</a></b><br>- <b><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur de courroie d'accessoire</a></b><br>- <b><a href="/pieces/galet-tendeur-de-courroie-d-accessoire">galet tendeur de courroie d'accessoire</a></b><br>- <b><a href="/pieces/kit-de-distribution">kit de distribution</a></b><br>- <b><a href="/pieces/pompe-a-eau">pompe a eau</a></b><br>- <b><a href="/pieces/poulie-d-arbre-a-came">poulie d'arbre a came</a></b><br>- <b><a href="/pieces/poulie-vilebrequin">poulie vilebrequin</a></b>$pn_txt$),
    ('conseil-306-S8-1771439208766', '306', 'S8', '824757587913931974a05dd37f7f32c4', 'd88606fe3603728b27fd61acac43dc87',
     'Questions fréquentes sur les courroie de distribution :',
     $pn_txt$<details><summary><b>Comment choisir Courroie de distribution compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence exacte avant montage.</p></details>
<details><summary><b>Quand remplacer Courroie de distribution ?</b></summary><p>En cas de aucun symptôme visible courroie casse ou de dégradation mesurable, il faut contrôler rapidement avant panne secondaire.</p></details>
<details><summary><b>Puis-je monter Courroie de distribution sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références. En cas de doute, appliquez la procédure constructeur.</p></details>$pn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_courroie_distribution_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_courroie_distribution_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PN courroie_distribution_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_distribution_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_courroie_distribution_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_courroie_distribution_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_distribution_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_courroie_distribution_r3_retour$;
