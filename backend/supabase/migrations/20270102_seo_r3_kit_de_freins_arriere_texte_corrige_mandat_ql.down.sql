-- =============================================================================
-- Retour de 20270102_seo_r3_kit_de_freins_arriere_texte_corrige_mandat_ql.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ql_kit_freins_arriere_r3_retour$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; chr(2) tient lieu de NULL.
  CREATE TEMP TABLE ql_kit_freins_arriere_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ql_kit_freins_arriere_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-3859-S1', '3859', 'S1', 'bfbc61479bb061f9f9b195cc33e0f37d', '7fb8fe13548cd9d66089070dd295df8c',
     NULL,
     $ql_txt$Le kit de freins arrière regroupe l'ensemble des pièces nécessaires au remplacement complet du système de freinage arrière à tambour : mâchoires de frein, cylindres de roue, ressorts de rappel, accessoires de fixation et parfois les tambours. Le kit garantit la compatibilité entre toutes les pièces.<br><br><b>Niveau de difficulté :</b> Intermédiaire — plus complexe que les freins à disque car le mécanisme à tambour comporte de nombreux ressorts et clips. Comptez 1h30 à 2h30 par côté.<br><b>Outils :</b> jeu de pinces à ressorts de frein, repousse-piston de cylindre, clé à tuyauter (raccord hydraulique), clé dynamométrique.<br><br>Pièces liées : <b>tambour de frein</b>, <b>câble de frein à main</b>, <b>liquide de frein</b> (purge obligatoire).$ql_txt$),
    ('conseil-3859-S2', '3859', 'S2', '863e3fcaa0ed063fcb09ae9b777c5ccf', '3ada50eb4623d1dc3e4307a1dedf9584',
     NULL,
     $ql_txt$Intervalle : environ 80 000 km ou selon usure. Les freins arrière s'usent moins vite que les freins avant (30% de l'effort de freinage seulement).<br><b>Symptômes de défaillance :</b><br><ul><li>Frein à main qui ne tient plus correctement — garnitures usées ou câble détendu</li><li>Freinage arrière bruyant ou qui grince — garniture au métal, contact métal/métal sur le tambour</li><li>Fuite de liquide au niveau des roues arrière — cylindre de roue percé, joints internes HS. En cas de fuite, ne roulez pas et faites dépanner la voiture.</li><li>Ressorts de rappel cassés ou détendus — les mâchoires ne reviennent plus en position, frottement permanent</li><li>Freinage arrière déséquilibré — le véhicule dévie au freinage, un côté freine plus que l'autre</li><li>Odeur de brûlé après freinages répétés — surchauffe par frottement permanent (ressort cassé ou cylindre grippé)</li></ul>$ql_txt$),
    ('conseil-3859-S3', '3859', 'S3', 'cfd27dd8eead1769197d26e16fc4df57', '67cf69f00087b7882d70e2367bf9eb79',
     NULL,
     $ql_txt$Pour choisir le bon kit de freins arrière :<br><ul><li><b>Kit complet vs pièces séparées :</b> le kit complet est souvent 15-20% moins cher que les pièces séparées et garantit la compatibilité mâchoires + cylindres + ressorts</li><li><b>Diamètre du tambour :</b> vérifier le diamètre exact (180, 200, 203, 228 mm selon véhicule) — un kit de mauvais diamètre ne se monte pas</li><li><b>Avec ou sans cylindres :</b> certains kits incluent les cylindres de roue, d'autres non — si les cylindres fuient, prendre le kit avec cylindres</li><li><b>Marques :</b> Brembo, ATE, TRW (premium), Bosch, Ferodo, Textar (standard) — les pièces de freinage sont des organes de sécurité, privilégier la qualité</li><li><b>Budget :</b> 40 à 150 EUR le kit — le surcoût d'un kit premium est marginal face au coût de main d'oeuvre</li></ul>$ql_txt$),
    ('conseil-3859-S4_DEPOSE', '3859', 'S4_DEPOSE', '7c5912fa9f38d8a88848e0bd9870f8d3', 'bb54885ce5d7ccf2c7d58210db8fc1ad',
     NULL,
     $ql_txt$<b>1.</b> Garez la voiture sur un sol plat et stable, puis calez les roues avant : le frein à main sera relâché et ne retiendra plus la voiture. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul. Déposez ensuite les roues arrière.<br><b>2.</b> Vérifiez que les cales tiennent bien, puis desserrez le frein à main. N'appuyez pas sur la pédale de frein quand un tambour est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.<br><b>3.</b> Retirer le tambour de frein (s'il reste bloqué, ne frappez jamais en son centre : suivez la méthode du constructeur ou appelez un professionnel).<br><b>4.</b> Photographier le montage des ressorts et clips AVANT démontage — le remontage est complexe sans repère.<br><b>5.</b> Déposer les ressorts de rappel et de maintien avec la pince spécifique.<br><b>6.</b> Décrocher le câble de frein à main de la mâchoire.<br><b>7.</b> Débrancher le raccord hydraulique du cylindre de roue (clé à tuyauter, obturer pour limiter la perte de liquide).<br><b>8.</b> Déposer les mâchoires et le cylindre de roue.$ql_txt$),
    ('675', '3859', 'S4_REPOSE', '5182f600b557f256dcaa0099164de7fd', 'c7417b5171b1cfb76e531bde6d19df90',
     'Repose et remontage : kit de freins arrière',
     $ql_txt$<h3>Remontage du kit de freins arrière (à tambour) — procédure complète</h3>
<p>Le remontage d'un kit de freins arrière à tambour est plus complexe que la simple dépose : le positionnement des ressorts, l'orientation des mâchoires et le réglage du mécanisme de rattrapage conditionnent directement l'efficacité du freinage et du frein à main.</p>
<ol>
<li><b>Nettoyage du flasque</b> — Pulvériser du nettoyant frein sur le flasque (plateau support) et essuyer les dépôts de poussière de garniture. Ne jamais souffler à l'air comprimé. Inspecter le flasque pour détecter des traces de fuite de cylindre de roue #LinkGamme_277# ou de rouille excessive.</li>
<li><b>Contrôle des pièces associées</b> — Avant de commencer le remontage, inspecter le <b><a href="/pieces/tambour-de-frein-123.html">tambour de frein #LinkGamme_123#</a></b> (diamètre intérieur maximal gravé, absence de rainures profondes), le <b><a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a></b> (absence de fuite, pistons souples) et le <b><a href="/pieces/cable-de-frein-a-main-124.html">câble de frein à main #LinkGamme_124#</a></b> (absence d'effilochage, coulissement libre).</li>
<li><b>Lubrification des portées de mâchoires</b> — Appliquer une <b>très fine couche de graisse cuivre</b> (anti-seize) uniquement sur les portées d'appui des mâchoires sur le flasque (les ergots sur lesquels glissent les mâchoires). Ne jamais graisser les garnitures elles-mêmes ni la surface intérieure du tambour.</li>
<li><b>Remontage du cylindre de roue</b> — Fixer le cylindre de roue sur le flasque au couple donné par le constructeur. Engagez le raccord à la main sans vriller la canalisation. Si le filetage est abîmé ou si le raccord résiste pendant le vissage à la main, arrêtez le montage et faites contrôler le raccord. Sinon, serrez-le au couple prescrit par le constructeur.</li>
<li><b>Mise en place des mâchoires</b> — Positionner la <b>mâchoire primaire</b> (garniture plus courte, côté roue avant) et la <b>mâchoire secondaire</b> (garniture plus longue, côté frein à main). Les deux extrémités de chaque mâchoire s'appuient sur les ergots du flasque et sur les pistons du cylindre de roue.</li>
<li><b>Montage des ressorts de rappel</b> — Engager les ressorts du kit avec l'outil dédié (tournevis à ressort ou pince à circlips). Le ressort supérieur relie les deux têtes de mâchoires ; les ressorts de fixation inférieurs maintiennent chaque mâchoire contre le flasque (rotation à 90°). Respecter le sens de montage de chaque ressort.</li>
<li><b>Câble de frein à main</b> — Engager l'extrémité du câble dans la came de frein à main (levier situé sur la mâchoire secondaire). Le câble doit s'encliqueter sans forcer. Si le câble passe difficilement, vérifier que la came n'est pas grippée.</li>
<li><b>Réglage du mécanisme de rattrapage</b> — Si le tambour ne rentre pas, ne forcez pas. Faites vérifier la référence et la position des pièces, le câble et le mécanisme de rattrapage avant de modifier le réglage. Suivez la procédure de réglage du constructeur. Un réglage trop serré provoque un échauffement et une usure accélérée.</li>
<li><b>Remontage du tambour</b> — Remettre le tambour en place, serrer la vis de retenue au couple donné par le constructeur. Après remontage, vérifiez selon la notice que le tambour tourne sans point dur. En cas de blocage ou de doute, ne roulez pas et faites contrôler le montage.</li>
<li><b>Purge du circuit de freinage</b> — Si le cylindre de roue a été déposé ou remplacé, la purge du circuit est obligatoire. Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule. Le bocal doit toujours contenir du liquide neuf pendant la purge. Vérifier le niveau du <b>liquide de frein</b> dans le maître-cylindre.</li>
<li><b>Réglage du frein à main</b> — Reposer la roue, descendre le véhicule et serrer les vis de roue au couple du constructeur. Faites effectuer la purge et le réglage du frein de stationnement selon la procédure du constructeur. Faites contrôler l'étanchéité et l'efficacité des freins avant de rouler. Au moindre doute, ne roulez pas.</li>
<li><b>Premier essai</b> — Avant de rouler, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas. Si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Suivez les consignes de rodage du fabricant. En cas de danger, freinez immédiatement, même pendant le rodage.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/kit-de-freins-arriere">fiche technique Kit de freins arrière</a>.</p>$ql_txt$),
    ('conseil-3859-S5', '3859', 'S5', 'f514b91ee314571c2cea20fbd1f95dad', 'b07325be039f37d784188df9e2c5c9f0',
     NULL,
     $ql_txt$Erreurs fréquentes avec le kit de freins arrière :<br><ul><li>Ne pas photographier le montage des ressorts avant démontage — le remontage d'un mécanisme à tambour est un puzzle sans repère visuel</li><li>Oublier de purger le circuit de frein après remplacement des cylindres — l'air dans le circuit rend la pédale molle et le freinage arrière inefficace</li><li>Ne pas remplacer les ressorts et clips avec les mâchoires — des ressorts fatigués sur des mâchoires neuves provoquent un frottement permanent et une surchauffe</li><li>Monter le kit sans régler le frein à main — le rattrapage de jeu mâchoires/tambour est indispensable pour que le frein de parking tienne</li><li>Remplacer un seul côté — toujours remplacer les deux côtés (gauche + droite) pour un freinage équilibré</li><li>Ne pas vérifier l'état du tambour — un tambour ovalisé ou rainuré use les mâchoires neuves prématurément. Mesurer au pied à coulisse</li></ul>$ql_txt$),
    ('conseil-3859-S6', '3859', 'S6', '2a16a9deb7a92b94d6ac40af08b5ab66', '157367e380246bdc353dc6e8592cd550',
     NULL,
     $ql_txt$Après le remplacement du kit de freins arrière :<br><ul><li><b>Avant de rouler :</b> Faites effectuer la purge et le réglage du frein de stationnement selon la procédure du constructeur. Faites contrôler l'étanchéité et l'efficacité des freins avant de rouler. Au moindre doute, ne roulez pas.</li><li><b>Pédale :</b> appuyez plusieurs fois, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ou s'il y a une trace humide près d'une roue, ne roulez pas.</li><li><b>Premier essai :</b> si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit. Sinon, ne roulez plus et faites contrôler les freins</li><li><b>Rodage :</b> Suivez les consignes de rodage du fabricant. En cas de danger, freinez immédiatement, même pendant le rodage.</li></ul>$ql_txt$),
    ('conseil-3859-S_GARAGE-1773272677583', '3859', 'S_GARAGE', '38dcabbfe4d1facbffb42ac3a17ab413', '6de2c159516591ca1d6a6b482ee9ad98',
     'Quand confier le remplacement des kit de freins arrière à un professionnel :',
     $ql_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ql_txt$),
    ('676', '3859', 'S7', 'fe31697cda077f8afbac70772eaa1a43', '0dd3e60d0f242a681a91e75381f43b04',
     'Pièces à contrôler et à remplacer avec les kit de freins arrière :',
     $ql_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un kit de freins arrière ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le kit de freins arrière compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon kit de freins arrière est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un kit de freins arrière défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Non. Ne roulez pas si du liquide de frein fuit, si la pédale est molle, si une roue chauffe ou se bloque, ou si le frein à main ne tient plus. Faites contrôler les freins avant de reprendre la route.</p></div></div></div><hr>- <b><a href="/pieces/cable-de-frein-a-main">câble de frein à main</a></b><br>- <b><a href="/pieces/capteur-abs">capteur abs</a></b><br>- <b><a href="/pieces/cylindre-de-roue">cylindre de roue #LinkGamme_277#</a></b><br>- <b><a href="/pieces/flexible-de-frein">flexible de frein #LinkGamme_83#</a></b><br>- <b><a href="/pieces/interrupteur-des-feux-de-freins">interrupteur des feux de freins</a></b><br>- <b><a href="/pieces/machoires-de-frein">mâchoires de frein</a></b><br>- <b><a href="/pieces/tambour-de-frein">tambour de frein #LinkGamme_123#</a></b>$ql_txt$),
    ('66717274-8c12-4e68-a770-e8a4960b9658', '3859', 'S8', '22b7f3cab876af363b5f7f24be47f25d', '9d0ebcc157ff31aa0ca629eb796d1ee8',
     'Questions fréquentes sur les kit de freins arrière :',
     $ql_txt$<details><summary><b>Kit complet ou pièces séparées : que choisir ?</b></summary><p>Le kit complet est souvent 15-20% moins cher que les pièces séparées. Il garantit la compatibilité entre mâchoires, cylindres et ressorts.</p></details>
<details><summary><b>Comment savoir si je dois changer tout le kit arrière ?</b></summary><p>Frein à main inefficace, freinage arrière bruyant, fuite de cylindre de roue #LinkGamme_277#, ressorts cassés ou détendus visibles.</p></details>
<details><summary><b>Tous les combien changer le kit de frein arrière ?</b></summary><p>Entre 80 000 et 120 000 km. Profitez du changement de mâchoires pour inspecter cylindres et ressorts. Changez le kit si douteux.</p></details>
<details><summary><b>Peut-on changer le kit de frein arrière soi-même ?</b></summary><p>Oui mais technique. Dépose du tambour, des ressorts, des mâchoires et cylindres. Comptez 2h par côté. Photos avant démontage conseillées.</p></details>
<details><summary><b>Quelle erreur éviter avec le kit de frein arrière ?</b></summary><p>Ne pas mélanger pièces de différents kits. Respecter le sens de montage des mâchoires (primaire/secondaire). Purger après si cylindres changés.</p></details>$ql_txt$),
    ('eff5a65f-15bc-4602-a593-0278b6b086bc', '3859', 'META', '037cd40a3b3bd6138a1595daea2f983e', 'ec66da1c832d24368855b87df419370e',
     'Conseils de montage du kit de freins arrière',
     'Guide complet pour monter votre kit de freins arrière : compatibilité tambour, ressorts et rattrapage, réglage frein à main et FAQ freinage.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ql_kit_freins_arriere_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QL kit_freins_arriere_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ql_kit_freins_arriere_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ql_kit_freins_arriere_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ql_kit_freins_arriere_r3_retour)) THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere_r3_retour : une autre colonne a changé';
  END IF;
END
$ql_kit_freins_arriere_r3_retour$;
