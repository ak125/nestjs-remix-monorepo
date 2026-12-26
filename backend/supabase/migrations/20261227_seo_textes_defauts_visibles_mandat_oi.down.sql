-- =============================================================================
-- Migration : RETOUR du mandat OI, lot 2 : remettre les textes d'avant
-- =============================================================================
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), 26 lignes ; public.__seo_gamme (sg_content), 12.
--    Aucun DDL, aucun DELETE. À lancer à la main.
-- GARDE : mêmes empreintes que l'aller, dans l'autre sens. Tout autre texte : erreur, rien n'est écrit.
-- ACCENTS : le déclencheur de la table écrit « effectué » (2126), « endommagé » (3927) et
--    « échappement » (1543) dans l'ancien texte. Les deux formes sont acceptées.

DO $oi_forme_retour$
DECLARE
  v_total  constant integer := 38;
  v_lignes integer;
  v_avant  integer;
  v_apres  integer;
  v_reste  jsonb;
  p        record;
BEGIN
  -- Empreintes : md5 du texte seul. Plusieurs valeurs quand le déclencheur d'accents réécrit un mot,
  -- ou quand la migration du mandat OC a déjà changé la ligne.
  CREATE TEMP TABLE oi_forme_retour (pg_id text, partie text, md5_avant text[], md5_apres text[], texte text, PRIMARY KEY (pg_id, partie)) ON COMMIT DROP;
  INSERT INTO oi_forme_retour (pg_id, partie, md5_avant, md5_apres) VALUES
    ('412', 'S3', ARRAY['2f78affe817a31c5cb9f7af8a572d875', '4b3ba3f615e16369919f12d360bbdea2'], ARRAY['a504f1b511ddfaa94e1b8683bd3906f8', 'da613794ca881dc21775685cdd8e49a8']),
    ('73', 'S3', ARRAY['047d18c452894e5aea1aa81d9a12c1c0'], ARRAY['d2898843d22df543622bdf2e2ff4a972']),
    ('1115', 'S3', ARRAY['b793ab1f3477796b23dcc013910de41f'], ARRAY['486c7c4320ce5da207ad88b9a04cc8ca']),
    ('655', 'S8', ARRAY['45f2831f2bc5dd495b7257d99595bfa9'], ARRAY['98d2da27a9cbe2fc04b82a1bb2ae1427']),
    ('1145', 'S3', ARRAY['add72013f3fc62499f675ac6b27c6d2f'], ARRAY['bdf1ae5c4b0396e48fbc16b442e320bf']),
    ('130', 'S3', ARRAY['919e34b0d3f59437f2057c9807de0a7e'], ARRAY['fa3d9e002c90e3d403912ac5f3a7c335']),
    ('1361', 'S5', ARRAY['4233ca488bef3ae8a2ed82add92ff853'], ARRAY['c0732ddb7b405920ceac580d8923af51']),
    ('1367', 'S3', ARRAY['f2e927e8b0fabcdd6cb4599917ba7c03'], ARRAY['5bec6ddbdc082b341a2592a8ed84eb2f']),
    ('1367', 'S5', ARRAY['6c1934cd19d83141fff7384c258edb3d'], ARRAY['be6f534495bd87d215cc54e72ae6fd86']),
    ('1367', 'S8', ARRAY['0d261f503f14ae06a354381343fc6430'], ARRAY['a3f15a36ed62a2bde87589474336e496']),
    ('1431', 'S3', ARRAY['7e61ec365ab30782a420d68e73298fb5'], ARRAY['15b3f2cd6649be6f474b57752b5a39b7']),
    ('1431', 'S5', ARRAY['e6dfb47ce4807cff0c2c995707665656'], ARRAY['d19ce1d28e9b9dddf4b77c2752829b24']),
    ('146', 'S8', ARRAY['714967c84762aa38a1d6f3ce29f8e573'], ARRAY['e2805b94eb570dc42f90a1c60971b365']),
    ('1543', 'S1', ARRAY['bc70f84aac1d46e92d02e3843c95a71d', '6c4fe29143b332bf323b1b6b70e39cff'], ARRAY['8fab0e0490593d10584bdb755170dad0', 'dca1cdcd6798c311360cdd9a2fd0c5fd']),
    ('2126', 'S2', ARRAY['286fbb7a21c34b623b069fd7a6ef9570'], ARRAY['b6e0e0184d44c58f982674e47e847846', 'cd7c7215640293ec43b29a029c49db64']),
    ('290', 'S5', ARRAY['1b098c8b0cc8c466946e2913b25e27c1'], ARRAY['b05f43124984adcac2994dbf94408b58']),
    ('318', 'S6', ARRAY['925e09fe52e5f313ac90ae5b5841c8e9'], ARRAY['3dcf22f67a250fcdb7e963c909e15fdd']),
    ('321', 'S6', ARRAY['3f62d3b44e38c0b1bb4a20c0e21ccebf'], ARRAY['af5616436011f399445d1a1200fb09cf']),
    ('3927', 'S1', ARRAY['bb7217d55244f0bb5149224ed0378b77'], ARRAY['3f1b1e38dfb4dd64afbb8fcf7b8d86c3', 'd3e7080c3f2a82b00e946643ba5dbe39']),
    ('40', 'S6', ARRAY['3a40574a4d5bf1c6aeb98c643ed1b8e6'], ARRAY['c2f34f5bc87242a94b211b007fcc5a37']),
    ('415', 'S3', ARRAY['1963247a040b2c7f9f74af90fac5c918', '981ebe4b12f4fb0c3fe532da80622dd6'], ARRAY['d3fa0dff204a68b270d792e7be29b764', '246a59e6e5b05db57bc4e7e0e1ac3989']),
    ('429', 'S5', ARRAY['b6b8536a37b70c9e51a6d8d653dd8c5a'], ARRAY['6a2f6dc5dbbdc28e63407f6007b052e4']),
    ('455', 'S6', ARRAY['10a6df92460ca54a700992f042708383'], ARRAY['0243533b181e59749d737b8a2af661c5']),
    ('794', 'S3', ARRAY['d24f8061fb43307237b4173b74560d5e'], ARRAY['1cbaf954f8b69fd18b61eef2b6d9e9a8']),
    ('806', 'S6', ARRAY['999be2c3588c4fe10f19884f6e1dd7f7'], ARRAY['587ee9b1d50257997f37f2023b8a7238']),
    ('833', 'S3', ARRAY['b13806fd5d1eece050ce3a9b23e353d3'], ARRAY['2afd0167813538322bf2c28bc0cbce59']),
    ('1561', 'R1', ARRAY['06189cf83bb2275ca260cde324d91d97'], ARRAY['8cb91599248371904f6e58f743c0f60c']),
    ('2066', 'R1', ARRAY['d4345029d781c86dbc5fdbf83d407a9b'], ARRAY['9fa13f7b09357dcb0b2633b2fbdfcfca']),
    ('2234', 'R1', ARRAY['2ec3829edd1c3998b00df8a3bbd0819e'], ARRAY['891bb4e1946f0b9102884ac1bccb61dd']),
    ('2462', 'R1', ARRAY['5ce4a9c5ab55fe9e130bc3c0aa71e72a'], ARRAY['eed04f078f3717c273a45c1ef365c43c']),
    ('2669', 'R1', ARRAY['991adf6abf661d134151e39b98379936'], ARRAY['e626722154f4bfaa941dbbb972389ea1']),
    ('3213', 'R1', ARRAY['3e8a793cb4519412fb43b74140c5a636'], ARRAY['4a279eaf54454a3516f590f79fc8cf5e']),
    ('3859', 'R1', ARRAY['24f6cabb0954d65e21b0b6f8d59f5711'], ARRAY['4cf3c47f0e8b4cb9edc542c8b76da3ed']),
    ('3874', 'R1', ARRAY['2249c0954923e1712b75e055539cfd5c'], ARRAY['64638681f5ea4643d8fe3708840c2bd1']),
    ('3902', 'R1', ARRAY['2f279c5da5803a35e8a796ee6f9d20bc'], ARRAY['81817c6113149baadb28986f6b0dad8b']),
    ('3918', 'R1', ARRAY['be1d6d1344fc1332c237557366c62bfa'], ARRAY['afd91fa6d92842d9cf8994ddc81d0103']),
    ('3922', 'R1', ARRAY['77651484d25ab8972d5a6594bf14fa26'], ARRAY['6deca8d0823d7c79f340c076fc327102']),
    ('3927', 'R1', ARRAY['0d987dd85b2457202e39038520644349'], ARRAY['b28f2756287d95ee5795c72091015048']);

  -- Passages remplacés, chacun présent une seule fois dans sa ligne. Deux formes quand le
  -- déclencheur d'accents peut avoir réécrit l'ancien passage.
  CREATE TEMP TABLE oi_forme_retour_p (pg_id text, partie text, rang integer, ancien text[], nouveau text, PRIMARY KEY (pg_id, partie, rang)) ON COMMIT DROP;
  INSERT INTO oi_forme_retour_p (pg_id, partie, rang, ancien, nouveau) VALUES
    ('412', 'S3', 1,
     ARRAY['vs adaptable :'],
     'vs aftermarket :'),
    ('73', 'S3', 1,
     ARRAY['Un répartiteur adaptable'],
     'Un répartiteur aftermarket'),
    ('1115', 'S3', 1,
     ARRAY['Un équivalent adaptable'],
     'Un équivalent aftermarket'),
    ('655', 'S8', 1,
     ARRAY['circuit des pièces adaptables à'],
     'circuit aftermarket à'),
    ('1145', 'S3', 1,
     ARRAY['Une vanne adaptable'],
     'Une vanne aftermarket'),
    ('130', 'S3', 1,
     ARRAY['OE ou adaptable'],
     'OE ou aftermarket'),
    ('1361', 'S5', 1,
     ARRAY['tarif de pièce adaptable'],
     'tarif aftermarket'),
    ('1367', 'S3', 1,
     ARRAY['Une pièce adaptable'],
     'Une pièce aftermarket'),
    ('1367', 'S5', 1,
     ARRAY['un neiman adaptable'],
     'un neiman aftermarket'),
    ('1367', 'S8', 1,
     ARRAY['Un neiman adaptable'],
     'Un neiman aftermarket'),
    ('1367', 'S8', 2,
     ARRAY['ou équivalent adaptable'],
     'ou équivalent aftermarket'),
    ('1431', 'S3', 1,
     ARRAY['accepte un ballast adaptable certifié'],
     'accepte un aftermarket certifié'),
    ('1431', 'S3', 2,
     ARRAY['Un ballast adaptable'],
     'Un ballast aftermarket'),
    ('1431', 'S5', 1,
     ARRAY['ballasts adaptables'],
     'ballasts aftermarket'),
    ('1431', 'S5', 2,
     ARRAY['un ballast adaptable'],
     'un ballast aftermarket'),
    ('146', 'S8', 1,
     ARRAY['alternatives adaptables'],
     'alternatives aftermarket'),
    ('1543', 'S1', 1,
     ARRAY['d''échappement</a>.</p>'],
     'd''''échappement</a>.</p>'),
    ('1543', 'S1', 2,
     ARRAY['collecteur d''échappement est'],
     'collecteur d''''échappement est'),
    ('1543', 'S1', 3,
     ARRAY['l''efficacité'],
     'l''''efficacité'),
    ('1543', 'S1', 4,
     ARRAY['d''échappement.</li>' || chr(10) || '<li><strong>Rassembler'],
     'd''''échappement.</li>' || chr(10) || '<li><strong>Rassembler'),
    ('1543', 'S1', 5,
     ARRAY['gaz d''un cylindre'],
     'gaz d''''un cylindre'),
    ('1543', 'S1', 6,
     ARRAY['l''évacuation'],
     'l''''évacuation'),
    ('1543', 'S1', 7,
     ARRAY['d''échappement,'],
     'd''''échappement,'),
    ('1543', 'S1', 8,
     ARRAY['système d''échappement aval.'],
     'système d''''échappement aval.'),
    ('1543', 'S1', 9,
     ARRAY['gaz d''échappement sortant'],
     'gaz d''''échappement sortant'),
    ('1543', 'S1', 10,
     ARRAY['d''échappement</strong>'],
     'd''''échappement</strong>'),
    ('2126', 'S2', 1,
     ARRAY['d''information.</li>' || chr(10) || '<li><strong>Clignotement'],
     'd''''information.</li>' || chr(10) || '<li><strong>Clignotement'),
    ('2126', 'S2', 2,
     ARRAY['défaillance d''un feu'],
     'défaillance d''''un feu'),
    ('2126', 'S2', 3,
     ARRAY['d''alerte'],
     'd''''alerte'),
    ('2126', 'S2', 4,
     ARRAY['l''ampoule'],
     'l''''ampoule'),
    ('2126', 'S2', 5,
     ARRAY['d''incriminer'],
     'd''''incriminer'),
    ('2126', 'S2', 6,
     ARRAY['d''abord'],
     'd''''abord'),
    ('2126', 'S2', 7,
     ARRAY['éteint d''un côté</strong>'],
     'éteint d''''un côté</strong>'),
    ('2126', 'S2', 8,
     ARRAY['se fait à la détection'],
     's''''effectue à la détection'),
    ('2126', 'S2', 9,
     ARRAY['l''<strong>ampoule'],
     'l''''<strong>ampoule'),
    ('290', 'S5', 1,
     ARRAY['LED adaptables'],
     'LED aftermarket'),
    ('318', 'S6', 1,
     ARRAY['extérieure indique'],
     'extérieure (symptôme RAG confirmé) indique'),
    ('318', 'S6', 2,
     ARRAY['refroidissement.</li>' || chr(10) || '<li><strong>Contrôle'],
     'refroidissement (symptôme RAG critique).</li>' || chr(10) || '<li><strong>Contrôle'),
    ('321', 'S6', 1,
     ARRAY['avant remplacement, vérifier'],
     'avant remplacement (seuil RAG), vérifier'),
    ('321', 'S6', 2,
     ARRAY['bougies,'],
     'bougies (symptôme RAG confirmé),'),
    ('3927', 'S1', 1,
     ARRAY['d''admission</b>,'],
     'd''''admission</b>,'),
    ('3927', 'S1', 2,
     ARRAY['un filtre colmaté abîme le'],
     'un filtre colmaté endommage le'),
    ('3927', 'S1', 3,
     ARRAY['l''information'],
     'l''''information'),
    ('3927', 'S1', 4,
     ARRAY['massique d''air entrant'],
     'massique d''''air entrant'),
    ('3927', 'S1', 5,
     ARRAY['débitmètre d''air (capteur'],
     'débitmètre d''''air (capteur'),
    ('40', 'S6', 1,
     ARRAY['fuit.'],
     'fuit (symptôme RAG prioritaire).'),
    ('40', 'S6', 2,
     ARRAY['et culasse. Arrêter'],
     'et culasse (symptôme RAG confirmé). Arrêter'),
    ('415', 'S3', 1,
     ARRAY['réconditionné ou adaptable'],
     'réconditionné ou aftermarket'),
    ('429', 'S5', 1,
     ARRAY['Un catalyseur adaptable'],
     'Un catalyseur aftermarket'),
    ('455', 'S6', 1,
     ARRAY['joint.</li>' || chr(10) || '</ul>'],
     'joint (symptôme RAG de référence).</li>' || chr(10) || '</ul>'),
    ('794', 'S3', 1,
     ARRAY['pompes adaptables'],
     'pompes aftermarket'),
    ('806', 'S6', 1,
     ARRAY['voyant.</li>' || chr(10) || '<li><strong>Vérification'],
     'voyant (symptôme RAG confirmé).</li>' || chr(10) || '<li><strong>Vérification'),
    ('806', 'S6', 2,
     ARRAY['batterie.</li>' || chr(10) || '<li><strong>Test'],
     'batterie (confirmé symptôme RAG).</li>' || chr(10) || '<li><strong>Test'),
    ('833', 'S3', 1,
     ARRAY['fabricant de pièces adaptables'],
     'fabricant aftermarket'),
    ('833', 'S3', 2,
     ARRAY['Une équivalence en pièce adaptable'],
     'Une équivalence aftermarket'),
    ('1561', 'R1', 1,
     ARRAY['s''use'],
     's''''use'),
    ('2066', 'R1', 1,
     ARRAY['c''est'],
     'c''''est'),
    ('2234', 'R1', 1,
     ARRAY['l''ancien'],
     'l''''ancien'),
    ('2234', 'R1', 2,
     ARRAY['durites d''huile aller/retour.'],
     'durites d''''huile aller/retour.'),
    ('2234', 'R1', 3,
     ARRAY['l''huile.'],
     'l''''huile.'),
    ('2234', 'R1', 4,
     ARRAY['consommation d''huile excessive'],
     'consommation d''''huile excessive'),
    ('2234', 'R1', 5,
     ARRAY['d''alerte'],
     'd''''alerte'),
    ('2234', 'R1', 6,
     ARRAY['d''échappement,'],
     'd''''échappement,'),
    ('2234', 'R1', 7,
     ARRAY['d''admission'],
     'd''''admission'),
    ('2234', 'R1', 8,
     ARRAY['l''air'],
     'l''''air'),
    ('2462', 'R1', 1,
     ARRAY['l''écrou'],
     'l''''écrou'),
    ('2462', 'R1', 2,
     ARRAY['d''âne,'],
     'd''''âne,'),
    ('2462', 'R1', 3,
     ARRAY['c''est'],
     'c''''est'),
    ('2669', 'R1', 1,
     ARRAY['l''extraction.'],
     'l''''extraction.'),
    ('2669', 'R1', 2,
     ARRAY['filtre d''habitacle en'],
     'filtre d''''habitacle en'),
    ('2669', 'R1', 3,
     ARRAY['d''écureuil'],
     'd''''écureuil'),
    ('2669', 'R1', 4,
     ARRAY['l''évaporateur'],
     'l''''évaporateur'),
    ('2669', 'R1', 5,
     ARRAY['l''air'],
     'l''''air'),
    ('2669', 'R1', 6,
     ARRAY['d''habitacle)'],
     'd''''habitacle)'),
    ('2669', 'R1', 7,
     ARRAY['pulseur d''air (ventilateur'],
     'pulseur d''''air (ventilateur'),
    ('2669', 'R1', 8,
     ARRAY['<h2>Pulseur d''air :'],
     '<h2>Pulseur d''''air :'),
    ('3213', 'R1', 1,
     ARRAY['C''est'],
     'C''''est'),
    ('3213', 'R1', 2,
     ARRAY['d''accessoire.'],
     'd''''accessoire.'),
    ('3859', 'R1', 1,
     ARRAY['l''état'],
     'l''''état'),
    ('3874', 'R1', 1,
     ARRAY['l''huile.'],
     'l''''huile.'),
    ('3874', 'R1', 2,
     ARRAY['l''arbre.'],
     'l''''arbre.'),
    ('3874', 'R1', 3,
     ARRAY['odeur d''huile brûlée.</p>' || chr(10) || '<h2>Erreurs'],
     'odeur d''''huile brûlée.</p>' || chr(10) || '<h2>Erreurs'),
    ('3874', 'R1', 4,
     ARRAY['d''huile,'],
     'd''''huile,'),
    ('3874', 'R1', 5,
     ARRAY['d''embrayage</strong>'],
     'd''''embrayage</strong>'),
    ('3874', 'R1', 6,
     ARRAY['d''oeuvre'],
     'd''''oeuvre'),
    ('3874', 'R1', 7,
     ARRAY['empêchent l''huile de'],
     'empêchent l''''huile de'),
    ('3874', 'R1', 8,
     ARRAY['bagues d''étanchéité (joints'],
     'bagues d''''étanchéité (joints'),
    ('3874', 'R1', 9,
     ARRAY['<h2>Bagues d''étanchéité moteur'],
     '<h2>Bagues d''''étanchéité moteur'),
    ('3902', 'R1', 1,
     ARRAY['d''allumage,'],
     'd''''allumage,'),
    ('3902', 'R1', 2,
     ARRAY['l''unité.</p>' || chr(10) || '<h2>Quand'],
     'l''''unité.</p>' || chr(10) || '<h2>Quand'),
    ('3902', 'R1', 3,
     ARRAY['carburant</h2>' || chr(10) || '<p>L''injecteur'],
     'carburant</h2>' || chr(10) || '<p>L''''injecteur'),
    ('3918', 'R1', 1,
     ARRAY['l''extraction.</p>'],
     'l''''extraction.</p>'),
    ('3918', 'R1', 2,
     ARRAY['l''injection'],
     'l''''injection'),
    ('3922', 'R1', 1,
     ARRAY['l''élément'],
     'l''''élément'),
    ('3922', 'R1', 2,
     ARRAY['d''étanchéité'],
     'd''''étanchéité'),
    ('3922', 'R1', 3,
     ARRAY['d''échappement'],
     'd''''échappement'),
    ('3922', 'R1', 4,
     ARRAY['d''oxygène'],
     'd''''oxygène'),
    ('3927', 'R1', 1,
     ARRAY['conduit d''admission (fuite'],
     'conduit d''''admission (fuite'),
    ('3927', 'R1', 2,
     ARRAY['l''étanchéité'],
     'l''''étanchéité'),
    ('3927', 'R1', 3,
     ARRAY['massique d''air entrant'],
     'massique d''''air entrant'),
    ('3927', 'R1', 4,
     ARRAY['d''admission</h2>' || chr(10) || '<p>Le'],
     'd''''admission</h2>' || chr(10) || '<p>Le'),
    ('3927', 'R1', 5,
     ARRAY['<h2>Débitmètre d''air :'],
     '<h2>Débitmètre d''''air :');

  PERFORM 1 FROM public.__seo_gamme_conseil c JOIN oi_forme_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie FOR UPDATE OF c;
  PERFORM 1 FROM public.__seo_gamme g JOIN oi_forme_retour t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id FOR UPDATE OF g;

  UPDATE oi_forme_retour t SET texte = coalesce(c.sgc_content, '') FROM public.__seo_gamme_conseil c WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;
  UPDATE oi_forme_retour t SET texte = coalesce(g.sg_content, '') FROM public.__seo_gamme g WHERE t.partie = 'R1' AND g.sg_pg_id = t.pg_id;

  SELECT (SELECT count(*) FROM oi_forme_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie)
       + (SELECT count(*) FROM oi_forme_retour t JOIN public.__seo_gamme g ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_avant)),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_apres))
    INTO v_lignes, v_avant, v_apres
    FROM oi_forme_retour t;

  IF v_lignes = v_total AND v_apres = v_total THEN
    RAISE NOTICE 'mandat OI oi_forme_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> v_total OR v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme_retour : % ligne(s) trouvée(s), % au texte attendu sur % ; rien n''est écrit', v_lignes, v_avant, v_total;
  END IF;

  FOR p IN SELECT * FROM oi_forme_retour_p ORDER BY pg_id, partie, rang LOOP
    UPDATE oi_forme_retour t SET texte = replace(t.texte, v.a, p.nouveau)
      FROM unnest(p.ancien) AS v(a)
     WHERE t.pg_id = p.pg_id AND t.partie = p.partie
       AND length(t.texte) - length(replace(t.texte, v.a, '')) = length(v.a);
    IF NOT FOUND THEN
      RAISE EXCEPTION 'mandat OI oi_forme_retour : passage % absent ou répété, gamme % % ; rien n''est écrit', p.rang, p.pg_id, p.partie;
    END IF;
  END LOOP;
  SELECT count(*) INTO v_apres FROM oi_forme_retour t WHERE md5(t.texte) = ANY (t.md5_apres);
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme_retour : % texte(s) calculé(s) comme prévu sur % ; rien n''est écrit', v_apres, v_total;
  END IF;

  v_reste := jsonb_build_array((SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_forme_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie),
         (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') FROM public.__seo_gamme g JOIN oi_forme_retour t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id));

  UPDATE public.__seo_gamme_conseil c SET sgc_content = t.texte FROM oi_forme_retour t WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;
  GET DIAGNOSTICS v_lignes = ROW_COUNT;
  UPDATE public.__seo_gamme g SET sg_content = t.texte FROM oi_forme_retour t WHERE t.partie = 'R1' AND g.sg_pg_id = t.pg_id;
  GET DIAGNOSTICS v_avant = ROW_COUNT;
  v_lignes := v_lignes + v_avant;
  IF v_lignes <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme_retour : % ligne(s) écrite(s) au lieu de % ; rien n''est écrit', v_lignes, v_total;
  END IF;

  -- Relecture : texte attendu, autres colonnes identiques.
  v_apres := (SELECT count(*) FROM oi_forme_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie WHERE md5(c.sgc_content) = ANY (t.md5_apres))
     + (SELECT count(*) FROM oi_forme_retour t JOIN public.__seo_gamme g ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id WHERE md5(g.sg_content) = ANY (t.md5_apres));
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme_retour : relecture, % texte(s) conforme(s) sur % ; rien n''est écrit', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM jsonb_build_array((SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_forme_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie),
         (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') FROM public.__seo_gamme g JOIN oi_forme_retour t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id)) THEN
    RAISE EXCEPTION 'mandat OI oi_forme_retour : une autre colonne a changé ; rien n''est écrit';
  END IF;
  RAISE NOTICE 'mandat OI oi_forme_retour : % ligne(s) écrite(s)', v_lignes;
END
$oi_forme_retour$;
