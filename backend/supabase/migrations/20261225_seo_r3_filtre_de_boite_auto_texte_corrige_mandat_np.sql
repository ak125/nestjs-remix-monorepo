-- =============================================================================
-- Migration : filtre de boîte automatique, texte servi de la page conseils R3 corrigé (mandat NP)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 416, 9 lignes ;
--               public.__seo_r3_keyword_plan (skp_seo_brief : meta_title, meta_description),
--               1 ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : couples, températures, volumes, pourcentages et intervalles sans source ;
--    vidange d'huile chaude sans précaution (brûlure ajoutée) ; mots anglais (« sealed ») ;
--    codes et marques cités sans source ; étapes de remontage en double dans le démontage.
--    Étapes gardées : ZF et Ryco. Sources : rapport du mandat NP.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte ;
--    les textes Google par leur md5. Les 9 lignes et les textes Google à l'état d'origine :
--    corrigés. Tous déjà corrigés : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261225_seo_r3_filtre_de_boite_auto_texte_corrige_mandat_np.down.sql, à la main.

DO $np_g416$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g416 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g416 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-416-S1', '416', 'S1', '94cf8e0d0ce6e2d13c5577ef757a77a3', 'f4189e3fde55908808fe4dced6ade8c1',
     'Rôle et fonctionnement : filtre de boîte auto',
     $np_txt$<p>Le filtre de boîte automatique garde propre l'<strong>huile de la boîte de vitesses automatique</strong>, aussi appelée huile ATF. Cette huile lubrifie la boîte et sert aussi à commander le passage des vitesses.</p>
