-- =============================================================================
-- Migration : filtre à carburant, texte servi de la page conseils R3 corrigé (mandat NP)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 9, 11 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : démontage fait d'extraits d'autres sites, sans aucune étape ; diagnostic creux ;
--    intervalles qui se contredisent ; pressions, durées et coûts sans source ; classement
--    de marques. DÉMONTAGE : texte neuf et court, deux éditeurs par étape (captures RAW),
--    risque de feu compris ; une précaution à une seule source est attribuée (« Selon … »).
--    Le reste n'ajoute que les causes du tableau de diagnostic. Sources : rapport NP.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte ;
--    les textes Google par leur md5. Les 11 lignes et les textes Google à l'état d'origine :
--    corrigés. Tous déjà corrigés : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261225_seo_r3_filtre_a_carburant_texte_corrige_mandat_np.down.sql, à la main.

DO $np_g9$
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
  CREATE TEMP TABLE np_g9 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g9 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('28', '9', 'S1', 'c19a16c2b0a17c81051a3c05efe67d3b', '03e7d9de84b10acc3f9151a4521c326c',
     'Rôle et fonctionnement du filtre à carburant',
     $np_txt$<p>Le <b>filtre à carburant</b> retient les impuretés et l'eau contenues dans le carburant, avant qu'elles n'atteignent les organes d'injection. Il protège les composants sensibles du circuit.</p>

<p>Sur un <b>moteur diesel</b>, le filtre est placé entre le réservoir et la <b><a href="/pieces/pompe-a-injection-3904.html">pompe à injection</a></b>. Il sépare souvent l'eau du gazole : cette eau s'accumule au fond du filtre et doit être vidangée, selon le carnet d'entretien ou quand le voyant dédié s'allume. Une contamination, même faible, peut abîmer les <b><a href="/pieces/injecteur-3902.html">injecteurs</a></b> et la pompe haute pression.</p>

<p>Sur un <b>moteur essence</b>, le filtre peut être placé sur la conduite de carburant ou intégré à la <b><a href="/pieces/pompe-a-carburant-458.html">pompe à carburant</a></b>, dans le réservoir. Vérifiez alors si le filtre se remplace seul ou avec l'ensemble de la pompe.</p>

<p>Un filtre bouché gêne l'arrivée du carburant. Il peut causer des à-coups, un démarrage difficile ou une perte de puissance.</p>

<p>Le remplacement du filtre fait partie de l'entretien périodique : suivez l'intervalle fixé par le constructeur de votre véhicule.</p>

<a href="/reference-auto/filtre-a-carburant">En savoir plus : filtre à carburant — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-filtre-a-carburant">Filtre à carburant : symptômes et diagnostic express</a></p>$np_txt$),
    ('30', '9', 'S2', '67e6aa71da3257493ac367536e79c320', 'd3267c65550b036de36887118fcc2acf',
     'Quand changer le filtre à carburant :',
     $np_txt$Suivez l'intervalle fixé par le constructeur, indiqué dans le carnet d'entretien de votre véhicule.<br><b>Signes d'un filtre bouché :</b><br>- Perte de puissance, surtout à l'accélération<br>- À-coups ou moteur qui hésite<br>- Démarrage difficile<br><br><b>Odeur persistante de carburant :</b> ce n'est pas un signe d'usure, c'est un danger. Arrêtez-vous dès que possible, coupez le contact et faites contrôler la voiture.$np_txt$),
    ('conseil-9-S2_DIAG-1774724297086', '9', 'S2_DIAG', 'a7a3f899ee330fe7a3c4a8b518cacd23', '99415af07302e2465b3bf49de6e76dd3',
     'Diagnostic rapide du filtre à carburant :',
     $np_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Perte de puissance, surtout à l'accélération</td><td>Filtre bouché : le carburant arrive mal au moteur</td><td>Vérifiez dans le carnet d'entretien la date du dernier remplacement. Remplacez le filtre si l'échéance est dépassée.</td></tr><tr><td>À-coups ou moteur qui hésite</td><td>Filtre bouché ; d'autres pièces de l'injection peuvent être en cause</td><td>Remplacez le filtre s'il est à échéance. Si les à-coups continuent, demandez un diagnostic.</td></tr><tr><td>Démarrage difficile ou impossible</td><td>Filtre bouché, ou air dans le circuit après un remplacement</td><td>Après un remplacement, purgez l'air du circuit. Sinon, faites contrôler l'arrivée du carburant.</td></tr><tr><td>Odeur persistante de carburant</td><td>Fuite possible sur le circuit de carburant</td><td>Selon Renault, arrêtez-vous dès que la circulation le permet et coupez le contact. Tenez toute flamme à distance et faites contrôler la voiture.</td></tr></tbody></table>$np_txt$),
    ('conseil-9-S3-1771439251882', '9', 'S3', 'fc904dd5b43ad154a938bec3227f6a0f', '0049f8c9f7982e2a8396f69984652ef9',
     'Comment choisir votre filtre à carburant :',
     $np_txt$<p>Le filtre à carburant retient les impuretés et l'eau pour protéger les injecteurs et la pompe d'injection. Sur un diesel à injection haute pression, un filtre de qualité insuffisante peut laisser passer des particules qui abîment les injecteurs.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence doit correspondre exactement, raccords compris</li>
  <li><strong>Motorisation</strong> — diesel ou essence : les exigences de filtration sont différentes</li>
  <li><strong>Présence d'une purge d'eau</strong> — certains filtres diesel recueillent l'eau : vérifiez si votre filtre d'origine a une purge</li>
  <li><strong>Référence d'origine ou équivalence</strong> — choisissez la référence donnée par le constructeur ou son équivalence chez le fabricant du filtre</li>
  <li><strong>Ne pas confondre</strong> avec le filtre à air, le filtre à huile ou le filtre d'habitacle</li>
</ul>

<p><a href="/blog-pieces-auto/guide-achat/filtre-a-carburant">Consulter le guide d'achat filtre à carburant</a></p>$np_txt$),
    ('33', '9', 'S4_DEPOSE', 'f81e4d3863855d428e685c017b1073a3', '22f01d0fbd5aff6eadd91c217fbf2b21',
     'Démontage du filtre à carburant :',
     $np_txt$<p>Le carburant s'enflamme facilement. Travaillez dans un endroit bien ventilé, loin de toute flamme ou étincelle, et ne fumez pas. Selon Delphi, gardez un extincteur à portée de main. En cas de doute, confiez l'opération à un professionnel.</p>
<ol>
  <li>Coupez le moteur. Selon Renault et Nissan, laissez-le refroidir : il peut être très chaud. Portez des gants et des lunettes de protection.</li>
  <li>Gardez les mains loin du ventilateur du moteur : il peut démarrer seul.</li>
  <li>Si vous devez lever la voiture, posez-la sur des chandelles. Ne passez jamais dessous si elle tient avec le cric seul.</li>
  <li>Faites tomber la pression du circuit de carburant avant de l'ouvrir, selon la méthode prévue pour votre véhicule. Du carburant sous pression peut blesser et prendre feu.</li>
  <li>Placez un bac sous le filtre et gardez des chiffons à portée de main.</li>
  <li>Repérez la position des conduites. Ouvrez les raccords avec précaution, car il peut rester de la pression, puis débranchez les conduites. Débranchez aussi le connecteur électrique du filtre, s'il y en a un.</li>
  <li>Retirez l'ancien filtre sans renverser le carburant qu'il contient.</li>
  <li>Essuyez aussitôt le carburant renversé : il peut prendre feu.</li>
  <li>Mettez le carburant récupéré dans un récipient prévu pour cet usage. Selon l'ADEME, il se dépose en déchèterie.</li>
</ol>$np_txt$),
    ('34', '9', 'S4_REPOSE', '74250e6bfd7a32db4d2716b31b00b6df', 'a6b8eb9891b258aed3bcc02b6374e641',
     'Remontage du filtre à carburant',
     $np_txt$<h3>Remontage du filtre à carburant selon le type de moteur</h3>
<p>Le remontage n'est pas le même sur un diesel et sur un moteur essence. Suivez la procédure adaptée à votre moteur pour éviter une fuite ou une entrée d'air dans le circuit d'injection. Travaillez toujours loin de toute flamme.</p>

<h4>Filtre à carburant diesel (élément ou boîtier)</h4>
<ol>
<li><b>Vérification du filtre neuf</b> — Comparez le filtre neuf et l'ancien : diamètre, hauteur, position des raccords, entrée et sortie doivent être identiques.</li>
<li><b>Remplacement du joint d'étanchéité</b> — Posez le joint fourni avec le filtre neuf, ne réutilisez jamais l'ancien. Enduisez légèrement le joint neuf de carburant propre et vérifiez qu'il n'est ni vrillé ni pincé.</li>
<li><b>Mise en place du filtre</b> — Élément dans un boîtier : posez l'élément, puis refermez bien le couvercle. Filtre complet : fixez-le sur son support. Serrez au couple indiqué par le constructeur.</li>
<li><b>Raccordement des conduites</b> — Rebranchez l'arrivée et la sortie comme avant. Un raccord rapide doit s'encliqueter : tirez légèrement dessus pour vérifier qu'il tient.</li>
<li><b>Amorçage du circuit</b> — Actionnez la pompe d'amorçage, s'il y en a une, jusqu'à sentir une résistance ferme. Sans pompe d'amorçage, suivez la méthode prévue pour votre véhicule.</li>
<li><b>Contrôle d'étanchéité</b> — Démarrez le moteur et inspectez le filtre et ses raccords. À la moindre trace de carburant, coupez le moteur et corrigez la fuite avant de continuer.</li>
</ol>

<h4>Filtre à carburant essence (sur la conduite ou intégré à la pompe)</h4>
<ol>
<li><b>Filtre sur la conduite</b> — Placez le filtre dans son support, dans le sens indiqué sur son corps. Serrez les colliers selon les indications du constructeur, jamais à fond : la durite peut s'écraser.</li>
<li><b>Filtre intégré à la pompe</b> — Replacez l'ensemble dans le réservoir dans sa position d'origine, puis refermez la bague de verrouillage selon les indications du constructeur. Rebranchez le connecteur électrique et la conduite de carburant.</li>
<li><b>Mise en pression et contrôle</b> — Mettez le contact sans démarrer pour lancer la pompe, puis inspectez les raccords. Démarrez et vérifiez l'absence de fuite, moteur tournant.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-a-carburant">fiche technique Filtre à carburant</a>.</p>$np_txt$),
    ('conseil-9-S5-1771439215509', '9', 'S5', '43ace0267fa08f097edccd571707ae71', '9779e1dc351c15b8d058075bec67ace7',
     'Erreurs à éviter avec le filtre à carburant :',
     $np_txt$<p>Un filtre à carburant mal remplacé peut abîmer la pompe à carburant ou les injecteurs, ou provoquer une fuite. Voici les erreurs les plus fréquentes.</p>
<ol>
  <li><strong>Montage du filtre dans le mauvais sens</strong> — un filtre monté à l'envers gêne le passage du carburant → respecter le sens de la flèche inscrite sur le filtre</li>
  <li><strong>Oubli de purger l'air du circuit après remplacement</strong> — l'air dans le circuit rend le démarrage difficile, voire impossible, sur un diesel → purger le circuit par la vis de purge ou la pompe d'amorçage</li>
  <li><strong>Réutilisation des anciens joints</strong> — un joint usé peut fuir → remplacer tous les joints livrés avec le filtre neuf</li>
  <li><strong>Filtre de qualité insuffisante sur un diesel à injection haute pression</strong> — des particules peuvent passer et abîmer les injecteurs et la pompe → choisir un filtre à la référence prévue pour votre moteur</li>
  <li><strong>Serrage excessif des raccords</strong> — un raccord trop serré écrase le joint et peut fuir → serrer selon les indications du constructeur, pas plus</li>
</ol>$np_txt$),
    ('conseil-9-S6-20260301', '9', 'S6', 'e91d06688e177ecaa53618d7bb69813d', '5b721aadacfd5b919f0fad3605c84918',
     'Vérifications après remplacement du filtre à carburant',
     $np_txt$<p>Après le remplacement du filtre à carburant, vérifiez d'abord qu'il n'y a aucune fuite : une fuite de carburant peut provoquer un incendie.</p><ul><li><b>Contrôle d'étanchéité, moteur tournant</b> : démarrez le moteur et inspectez aussitôt les deux raccords du filtre. Aucune goutte ne doit apparaître. En cas de fuite, arrêtez immédiatement le moteur.</li><li><b>Sens de montage</b> : la flèche inscrite sur le filtre doit suivre le sens de circulation du carburant, du réservoir vers le moteur.</li><li><b>Purge d'air sur un moteur diesel</b> : actionnez la pompe d'amorçage, s'il y en a une, jusqu'à sentir une résistance ferme, puis démarrez. Si le moteur ne démarre pas, il peut rester de l'air dans le circuit.</li><li><b>Démarrage et ralenti</b> : le moteur doit démarrer normalement et tourner sans à-coups. Sinon, purgez de nouveau l'air du circuit.</li><li><b>Perte de puissance et à-coups</b> : s'ils continuent avec un filtre neuf, faites contrôler la pompe à carburant et l'injection.</li><li><b>Odeur de carburant</b> : aucune odeur ne doit rester autour du véhicule ni dans l'habitacle. Si une odeur persiste, coupez le moteur et faites inspecter les raccords et les durites.</li><li><b>Raccords rapides</b> : tirez légèrement sur chaque conduite pour vérifier qu'elle est bien verrouillée. Un raccord mal enclenché peut fuir sous pression.</li></ul>$np_txt$),
    ('conseil-9-S_GARAGE-1774724297086', '9', 'S_GARAGE', '56308e15b50febfd0638ed723365ba1d', '1da8ab65b3006179f3b6ce0cef41519e',
     'Quand confier le remplacement du filtre à carburant à un professionnel :',
     $np_txt$<div class="garage-callout"><p><strong>Confiez cette intervention à un professionnel si :</strong></p><br>- une odeur de carburant persiste ou une fuite est visible<br>- vous ne savez pas faire tomber la pression du circuit de carburant<br>- le filtre est intégré à la pompe, dans le réservoir<br>- le moteur ne redémarre pas après la purge d'air</div>$np_txt$),
    ('conseil-9-S7-1771439215563', '9', 'S7', '248214845e1ac61569dba00480cb6656', 'aa7ba3f0c685db82e584fe6b2b160b1e',
     'Pièces à contrôler et à remplacer avec le filtre à carburant :',
     $np_txt$- <b><a href="/pieces/bougie-d-allumage">bougie d'allumage</a></b><br>- <b><a href="/pieces/bougie-de-prechauffage">bougie de préchauffage</a></b><br>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/filtre-d-habitacle">filtre d'habitacle</a></b><br>- <b><a href="/pieces/pompe-a-carburant">pompe à carburant</a></b>$np_txt$),
    ('conseil-9-S8-1771439251944', '9', 'S8', '8e868f93eddedcca27217dab9d974af9', '7ca712bca7159a8156eb487f53415351',
     'Questions fréquentes sur le filtre à carburant :',
     $np_txt$<details><summary><b>Essence ou diesel : même fréquence de remplacement ?</b></summary><p>Pas forcément : l'intervalle dépend du véhicule et du moteur. Suivez celui du constructeur, indiqué dans le carnet d'entretien.</p></details>
<details><summary><b>Comment savoir si mon filtre à carburant est bouché ?</b></summary><p>Les signes possibles sont une perte de puissance à l'accélération, des à-coups ou un démarrage difficile. D'autres pièces de l'injection peuvent donner les mêmes signes.</p></details>
<details><summary><b>Faut-il purger l'air après le remplacement d'un filtre diesel ?</b></summary><p>Oui, il faut amorcer le circuit. S'il y a une pompe d'amorçage, actionnez-la jusqu'à sentir une résistance ferme.</p></details>
<details><summary><b>Filtre à carburant ou injecteurs : comment distinguer ?</b></summary><p>Les signes se ressemblent. Commencez par le filtre s'il est à échéance. Si le problème continue avec un filtre neuf, faites lire les défauts par un professionnel.</p></details>
<details><summary><b>Ma voiture a des à-coups : que vérifier ?</b></summary><p>À l'accélération, un filtre à carburant bouché est une cause possible. Vérifiez la date de son dernier remplacement, puis demandez un diagnostic si les à-coups continuent.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g9) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 262 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g9 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262 AND p.skp_pg_id = 9;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '95fac88c6ab21538ae4338219de10d84' THEN
    RAISE NOTICE 'mandat NP g9 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'bd2d6221bc1830317f90ddf99ffddaa8' THEN
    RAISE EXCEPTION 'mandat NP g9 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'bd2d6221bc1830317f90ddf99ffddaa8' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g9);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g9 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g9 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g9 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g9 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g9)) THEN
    RAISE EXCEPTION 'mandat NP g9 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre à carburant : à-coups, purge diesel et remplacement'::text,
           'meta_description', 'À-coups à l''accélération, démarrage difficile, perte de puissance ? Signes d''un filtre à carburant bouché, quand le changer, démontage et purge du diesel.'::text)
   WHERE p.skp_id = 262 AND p.skp_pg_id = 9
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'bd2d6221bc1830317f90ddf99ffddaa8';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 262) THEN
    RAISE EXCEPTION 'mandat NP g9 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g9$;
