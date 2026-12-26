-- =============================================================================
-- Migration : lève-vitre, page conseils R3, « Pièces à contrôler » et « Erreurs à éviter » (mandat OB)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), 2 lignes : gamme 1561, S7
--    et S5. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : la partie « Pièces à contrôler » contenait un tableau d'erreurs, avec un prix.
-- TEXTE : S7 devient une vraie liste de pièces, tirée du tableau ; S5 reçoit les six erreurs
--    du tableau qu'elle n'avait pas. Aucune précaution n'est perdue.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son titre et de
--    son texte. Les 2 lignes à l'état d'origine : corrigées. Toutes déjà corrigées : rien à
--    faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : indépendante des deux autres migrations du mandat OB. Aucune ligne n'est ajoutée ni
--    supprimée.
-- RETOUR : 20261226_seo_r3_pieces_a_controler_leve_vitre_mandat_ob.down.sql, à la main.

DO $ob_leve_vitre$
DECLARE
  v_total  constant integer := 2;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_leve_vitre (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_leve_vitre (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-1561-S7-1771439221479', '1561', 'S7', '89e07d051ff1ec8de81991399004f125', '205d142fc8e0eaf0f60796b4cf40c8d3',
     'Pièces à contrôler avec le lève-vitre',
     $ob_txt$<p>Une vitre bloquée ne vient pas toujours du lève-vitre. Contrôlez ces pièces avant de commander, puis pendant le remontage.</p>
<ul>
<li><strong><span data-gamme-link="unresolved">Fusible</span></strong> : Testez-le en premier : s'il est seul en cause, le lève-vitre n'est pas à changer.</li>
<li><strong><span data-gamme-link="unresolved">Interrupteur</span></strong> : Testez-le avant de commander : lui aussi peut être la seule pièce en panne.</li>
<li><strong><span data-gamme-link="unresolved">Moteur</span></strong> : Testez-le séparément. Si vous l'entendez tourner sans que la vitre bouge, un câble est peut-être cassé : le moteur n'est pas forcément en panne.</li>
<li><strong><span data-gamme-link="unresolved">Joints de vitre</span></strong> : Remplacez-les s'ils sont collés, fissurés ou décollés. Sinon, l'eau entre dans la porte et abîme le moteur et les connecteurs.</li>
<li><strong><span data-gamme-link="unresolved">Glissières et curseurs</span></strong> : Nettoyez les glissières et mettez une graisse compatible avec le caoutchouc. Remplacez les pièces déformées ou rouillées : elles font forcer le lève-vitre neuf.</li>
</ul>$ob_txt$),
    ('conseil-1561-S5', '1561', 'S5', 'a21d0f8a81edc223fb023a6984fe2106', 'd06dba8574732d3bc48142793f52415b',
     'Erreurs à éviter avec le lève-vitre',
     $ob_txt$<p>Le lève-vitre électrique est une pièce mécanique et électronique dont le mauvais remplacement peut bloquer définitivement la vitre ou endommager le vitrage.</p>
<ol>
  <li><strong>Vitre non maintenue pendant le démontage</strong> — elle peut tomber dans la porte, se casser ou vous blesser → la placer en position haute et la bloquer avec du ruban adhésif large collé sur le montant de la porte, avant de démonter le mécanisme</li>
  <li><strong>Montage d'un lève-vitre de mauvaise portière (avant/arrière, gauche/droite)</strong> — les mécanismes ne sont pas interchangeables entre portières → vérifier impérativement la position exacte (AV gauche, AR droite, etc.) avant la commande</li>
  <li><strong>Oubli d'initialiser le lève-vitre électronique après remplacement</strong> — certains véhicules nécessitent une procédure d'apprentissage de fin de course → suivre la procédure de la notice du constructeur ; sans elle, l'anti-pincement peut bloquer la vitre</li>
  <li><strong>Vitre non solidarisée correctement sur le mécanisme</strong> — une vitre qui se désolidarise du lève-vitre tombe dans la portière → s'assurer que les clips ou la colle de fixation de vitre ne sont ni cassés ni décollés</li>
  <li><strong>Mauvais couple sur les boulons de fixation du mécanisme dans la portière</strong> — un mécanisme mal fixé vibre et fait du bruit → se référer aux valeurs constructeur pour les vis de fixation</li>
  <li><strong>Réutilisation du moteur électrique usagé sur un mécanisme neuf</strong> — un moteur en fin de vie va rapidement forcer sur le nouveau mécanisme → remplacer moteur et mécanisme ensemble si le moteur est d'usure douteuse</li>
  <li><strong>Commande du mécanisme sans test préalable</strong> — le fusible ou l'interrupteur peut être seul en cause → tester séparément le fusible, l'interrupteur et le moteur avant de commander</li>
  <li><strong>Confusion entre lève-vitre électrique et lève-vitre à manivelle</strong> — le montage est impossible, car les supports et les fixations sont différents → vérifier le type d'origine sur le véhicule avant la commande</li>
  <li><strong>Garniture de porte arrachée en force</strong> — les clips cassent, la garniture claque en roulant et l'air passe → repérer chaque clip, utiliser un outil à clips et ne jamais tirer brutalement sur le panneau</li>
  <li><strong>Joints de vitre oubliés</strong> — l'eau entre dans la porte et abîme le moteur et les connecteurs, et le vent fait du bruit en roulant → les contrôler pendant le remplacement et changer ceux qui sont collés, fissurés ou décollés</li>
  <li><strong>Curseurs et glissières usés remontés sans contrôle</strong> — le mécanisme neuf force, grince et s'use plus vite → nettoyer les glissières, mettre une graisse compatible avec le caoutchouc et remplacer les pièces déformées ou rouillées</li>
</ol>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_leve_vitre) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_leve_vitre t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB leve_vitre : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_leve_vitre);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_leve_vitre t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_leve_vitre t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_leve_vitre)) THEN
    RAISE EXCEPTION 'mandat OB leve_vitre : une autre colonne a changé';
  END IF;
END
$ob_leve_vitre$;