<p>Avec l'usure, l'huile se charge de particules. Le filtre <strong>retient</strong> ces particules pour protéger les pièces internes de la boîte. Une huile sale gêne le passage des vitesses.</p>
<p>Le filtre se trouve le plus souvent dans le carter d'huile, le bac fixé sous la boîte. Selon la boîte, il peut s'agir :</p>
<ul>
<li>D'un <strong>filtre séparé</strong>, remplacé avec son joint</li>
<li>D'un <strong>filtre intégré au carter</strong> : le carter complet se remplace alors avec le filtre</li>
</ul>
<p>Le filtre se remplace en même temps que l'huile de la boîte. Le carnet d'entretien du véhicule indique si cette vidange est prévue, et quand.</p>$np_txt$),
    ('conseil-416-S2', '416', 'S2', '43ec56a9d729a3f409c03c99d5adc5c1', 'b6b6fab5e1c9898e17289122076bc20e',
     'Symptômes d''usure : filtre de boîte auto',
     $np_txt$<p>Une huile de boîte sale ou un filtre encrassé se remarquent surtout au passage des vitesses. Réagissez dès les premiers signes : une boîte automatique coûte cher à réparer. Voici les symptômes à surveiller :</p>
<ul>
<li><strong>Passages de vitesses brutaux ou tardifs :</strong> la boîte change de rapport avec un choc ou avec retard. C'est un signe d'huile sale : faites contrôler la boîte et son huile.</li>
<li><strong>À-coups lors des changements de rapport :</strong> les particules présentes dans l'huile gênent les embrayages internes, qui se ferment brusquement au lieu de se fermer en douceur.</li>
<li><strong>Boîte qui patine :</strong> le moteur monte en régime sans que la voiture accélère autant. Faites contrôler la boîte sans tarder par un professionnel.</li>
<li><strong>Huile avec des morceaux de métal :</strong> la boîte est abîmée. Un simple changement de filtre ne suffit pas : faites-la contrôler par un spécialiste. Selon ZF, une odeur de brûlé est aussi un signe de boîte abîmée.</li>
<li><strong>Voyant ou message d'alerte de la boîte :</strong> arrêtez-vous dès que possible en lieu sûr et suivez la notice du véhicule. Continuer à rouler peut abîmer la boîte.</li>
</ul>$np_txt$),
    ('conseil-416-S3', '416', 'S3', '0139abf21d577cbd2359731b4cf9613c', '0197e8efc333a2e327158e86fb75cf36',
     'Comment bien choisir : filtre de boîte auto',
     $np_txt$<p>Chaque filtre de boîte automatique est prévu pour un type de boîte précis. Voici les points à vérifier avant de commander :</p>
<ul>
<li><strong>Marque et modèle du véhicule :</strong> c'est le premier critère. Une même motorisation peut exister avec plusieurs boîtes automatiques, donc avec des filtres différents.</li>
<li><strong>Année et code de la boîte :</strong> le code de la boîte figure sur la boîte elle-même ou dans la documentation technique. Il permet de trouver le bon filtre.</li>
<li><strong>Type de filtre :</strong> filtre séparé ou intégré au carter : reprenez le type prévu par le constructeur.</li>
<li><strong>Joint de carter :</strong> il se remplace en même temps que le filtre. Vérifiez qu'il est fourni, ou commandez-le avec le filtre.</li>
<li><strong>Huile de boîte :</strong> prenez uniquement l'huile demandée par le constructeur pour cette boîte.</li>
<li><strong>Boîtes sans filtre accessible :</strong> sur certaines boîtes, le filtre ne se remplace pas de l'extérieur. Vérifiez ce point dans la documentation technique avant de commander.</li>
</ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-de-boite-auto">guide d'achat filtre de boîte auto</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('conseil-416-S4_DEPOSE', '416', 'S4_DEPOSE', '03a1d37f8befb8e193a82b1d379839e0', 'b57895358fb11d6952cf839eb84e1498',
     'Démontage du filtre de boîte automatique',
     $np_txt$<p>Le remplacement du filtre de boîte automatique est une opération délicate, à confier de préférence à un professionnel. Une erreur de niveau d'huile ou un joint de carter mal posé peut provoquer une panne grave de la boîte. Voici la procédure générale :</p>
<ol>
<li><strong>Vérifier la documentation technique :</strong> assurez-vous que la boîte a un filtre accessible et une vidange prévue par le constructeur. Certaines boîtes demandent un outillage spécial. Selon ZF, seul un spécialiste formé à la haute tension peut travailler sur un véhicule hybride.</li>
<li><strong>Préparer le matériel :</strong> un bac de vidange assez grand, un filtre neuf, un joint de carter neuf et l'huile exacte demandée par le constructeur.</li>
<li><strong>Tiédir l'huile, sans la laisser devenir chaude :</strong> laissez tourner le moteur au ralenti quelques minutes, jamais dans un local fermé car les gaz d'échappement sont toxiques, puis coupez-le. L'huile tiède s'écoule mieux. <strong>Attention, l'huile chaude brûle la peau :</strong> si elle est trop chaude, attendez qu'elle refroidisse.</li>
<li><strong>Lever et caler le véhicule :</strong> travaillez sur un sol plat, le véhicule posé sur des chandelles ou sur un pont. Ne vous glissez jamais sous un véhicule tenu seulement par un cric.</li>
<li><strong>Vidanger l'huile :</strong> placez le bac sous la boîte et retirez le bouchon de vidange du carter, s'il y en a un. Laissez couler l'huile.</li>
<li><strong>Démonter le carter :</strong> desserrez les vis dans l'ordre indiqué par le constructeur, pour ne pas déformer le carter. Gardez le bac dessous : il reste de l'huile.</li>
<li><strong>Regarder l'huile et le fond du carter :</strong> des morceaux de métal montrent que la boîte est abîmée. Dans ce cas, faites-la contrôler avant d'aller plus loin.</li>
<li><strong>Retirer l'ancien filtre et son joint :</strong> dévissez ou déclipsez le filtre, selon sa fixation. Gardez le bac dessous : le filtre contient encore de l'huile.</li>
</ol>$np_txt$),
    ('conseil-416-S4_REPOSE', '416', 'S4_REPOSE', '2f805d9f53eac2e7dfdf0759f78a8c50', 'a17f8d195a48515a47c1d7364bcc83bb',
     'Remontage du filtre de boîte automatique',
     $np_txt$<p>Au remontage, deux points comptent surtout : l'étanchéité du carter et le remplissage d'huile. Suivez la procédure du constructeur pour les couples de serrage et le niveau.</p>
<ol>
<li><strong>Nettoyer le carter et les aimants :</strong> essuyez le fond du carter, les aimants et les surfaces d'appui du joint avec un chiffon propre. Remettez les aimants à leur place.</li>
<li><strong>Monter le filtre neuf avec son joint neuf :</strong> vérifiez qu'il est bien en place et que le joint n'est pas pincé.</li>
<li><strong>Poser un joint de carter neuf :</strong> ne réutilisez jamais l'ancien joint, même s'il semble intact. Si le constructeur prévoit une pâte à joint, respectez le type et la quantité demandés.</li>
<li><strong>Remettre le carter en place :</strong> mettez d'abord toutes les vis à la main. Serrez-les ensuite en partant du centre, au couple et dans l'ordre demandés par le constructeur. N'utilisez jamais de clé à choc sur ces vis.</li>
<li><strong>Remettre le bouchon de vidange :</strong> montez un joint neuf et serrez au couple demandé par le constructeur.</li>
<li><strong>Remplir avec l'huile demandée :</strong> remplissez la boîte avant de démarrer. Selon ZF, ne faites jamais tourner le moteur sans huile dans la boîte. Ne mélangez jamais deux huiles de boîte différentes.</li>
<li><strong>Faire circuler l'huile et régler le niveau :</strong> moteur au ralenti, passez les rapports l'un après l'autre. Contrôlez ensuite le niveau selon la procédure du constructeur : trop ou pas assez d'huile abîme la boîte.</li>
<li><strong>Chercher les fuites :</strong> contrôlez le tour du carter et le bouchon moteur en marche, puis de nouveau après un premier trajet.</li>
</ol>$np_txt$),
    ('conseil-416-S5', '416', 'S5', '1c215e3d5c34c3a769d230092baa7e53', '578f2aecc08a3a00526d8e36faae4723',
     'Erreurs courantes : filtre de boîte auto',
     $np_txt$<p>La vidange d'une boîte automatique avec remplacement du filtre demande de la rigueur. Voici les erreurs à éviter :</p>
<ul>
<li><strong>Mélanger des huiles de boîte différentes :</strong> chaque boîte est prévue pour une huile précise. Utilisez seulement celle demandée par le constructeur.</li>
<li><strong>Garder l'ancien joint de carter :</strong> il risque de fuir. Une fuite fait baisser le niveau d'huile et peut détruire la boîte.</li>
<li><strong>Se tromper sur le niveau d'huile :</strong> trop ou pas assez d'huile peut abîmer la boîte. Le niveau se contrôle à la température demandée par le constructeur.</li>
<li><strong>Vidanger une huile trop chaude :</strong> elle brûle la peau. Attendez qu'elle soit tiède.</li>
<li><strong>Vidanger une boîte sans procédure adaptée :</strong> certaines boîtes demandent un outillage de remplissage particulier. Sans lui, le niveau risque d'être faux et la boîte peut casser.</li>
<li><strong>Changer le filtre sans chercher la cause :</strong> si l'huile contient des morceaux de métal, la boîte est déjà abîmée : faites-la contrôler.</li>
</ul>$np_txt$),
    ('conseil-416-S6', '416', 'S6', 'a0f0e49ebfc14b2fd0c995cfc076f120', '22fecfef4f2c8147d345a1491a2a3776',
     'Vérifications après remplacement : filtre de boîte auto',
     $np_txt$<p>Après le remplacement du filtre et de l'huile de boîte, contrôlez ces points avant de reprendre la route normalement :</p>
<ul>
<li><strong>Niveau d'huile :</strong> contrôlez-le à la température et selon la méthode demandées par le constructeur. Complétez s'il en manque, laissez couler le surplus.</li>
<li><strong>Fuites :</strong> moteur en marche, regardez le tour du carter et le bouchon de vidange. Toute fuite, même légère, doit être réparée tout de suite.</li>
<li><strong>Passage des vitesses sur route :</strong> tous les rapports doivent passer en douceur. Si des chocs persistent, faites contrôler le niveau d'huile et la boîte.</li>
<li><strong>Voyants et messages d'alerte :</strong> si un voyant de la boîte s'allume, faites lire les codes défaut par un professionnel.</li>
<li><strong>Contrôle après quelques trajets :</strong> regardez de nouveau sous la boîte pour confirmer l'absence de fuite.</li>
</ul>$np_txt$),
    ('conseil-416-S7', '416', 'S7', '10109ea2069c705da423c2cab0bdfe1d', '6886de3b03877e1180949dd286e69b76',
     'Pièces associées : filtre de boîte automatique',
     $np_txt$<p>Ces pièces se contrôlent ou se remplacent en même temps que le filtre de boîte automatique :</p>
<ul>
<li><strong><a href="/pieces/boite-automatique">Boîte automatique</a></strong> — si le fond du carter contient des morceaux de métal, changer le filtre ne suffit pas : faites contrôler la boîte par un spécialiste.</li>
<li><strong><a href="/pieces/huile-bva">Huile de boîte automatique (ATF)</a></strong> — elle se remplace avec le filtre. Utilisez uniquement l'huile demandée par le constructeur, sans mélange.</li>
<li><strong>Joint de carter de boîte automatique</strong> — il se remplace à chaque démontage du carter. Prévoyez-le dans la commande.</li>
<li><strong>Radiateur d'huile de boîte automatique</strong> — il refroidit l'huile de la boîte. Faites contrôler le circuit de refroidissement lors de la vidange.</li>
</ul>$np_txt$),
    ('conseil-416-S8', '416', 'S8', '9afde0419c8a167c1fffaed33c05224e', '9633129697024122d4cc7e9d0eeef114',
     'Questions fréquentes : filtre de boîte auto',
     $np_txt$<h3>Tous les combien faut-il changer le filtre de boîte automatique ?</h3>
<p>En même temps que l'huile de la boîte. Le carnet d'entretien du véhicule indique si cette vidange est prévue, et quand.</p>
<h3>Peut-on changer le filtre de boîte auto soi-même ?</h3>
<p>Cette opération est déconseillée aux débutants. Le remplissage et le contrôle du niveau d'huile sont délicats, et une erreur peut abîmer la boîte. Il est préférable de la confier à un professionnel.</p>
<h3>Quelle huile utiliser lors du remplacement du filtre ?</h3>
<p>Uniquement l'huile demandée par le constructeur pour cette boîte. Elle est indiquée dans la documentation du véhicule. N'utilisez pas d'huile « universelle ».</p>
<h3>Quelles erreurs éviter lors de cette opération ?</h3>
<p>Ne mélangez pas deux huiles de boîte différentes. Remplacez toujours le joint de carter avec le filtre. Respectez le couple de serrage des vis, pour ne pas déformer le carter ni créer de fuite. Laissez refroidir une huile trop chaude avant la vidange.</p>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g416) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 159 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g416 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159 AND p.skp_pg_id = 416;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'db3ab1f0129e14d2cc7edb161aaaabc7' THEN
    RAISE NOTICE 'mandat NP g416 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '33ffc60efee4beb452fbfecc846a9f36' THEN
    RAISE EXCEPTION 'mandat NP g416 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '33ffc60efee4beb452fbfecc846a9f36' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g416);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g416 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g416 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g416 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g416 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g416)) THEN
    RAISE EXCEPTION 'mandat NP g416 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, le reste identique.
  SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}' INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Filtre boîte auto : quand changer ? Signes et vidange'::text,
           'meta_description', 'Vitesses qui passent avec des à-coups ou du retard ? Quand changer le filtre de boîte automatique, comment choisir la bonne pièce et les erreurs à éviter.'::text)
   WHERE p.skp_id = 159 AND p.skp_pg_id = 416
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '33ffc60efee4beb452fbfecc846a9f36';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT to_jsonb(p) #- '{skp_seo_brief,meta_title}' #- '{skp_seo_brief,meta_description}'
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 159) THEN
    RAISE EXCEPTION 'mandat NP g416 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$np_g416$;
