-- =============================================================================
-- Migration : filtre à huile, texte servi de la page conseils R3 corrigé (mandat NP)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 7, 11 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : extraits d'autres sites, dont de l'anglais, dans le démontage ; diagnostic creux ;
--    intervalles qui se contredisent ; chiffres et symptômes sans source ; fautes.
-- DÉMONTAGE : texte neuf et court, deux éditeurs par étape (captures RAW) ; une précaution à
--    une seule source est attribuée (« Selon … »). Le reste n'ajoute que les causes du
--    tableau de diagnostic. Sources : rapport du mandat NP.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte ;
--    les textes Google par leur md5. Les 11 lignes et les textes Google à l'état d'origine :
--    corrigés. Tous déjà corrigés : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261225_seo_r3_filtre_a_huile_texte_corrige_mandat_np.down.sql, à la main.

DO $np_g7$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g7 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g7 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('18', '7', 'S1', '8017a7d6fdf05fb97b1d94ef09ba8e0b', '8140d1f16ac0da5cf3cb7d670ccb9d92',
     'Fonction du filtre à huile :',
     $np_txt$Le filtre à huile retient les impuretés métalliques et les résidus de combustion présents dans l'huile moteur. Il protège ainsi les pistons, les bielles et l'arbre à cames.<br>Pièces liées : <b>huile moteur</b>, <b>joint de vidange carter</b>, <b>filtre à air</b>, <b>filtre à carburant</b>, <b>filtre d'habitacle</b>, <b>bouchon de vidange</b>.
<p>Sans filtration efficace, les impuretés abrasives circulent dans le circuit et accélèrent l'usure du moteur.</p>$np_txt$),
    ('20', '7', 'S2', '74ba8ebc5854c4d728b0630422ff6106', '4cff341b18d2fdf9429aa1ccd325e245',
     'Quand changer le filtre à huile :',
     $np_txt$Le <b>filtre à huile</b> se change à chaque vidange. Suivez l'intervalle fixé par le constructeur, indiqué dans le carnet d'entretien de votre véhicule.<br><b>Signes qui demandent un contrôle :</b><br>- Voyant de pression d'huile qui s'allume ou clignote : arrêtez-vous en lieu sûr et coupez le moteur<br>- Niveau d'huile qui baisse de façon répétée<br>- Trace d'huile autour du filtre$np_txt$),
    ('conseil-7-S2_DIAG-1774724299375', '7', 'S2_DIAG', '5b589045fc15d9ca7a86d9da4e1f2db1', 'bc55fec4d37aef54641054c89496ff5e',
     'Diagnostic rapide du filtre à huile :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Voyant de pression d'huile allumé en roulant</td><td>Niveau d'huile trop bas</td><td>Arrêtez-vous en lieu sûr, coupez le moteur, contrôlez le niveau et complétez. Ne repartez pas si le voyant reste allumé.</td></tr><tr><td>Voyant de pression d'huile allumé alors que le niveau est bon</td><td>Capteur de pression d'huile ou câblage défectueux ; une vraie perte de pression reste possible</td><td>Ne roulez pas : faites contrôler la pression d'huile et le capteur par un atelier.</td></tr><tr><td>Trace d'huile autour du filtre après la vidange</td><td>Ancien joint resté collé sur le moteur, joint mal placé ou filtre trop serré</td><td>Coupez le moteur, puis contrôlez le joint et le serrage du filtre.</td></tr><tr><td>Niveau d'huile qui baisse entre deux vidanges</td><td>Consommation normale du moteur, si elle reste faible</td><td>Complétez avec l'huile prescrite par le constructeur. Si la baisse est anormale ou se répète, consultez un atelier.</td></tr></tbody></table>$np_txt$),
    ('conseil-7-S3-1771371936696', '7', 'S3', '0d0402a5e3705ea2f25c702d81ac9fae', '69457f4f5eb440ad4675b952100d84ac',
     'Comment choisir votre filtre à huile :',
     $np_txt$Pour choisir le bon filtre à huile, vérifiez :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Motorisation de votre véhicule<br>- Type de filtre monté (filtre à visser ou cartouche placée dans un boîtier)<br>- Référence du constructeur (si disponible)<br>- Diamètre du filetage et du joint torique<br>- Présence d'un clapet anti-retour, si le filtre d'origine en a un<br>- Présence d'un clapet de dérivation (protection du moteur si le filtre est colmaté)$np_txt$),
    ('21', '7', 'S4_DEPOSE', '1856c1d49d51918e6b3c98a1d8479418', '41185ead4542fb06adc0b5ba407509ff',
     'Démontage du filtre à huile :',
     $np_txt$<p>Le filtre à huile se démonte pendant la vidange. L'huile chaude brûle la peau : laissez le moteur refroidir jusqu'à ce qu'il soit tiède. Ne passez jamais sous une voiture tenue par le seul cric.</p>
<ol>
  <li>Garez la voiture sur un sol plat, serrez le frein de stationnement et coupez le moteur.</li>
  <li>Si vous devez passer dessous, levez la voiture aux points prévus par le constructeur et posez-la sur des chandelles.</li>
  <li>Ouvrez le capot. Gardez les mains loin du ventilateur : il peut démarrer même moteur arrêté. Dévissez le bouchon de remplissage d'huile, en haut du moteur.</li>
  <li>Placez un bac sous le bouchon de vidange, dévissez ce bouchon et laissez l'huile s'écouler.</li>
  <li>Remettez le bouchon de vidange avec un joint neuf, sans serrer trop fort.</li>
  <li>Déplacez le bac sous le filtre. Filtre à visser : desserrez-le avec une clé à filtre, puis finissez à la main. Cartouche : dévissez le couvercle du boîtier et sortez l'élément filtrant.</li>
  <li>Retirez l'ancien joint : il peut rester collé sur le moteur. Nettoyez ensuite la surface d'appui.</li>
  <li>Essuyez l'huile tombée sur le moteur. Selon Renault, de l'huile sur une pièce chaude peut prendre feu.</li>
  <li>Lavez-vous les mains : selon Kia, l'huile usagée est dangereuse pour la peau. Déposez l'huile et le filtre usagés en déchèterie, jamais à la poubelle.</li>
</ol>$np_txt$),
    ('22', '7', 'S4_REPOSE', 'fb660b7a0e0be0ee5c7c6023b67f1ec1', '7ae650bf4d81ed616fdf133b718874a4',
     'Remontage du filtre à huile :',
     $np_txt$- Vérifiez que le <b>filtre à huile</b> neuf est identique à celui démonté.<br>- Remplacez les joints d'étanchéité du <b>filtre à huile</b>.<br>- Lubrifiez les joints neufs avec de l'huile moteur propre avant de les remonter.<br>- Mettez en place le <b>filtre à huile</b>.<br>- Dans le cas d'un <b>filtre à huile</b> à visser, vissez-le jusqu'au contact du joint, puis serrez-le selon l'indication portée sur le filtre ou son emballage.<br>- Dans le cas d'une cartouche, placez-la dans son boîtier et serrez le couvercle au couple prescrit par le constructeur.<br>- Vérifiez que le bouchon de vidange est remonté et serré.<br>- Ouvrez le bouchon de remplissage d'huile moteur.<br>- Versez la quantité d'huile préconisée par le constructeur.<br>- Contrôlez le niveau avec la jauge et rajoutez de l'huile si nécessaire.<br>- Refermez le bouchon de remplissage.<br>- Démarrez le moteur et laissez-le tourner un peu au ralenti, jamais dans un local fermé : les gaz d'échappement sont toxiques.<br>- Arrêtez le moteur et laissez-le refroidir.<br>- Contrôlez de nouveau le niveau d'huile.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-a-huile">fiche technique Filtre à huile</a>.</p>$np_txt$),
    ('conseil-7-S5-1771371936739', '7', 'S5', '528817c2aa882c0b5f312bf902c383c7', 'e1d58f5804760f444eeb9a8d0b0a74b7',
     'Erreurs à éviter avec le filtre à huile :',
     $np_txt$<p>Le filtre à huile est remplacé à chaque vidange. Des erreurs simples peuvent pourtant compromettre la lubrification du moteur et générer des dommages coûteux.</p>
<ol>
  <li><strong>Oubli de lubrifier le joint torique avant le montage</strong> — un joint monté à sec peut fuir → enduire légèrement le joint torique du filtre neuf avec de l'huile moteur propre avant le montage</li>
  <li><strong>Serrage excessif du filtre à la clé</strong> — un filtre trop serré peut fuir → visser jusqu'au contact du joint, puis serrer selon l'indication portée sur le filtre ou son emballage</li>
  <li><strong>Filtre non adapté au moteur</strong> — un filtre qui ressemble à l'ancien n'est pas forcément prévu pour votre moteur → choisir un filtre dont la référence correspond à votre véhicule</li>
  <li><strong>Démarrage sans vérification du niveau après la vidange</strong> — un manque d'huile abîme le moteur → vérifier le niveau sur la jauge avant de démarrer, puis de nouveau après un court ralenti, moteur arrêté</li>
  <li><strong>Mauvais type de filtre commandé (à visser ou cartouche)</strong> — les deux types ne sont pas interchangeables → identifier le type monté sur votre moteur avant de commander</li>
</ol>$np_txt$),
    ('conseil-7-S6-1771938637895', '7', 'S6', '88c80c370d75ca0d6820298c2f4324e9', '40ab8da130a173cc95e1826593c3b6d2',
     'Vérifications après remplacement du filtre à huile :',
     $np_txt$- <strong>Niveau d'huile à la jauge</strong> : après le premier démarrage, arrêtez le moteur et vérifiez le niveau. Le filtre neuf s'est rempli d'huile et le niveau a baissé. Complétez si nécessaire entre les repères MIN et MAX.<br>- <strong>Étanchéité du filtre</strong> : après quelques instants de ralenti, inspectez le filtre et le bouchon de vidange. Aucune goutte ne doit apparaître. En cas de suintement, faites contrôler le joint et le serrage par un professionnel.<br>- <strong>Étanchéité du joint torique</strong> : vérifiez qu'aucune trace d'huile ne coule le long du bloc moteur. Cause fréquente : ancien joint resté collé sous le filtre neuf.<br>- <strong>Voyant de pression d'huile éteint</strong> : il doit s'éteindre après le démarrage. S'il reste allumé, coupez le moteur immédiatement, puis vérifiez le niveau et le serrage du filtre.<br>- <strong>Essai du moteur au ralenti</strong> : écoutez le moteur. En cas de cliquetis ou de bruit anormal, coupez le moteur et faites contrôler la pression d'huile.<br>- <strong>Remise à zéro du rappel d'entretien</strong> : sur les véhicules équipés, réinitialisez le compteur de vidange selon la procédure du constructeur. Sinon, le rappel d'entretien reste affiché.<br>- <strong>Essai sur route</strong> : faites un court trajet en montant progressivement en régime. Vérifiez ensuite le niveau d'huile à froid et inspectez le filtre une dernière fois.$np_txt$),
    ('conseil-7-S_GARAGE-1772504383540', '7', 'S_GARAGE', '94dda3890b56f36024031f1fbe039d6f', 'cda333dc02482bc1653b7902ad11f795',
     'Quand confier le remplacement du filtre à huile à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- le voyant de pression d'huile reste allumé alors que le niveau est bon<br>- le niveau d'huile baisse de façon anormale ou répétée<br>- une fuite persiste autour du filtre après son remplacement<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$np_txt$),
    ('conseil-7-S7-1771371936783', '7', 'S7', '75b2d2f119372cc279ab391c16db5496', 'fd6dbfe478c76e10dc134fd4170c8e87',
     'Pièces à contrôler et à remplacer avec le filtre à huile :',
     $np_txt$- <b><a href="/pieces/huile-moteur">huile moteur</a></b><br>- <b><a href="/pieces/joint-de-vidange-carter">joint de vidange carter</a></b><br>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/bouchon-de-vidange">bouchon de vidange</a></b>$np_txt$),
    ('conseil-7-S8-1771509122681', '7', 'S8', '2c9a899bc6f124d56c7bbb0832ce313c', '3926b585d9366a518210cd860268034c',
     'Questions fréquentes sur le filtre à huile :',
     $np_txt$<details><summary><b>Filtre à huile d'origine ou adaptable : que choisir ?</b></summary><p>Les deux conviennent si la référence correspond à votre véhicule. Vérifiez le type de filtre, le filetage et le diamètre du joint.</p></details>
<details><summary><b>Comment savoir si mon filtre à huile est bouché ?</b></summary><p>Ne vous fiez pas à un signe : changez le filtre à chaque vidange. Si le voyant de pression d'huile s'allume, le filtre n'est pas forcément en cause. Arrêtez-vous en lieu sûr, coupez le moteur et contrôlez d'abord le niveau d'huile.</p></details>
<details><summary><b>Tous les combien changer le filtre à huile ?</b></summary><p>À chaque vidange, selon l'intervalle fixé par le constructeur de votre véhicule. Ne réutilisez jamais un ancien filtre, même récent.</p></details>
<details><summary><b>Peut-on changer le filtre à huile soi-même ?</b></summary><p>Oui, lors de la vidange, si vous pouvez lever et caler la voiture en sécurité. Une clé à filtre peut être nécessaire. Huilez le joint neuf, vissez le filtre jusqu'au contact du joint, puis serrez selon l'indication portée sur le filtre ou son emballage.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à huile ?</b></summary><p>Ne serrez pas trop le filtre : il peut fuir. N'oubliez pas de retirer l'ancien joint, qui peut rester collé sur le bloc moteur.</p></details>
<details><summary><b>Peut-on changer le filtre à huile sans faire la vidange ?</b></summary><p>C'est techniquement possible, mais déconseillé : retirer le filtre fait perdre de l'huile, et le filtre neuf travaillerait avec une huile usagée.</p></details>
<details><summary><b>Le joint torique se change-t-il en même temps que le filtre ?</b></summary><p>Oui, à chaque fois. Avec une cartouche, le joint torique est souvent fourni. Vérifiez toujours que l'ancien joint n'est pas resté collé sur le bloc moteur.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g7) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 12 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g7 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12 AND p.skp_pg_id = 7;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '1f5ee89af0ee378b2f19cc839bc4b28e' THEN
    RAISE NOTICE 'mandat NP g7 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'f9811c8735fcb9e1f67b01e977c24e8c' THEN
    RAISE EXCEPTION 'mandat NP g7 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'f9811c8735fcb9e1f67b01e977c24e8c' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g7);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g7 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g7 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g7 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g7 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g7)) THEN
    RAISE EXCEPTION 'mandat NP g7 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre à huile : symptômes, quand et comment le changer'::text,
           'meta_description', 'Voyant d''huile allumé, trace d''huile, niveau qui baisse : que contrôler ? Quand changer le filtre à huile, comment le démonter et le remonter, erreurs à éviter.'::text)
   WHERE p.skp_id = 12 AND p.skp_pg_id = 7
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'f9811c8735fcb9e1f67b01e977c24e8c';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 12) THEN
    RAISE EXCEPTION 'mandat NP g7 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g7$;
