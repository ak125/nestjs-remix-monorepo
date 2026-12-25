-- =============================================================================
-- Migration : textes R3 et R1, retirer des défauts de forme visibles (mandat OI, lot 2)
-- =============================================================================
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), 26 lignes ; public.__seo_gamme (sg_content),
--    12 lignes, partie « R1 » ci-dessous. Aucun DDL, aucun DELETE. Titres et descriptions inchangés.
-- TEXTE : trois défauts, rien d'autre. Notes internes sur la source (S6 des gammes 40, 318, 321, 455
--    et 806) retirées, la phrase reste. Apostrophes doublées ramenées à une. « Aftermarket » devient
--    « adaptable », accordé selon la phrase.
-- ACCENTS : à l'enregistrement, le déclencheur de la table écrirait « s'effectué » (2126) et « un filtre
--    colmaté endommagé » (3927). La phrase dit donc « se fait » et « abîme », même sens. Il écrit aussi
--    « tube-d-échappement » (1543), forme acceptée.
-- ORDRE : passable seule. Les gammes 412 et 415 (S3) sont acceptées avant et après la migration
--    20261226_seo_r3_guide_achat_sans_lien_mandat_oc, aucun autre état.
-- GARDE : chaque ligne est tenue par sa gamme, sa partie et le md5 de son texte entier. Toutes au texte
--    d'origine : corrigées. Toutes déjà corrigées : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_textes_defauts_visibles_mandat_oi.down.sql, à la main.
-- @texte-remplace: vs aftermarket :
-- @texte-remplace: Un répartiteur aftermarket
-- @texte-remplace: Un équivalent aftermarket
-- @texte-remplace: circuit aftermarket à
-- @texte-remplace: Une vanne aftermarket
-- @texte-remplace: OE ou aftermarket
-- @texte-remplace: tarif aftermarket
-- @texte-remplace: Une pièce aftermarket
-- @texte-remplace: un neiman aftermarket
-- @texte-remplace: ou équivalent aftermarket
-- @texte-remplace: Un neiman aftermarket
-- @texte-remplace: Un ballast aftermarket
-- @texte-remplace: accepte un aftermarket certifié
-- @texte-remplace: un ballast aftermarket
-- @texte-remplace: ballasts aftermarket
-- @texte-remplace: alternatives aftermarket
-- @texte-remplace: LED aftermarket
-- @texte-remplace: réconditionné ou aftermarket
-- @texte-remplace: Un catalyseur aftermarket
-- @texte-remplace: pompes aftermarket
-- @texte-remplace: Une équivalence aftermarket
-- @texte-remplace: fabricant aftermarket

DO $oi_forme$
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
  CREATE TEMP TABLE oi_forme (pg_id text, partie text, md5_avant text[], md5_apres text[], texte text, PRIMARY KEY (pg_id, partie)) ON COMMIT DROP;
  INSERT INTO oi_forme (pg_id, partie, md5_avant, md5_apres) VALUES
    ('412', 'S3', ARRAY['a504f1b511ddfaa94e1b8683bd3906f8', 'da613794ca881dc21775685cdd8e49a8'], ARRAY['2f78affe817a31c5cb9f7af8a572d875', '4b3ba3f615e16369919f12d360bbdea2']),
    ('73', 'S3', ARRAY['d2898843d22df543622bdf2e2ff4a972'], ARRAY['047d18c452894e5aea1aa81d9a12c1c0']),
    ('1115', 'S3', ARRAY['486c7c4320ce5da207ad88b9a04cc8ca'], ARRAY['b793ab1f3477796b23dcc013910de41f']),
    ('655', 'S8', ARRAY['98d2da27a9cbe2fc04b82a1bb2ae1427'], ARRAY['45f2831f2bc5dd495b7257d99595bfa9']),
    ('1145', 'S3', ARRAY['bdf1ae5c4b0396e48fbc16b442e320bf'], ARRAY['add72013f3fc62499f675ac6b27c6d2f']),
    ('130', 'S3', ARRAY['fa3d9e002c90e3d403912ac5f3a7c335'], ARRAY['919e34b0d3f59437f2057c9807de0a7e']),
    ('1361', 'S5', ARRAY['c0732ddb7b405920ceac580d8923af51'], ARRAY['4233ca488bef3ae8a2ed82add92ff853']),
    ('1367', 'S3', ARRAY['5bec6ddbdc082b341a2592a8ed84eb2f'], ARRAY['f2e927e8b0fabcdd6cb4599917ba7c03']),
    ('1367', 'S5', ARRAY['be6f534495bd87d215cc54e72ae6fd86'], ARRAY['6c1934cd19d83141fff7384c258edb3d']),
    ('1367', 'S8', ARRAY['a3f15a36ed62a2bde87589474336e496'], ARRAY['0d261f503f14ae06a354381343fc6430']),
    ('1431', 'S3', ARRAY['15b3f2cd6649be6f474b57752b5a39b7'], ARRAY['7e61ec365ab30782a420d68e73298fb5']),
    ('1431', 'S5', ARRAY['d19ce1d28e9b9dddf4b77c2752829b24'], ARRAY['e6dfb47ce4807cff0c2c995707665656']),
    ('146', 'S8', ARRAY['e2805b94eb570dc42f90a1c60971b365'], ARRAY['714967c84762aa38a1d6f3ce29f8e573']),
    ('1543', 'S1', ARRAY['8fab0e0490593d10584bdb755170dad0', 'dca1cdcd6798c311360cdd9a2fd0c5fd'], ARRAY['bc70f84aac1d46e92d02e3843c95a71d', '6c4fe29143b332bf323b1b6b70e39cff']),
    ('2126', 'S2', ARRAY['b6e0e0184d44c58f982674e47e847846', 'cd7c7215640293ec43b29a029c49db64'], ARRAY['286fbb7a21c34b623b069fd7a6ef9570']),
    ('290', 'S5', ARRAY['b05f43124984adcac2994dbf94408b58'], ARRAY['1b098c8b0cc8c466946e2913b25e27c1']),
    ('318', 'S6', ARRAY['3dcf22f67a250fcdb7e963c909e15fdd'], ARRAY['925e09fe52e5f313ac90ae5b5841c8e9']),
    ('321', 'S6', ARRAY['af5616436011f399445d1a1200fb09cf'], ARRAY['3f62d3b44e38c0b1bb4a20c0e21ccebf']),
    ('3927', 'S1', ARRAY['3f1b1e38dfb4dd64afbb8fcf7b8d86c3', 'd3e7080c3f2a82b00e946643ba5dbe39'], ARRAY['bb7217d55244f0bb5149224ed0378b77']),
    ('40', 'S6', ARRAY['c2f34f5bc87242a94b211b007fcc5a37'], ARRAY['3a40574a4d5bf1c6aeb98c643ed1b8e6']),
    ('415', 'S3', ARRAY['d3fa0dff204a68b270d792e7be29b764', '246a59e6e5b05db57bc4e7e0e1ac3989'], ARRAY['1963247a040b2c7f9f74af90fac5c918', '981ebe4b12f4fb0c3fe532da80622dd6']),
    ('429', 'S5', ARRAY['6a2f6dc5dbbdc28e63407f6007b052e4'], ARRAY['b6b8536a37b70c9e51a6d8d653dd8c5a']),
    ('455', 'S6', ARRAY['0243533b181e59749d737b8a2af661c5'], ARRAY['10a6df92460ca54a700992f042708383']),
    ('794', 'S3', ARRAY['1cbaf954f8b69fd18b61eef2b6d9e9a8'], ARRAY['d24f8061fb43307237b4173b74560d5e']),
    ('806', 'S6', ARRAY['587ee9b1d50257997f37f2023b8a7238'], ARRAY['999be2c3588c4fe10f19884f6e1dd7f7']),
    ('833', 'S3', ARRAY['2afd0167813538322bf2c28bc0cbce59'], ARRAY['b13806fd5d1eece050ce3a9b23e353d3']),
    ('1561', 'R1', ARRAY['8cb91599248371904f6e58f743c0f60c'], ARRAY['06189cf83bb2275ca260cde324d91d97']),
    ('2066', 'R1', ARRAY['9fa13f7b09357dcb0b2633b2fbdfcfca'], ARRAY['d4345029d781c86dbc5fdbf83d407a9b']),
    ('2234', 'R1', ARRAY['891bb4e1946f0b9102884ac1bccb61dd'], ARRAY['2ec3829edd1c3998b00df8a3bbd0819e']),
    ('2462', 'R1', ARRAY['eed04f078f3717c273a45c1ef365c43c'], ARRAY['5ce4a9c5ab55fe9e130bc3c0aa71e72a']),
    ('2669', 'R1', ARRAY['e626722154f4bfaa941dbbb972389ea1'], ARRAY['991adf6abf661d134151e39b98379936']),
    ('3213', 'R1', ARRAY['4a279eaf54454a3516f590f79fc8cf5e'], ARRAY['3e8a793cb4519412fb43b74140c5a636']),
    ('3859', 'R1', ARRAY['4cf3c47f0e8b4cb9edc542c8b76da3ed'], ARRAY['24f6cabb0954d65e21b0b6f8d59f5711']),
    ('3874', 'R1', ARRAY['64638681f5ea4643d8fe3708840c2bd1'], ARRAY['2249c0954923e1712b75e055539cfd5c']),
    ('3902', 'R1', ARRAY['81817c6113149baadb28986f6b0dad8b'], ARRAY['2f279c5da5803a35e8a796ee6f9d20bc']),
    ('3918', 'R1', ARRAY['afd91fa6d92842d9cf8994ddc81d0103'], ARRAY['be1d6d1344fc1332c237557366c62bfa']),
    ('3922', 'R1', ARRAY['6deca8d0823d7c79f340c076fc327102'], ARRAY['77651484d25ab8972d5a6594bf14fa26']),
    ('3927', 'R1', ARRAY['b28f2756287d95ee5795c72091015048'], ARRAY['0d987dd85b2457202e39038520644349']);

  -- Passages remplacés, chacun présent une seule fois dans sa ligne. Deux formes quand le
  -- déclencheur d'accents peut avoir réécrit l'ancien passage.
  CREATE TEMP TABLE oi_forme_p (pg_id text, partie text, rang integer, ancien text[], nouveau text, PRIMARY KEY (pg_id, partie, rang)) ON COMMIT DROP;
  INSERT INTO oi_forme_p (pg_id, partie, rang, ancien, nouveau) VALUES
    ('412', 'S3', 1,
     ARRAY['vs aftermarket :'],
     'vs adaptable :'),
    ('73', 'S3', 1,
     ARRAY['Un répartiteur aftermarket'],
     'Un répartiteur adaptable'),
    ('1115', 'S3', 1,
     ARRAY['Un équivalent aftermarket'],
     'Un équivalent adaptable'),
    ('655', 'S8', 1,
     ARRAY['circuit aftermarket à'],
     'circuit des pièces adaptables à'),
    ('1145', 'S3', 1,
     ARRAY['Une vanne aftermarket'],
     'Une vanne adaptable'),
    ('130', 'S3', 1,
     ARRAY['OE ou aftermarket'],
     'OE ou adaptable'),
    ('1361', 'S5', 1,
     ARRAY['tarif aftermarket'],
     'tarif de pièce adaptable'),
    ('1367', 'S3', 1,
     ARRAY['Une pièce aftermarket'],
     'Une pièce adaptable'),
    ('1367', 'S5', 1,
     ARRAY['un neiman aftermarket'],
     'un neiman adaptable'),
    ('1367', 'S8', 1,
     ARRAY['ou équivalent aftermarket'],
     'ou équivalent adaptable'),
    ('1367', 'S8', 2,
     ARRAY['Un neiman aftermarket'],
     'Un neiman adaptable'),
    ('1431', 'S3', 1,
     ARRAY['Un ballast aftermarket'],
     'Un ballast adaptable'),
    ('1431', 'S3', 2,
     ARRAY['accepte un aftermarket certifié'],
     'accepte un ballast adaptable certifié'),
    ('1431', 'S5', 1,
     ARRAY['un ballast aftermarket'],
     'un ballast adaptable'),
    ('1431', 'S5', 2,
     ARRAY['ballasts aftermarket'],
     'ballasts adaptables'),
    ('146', 'S8', 1,
     ARRAY['alternatives aftermarket'],
     'alternatives adaptables'),
    ('1543', 'S1', 1,
     ARRAY['d''''échappement</strong>'],
     'd''échappement</strong>'),
    ('1543', 'S1', 2,
     ARRAY['gaz d''''échappement sortant'],
     'gaz d''échappement sortant'),
    ('1543', 'S1', 3,
     ARRAY['système d''''échappement aval.'],
     'système d''échappement aval.'),
    ('1543', 'S1', 4,
     ARRAY['d''''échappement,'],
     'd''échappement,'),
    ('1543', 'S1', 5,
     ARRAY['l''''évacuation'],
     'l''évacuation'),
    ('1543', 'S1', 6,
     ARRAY['gaz d''''un cylindre'],
     'gaz d''un cylindre'),
    ('1543', 'S1', 7,
     ARRAY['d''''échappement.</li>' || chr(10) || '<li><strong>Rassembler'],
     'd''échappement.</li>' || chr(10) || '<li><strong>Rassembler'),
    ('1543', 'S1', 8,
     ARRAY['l''''efficacité'],
     'l''efficacité'),
    ('1543', 'S1', 9,
     ARRAY['collecteur d''''échappement est'],
     'collecteur d''échappement est'),
    ('1543', 'S1', 10,
     ARRAY['d''''échappement</a>.</p>'],
     'd''échappement</a>.</p>'),
    ('2126', 'S2', 1,
     ARRAY['l''''<strong>ampoule'],
     'l''<strong>ampoule'),
    ('2126', 'S2', 2,
     ARRAY['s''''effectue à la détection',
           's''''effectué à la détection'],
     'se fait à la détection'),
    ('2126', 'S2', 3,
     ARRAY['éteint d''''un côté</strong>'],
     'éteint d''un côté</strong>'),
    ('2126', 'S2', 4,
     ARRAY['d''''abord'],
     'd''abord'),
    ('2126', 'S2', 5,
     ARRAY['d''''incriminer'],
     'd''incriminer'),
    ('2126', 'S2', 6,
     ARRAY['l''''ampoule'],
     'l''ampoule'),
    ('2126', 'S2', 7,
     ARRAY['d''''alerte'],
     'd''alerte'),
    ('2126', 'S2', 8,
     ARRAY['défaillance d''''un feu'],
     'défaillance d''un feu'),
    ('2126', 'S2', 9,
     ARRAY['d''''information.</li>' || chr(10) || '<li><strong>Clignotement'],
     'd''information.</li>' || chr(10) || '<li><strong>Clignotement'),
    ('290', 'S5', 1,
     ARRAY['LED aftermarket'],
     'LED adaptables'),
    ('318', 'S6', 1,
     ARRAY['refroidissement (symptôme RAG critique).</li>' || chr(10) || '<li><strong>Contrôle'],
     'refroidissement.</li>' || chr(10) || '<li><strong>Contrôle'),
    ('318', 'S6', 2,
     ARRAY['extérieure (symptôme RAG confirmé) indique'],
     'extérieure indique'),
    ('321', 'S6', 1,
     ARRAY['bougies (symptôme RAG confirmé),'],
     'bougies,'),
    ('321', 'S6', 2,
     ARRAY['avant remplacement (seuil RAG), vérifier'],
     'avant remplacement, vérifier'),
    ('3927', 'S1', 1,
     ARRAY['débitmètre d''''air (capteur'],
     'débitmètre d''air (capteur'),
    ('3927', 'S1', 2,
     ARRAY['massique d''''air entrant'],
     'massique d''air entrant'),
    ('3927', 'S1', 3,
     ARRAY['l''''information'],
     'l''information'),
    ('3927', 'S1', 4,
     ARRAY['un filtre colmaté endommage le',
           'un filtre colmaté endommagé le'],
     'un filtre colmaté abîme le'),
    ('3927', 'S1', 5,
     ARRAY['d''''admission</b>,'],
     'd''admission</b>,'),
    ('40', 'S6', 1,
     ARRAY['et culasse (symptôme RAG confirmé). Arrêter'],
     'et culasse. Arrêter'),
    ('40', 'S6', 2,
     ARRAY['fuit (symptôme RAG prioritaire).'],
     'fuit.'),
    ('415', 'S3', 1,
     ARRAY['réconditionné ou aftermarket'],
     'réconditionné ou adaptable'),
    ('429', 'S5', 1,
     ARRAY['Un catalyseur aftermarket'],
     'Un catalyseur adaptable'),
    ('455', 'S6', 1,
     ARRAY['joint (symptôme RAG de référence).</li>' || chr(10) || '</ul>'],
     'joint.</li>' || chr(10) || '</ul>'),
    ('794', 'S3', 1,
     ARRAY['pompes aftermarket'],
     'pompes adaptables'),
    ('806', 'S6', 1,
     ARRAY['batterie (confirmé symptôme RAG).</li>' || chr(10) || '<li><strong>Test'],
     'batterie.</li>' || chr(10) || '<li><strong>Test'),
    ('806', 'S6', 2,
     ARRAY['voyant (symptôme RAG confirmé).</li>' || chr(10) || '<li><strong>Vérification'],
     'voyant.</li>' || chr(10) || '<li><strong>Vérification'),
    ('833', 'S3', 1,
     ARRAY['Une équivalence aftermarket'],
     'Une équivalence en pièce adaptable'),
    ('833', 'S3', 2,
     ARRAY['fabricant aftermarket'],
     'fabricant de pièces adaptables'),
    ('1561', 'R1', 1,
     ARRAY['s''''use'],
     's''use'),
    ('2066', 'R1', 1,
     ARRAY['c''''est'],
     'c''est'),
    ('2234', 'R1', 1,
     ARRAY['l''''air'],
     'l''air'),
    ('2234', 'R1', 2,
     ARRAY['d''''admission'],
     'd''admission'),
    ('2234', 'R1', 3,
     ARRAY['d''''échappement,'],
     'd''échappement,'),
    ('2234', 'R1', 4,
     ARRAY['d''''alerte'],
     'd''alerte'),
    ('2234', 'R1', 5,
     ARRAY['consommation d''''huile excessive'],
     'consommation d''huile excessive'),
    ('2234', 'R1', 6,
     ARRAY['l''''huile.'],
     'l''huile.'),
    ('2234', 'R1', 7,
     ARRAY['durites d''''huile aller/retour.'],
     'durites d''huile aller/retour.'),
    ('2234', 'R1', 8,
     ARRAY['l''''ancien'],
     'l''ancien'),
    ('2462', 'R1', 1,
     ARRAY['c''''est'],
     'c''est'),
    ('2462', 'R1', 2,
     ARRAY['d''''âne,'],
     'd''âne,'),
    ('2462', 'R1', 3,
     ARRAY['l''''écrou'],
     'l''écrou'),
    ('2669', 'R1', 1,
     ARRAY['<h2>Pulseur d''''air :'],
     '<h2>Pulseur d''air :'),
    ('2669', 'R1', 2,
     ARRAY['pulseur d''''air (ventilateur'],
     'pulseur d''air (ventilateur'),
    ('2669', 'R1', 3,
     ARRAY['d''''habitacle)'],
     'd''habitacle)'),
    ('2669', 'R1', 4,
     ARRAY['l''''air'],
     'l''air'),
    ('2669', 'R1', 5,
     ARRAY['l''''évaporateur'],
     'l''évaporateur'),
    ('2669', 'R1', 6,
     ARRAY['d''''écureuil'],
     'd''écureuil'),
    ('2669', 'R1', 7,
     ARRAY['filtre d''''habitacle en'],
     'filtre d''habitacle en'),
    ('2669', 'R1', 8,
     ARRAY['l''''extraction.'],
     'l''extraction.'),
    ('3213', 'R1', 1,
     ARRAY['d''''accessoire.'],
     'd''accessoire.'),
    ('3213', 'R1', 2,
     ARRAY['C''''est'],
     'C''est'),
    ('3859', 'R1', 1,
     ARRAY['l''''état'],
     'l''état'),
    ('3874', 'R1', 1,
     ARRAY['<h2>Bagues d''''étanchéité moteur'],
     '<h2>Bagues d''étanchéité moteur'),
    ('3874', 'R1', 2,
     ARRAY['bagues d''''étanchéité (joints'],
     'bagues d''étanchéité (joints'),
    ('3874', 'R1', 3,
     ARRAY['empêchent l''''huile de'],
     'empêchent l''huile de'),
    ('3874', 'R1', 4,
     ARRAY['d''''oeuvre'],
     'd''oeuvre'),
    ('3874', 'R1', 5,
     ARRAY['d''''embrayage</strong>'],
     'd''embrayage</strong>'),
    ('3874', 'R1', 6,
     ARRAY['d''''huile,'],
     'd''huile,'),
    ('3874', 'R1', 7,
     ARRAY['odeur d''''huile brûlée.</p>' || chr(10) || '<h2>Erreurs'],
     'odeur d''huile brûlée.</p>' || chr(10) || '<h2>Erreurs'),
    ('3874', 'R1', 8,
     ARRAY['l''''arbre.'],
     'l''arbre.'),
    ('3874', 'R1', 9,
     ARRAY['l''''huile.'],
     'l''huile.'),
    ('3902', 'R1', 1,
     ARRAY['carburant</h2>' || chr(10) || '<p>L''''injecteur'],
     'carburant</h2>' || chr(10) || '<p>L''injecteur'),
    ('3902', 'R1', 2,
     ARRAY['l''''unité.</p>' || chr(10) || '<h2>Quand'],
     'l''unité.</p>' || chr(10) || '<h2>Quand'),
    ('3902', 'R1', 3,
     ARRAY['d''''allumage,'],
     'd''allumage,'),
    ('3918', 'R1', 1,
     ARRAY['l''''injection'],
     'l''injection'),
    ('3918', 'R1', 2,
     ARRAY['l''''extraction.</p>'],
     'l''extraction.</p>'),
    ('3922', 'R1', 1,
     ARRAY['d''''oxygène'],
     'd''oxygène'),
    ('3922', 'R1', 2,
     ARRAY['d''''échappement'],
     'd''échappement'),
    ('3922', 'R1', 3,
     ARRAY['d''''étanchéité'],
     'd''étanchéité'),
    ('3922', 'R1', 4,
     ARRAY['l''''élément'],
     'l''élément'),
    ('3927', 'R1', 1,
     ARRAY['<h2>Débitmètre d''''air :'],
     '<h2>Débitmètre d''air :'),
    ('3927', 'R1', 2,
     ARRAY['d''''admission</h2>' || chr(10) || '<p>Le'],
     'd''admission</h2>' || chr(10) || '<p>Le'),
    ('3927', 'R1', 3,
     ARRAY['massique d''''air entrant'],
     'massique d''air entrant'),
    ('3927', 'R1', 4,
     ARRAY['l''''étanchéité'],
     'l''étanchéité'),
    ('3927', 'R1', 5,
     ARRAY['conduit d''''admission (fuite'],
     'conduit d''admission (fuite');

  PERFORM 1 FROM public.__seo_gamme_conseil c JOIN oi_forme t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie FOR UPDATE OF c;
  PERFORM 1 FROM public.__seo_gamme g JOIN oi_forme t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id FOR UPDATE OF g;

  UPDATE oi_forme t SET texte = coalesce(c.sgc_content, '') FROM public.__seo_gamme_conseil c WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;
  UPDATE oi_forme t SET texte = coalesce(g.sg_content, '') FROM public.__seo_gamme g WHERE t.partie = 'R1' AND g.sg_pg_id = t.pg_id;

  SELECT (SELECT count(*) FROM oi_forme t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie)
       + (SELECT count(*) FROM oi_forme t JOIN public.__seo_gamme g ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_avant)),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_apres))
    INTO v_lignes, v_avant, v_apres
    FROM oi_forme t;

  IF v_lignes = v_total AND v_apres = v_total THEN
    RAISE NOTICE 'mandat OI oi_forme : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> v_total OR v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme : % ligne(s) trouvée(s), % au texte attendu sur % ; rien n''est écrit', v_lignes, v_avant, v_total;
  END IF;

  FOR p IN SELECT * FROM oi_forme_p ORDER BY pg_id, partie, rang LOOP
    UPDATE oi_forme t SET texte = replace(t.texte, v.a, p.nouveau)
      FROM unnest(p.ancien) AS v(a)
     WHERE t.pg_id = p.pg_id AND t.partie = p.partie
       AND length(t.texte) - length(replace(t.texte, v.a, '')) = length(v.a);
    IF NOT FOUND THEN
      RAISE EXCEPTION 'mandat OI oi_forme : passage % absent ou répété, gamme % % ; rien n''est écrit', p.rang, p.pg_id, p.partie;
    END IF;
  END LOOP;
  SELECT count(*) INTO v_apres FROM oi_forme t WHERE md5(t.texte) = ANY (t.md5_apres);
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme : % texte(s) calculé(s) comme prévu sur % ; rien n''est écrit', v_apres, v_total;
  END IF;

  v_reste := jsonb_build_array((SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_forme t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie),
         (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') FROM public.__seo_gamme g JOIN oi_forme t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id));

  UPDATE public.__seo_gamme_conseil c SET sgc_content = t.texte FROM oi_forme t WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;
  GET DIAGNOSTICS v_lignes = ROW_COUNT;
  UPDATE public.__seo_gamme g SET sg_content = t.texte FROM oi_forme t WHERE t.partie = 'R1' AND g.sg_pg_id = t.pg_id;
  GET DIAGNOSTICS v_avant = ROW_COUNT;
  v_lignes := v_lignes + v_avant;
  IF v_lignes <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme : % ligne(s) écrite(s) au lieu de % ; rien n''est écrit', v_lignes, v_total;
  END IF;

  -- Relecture : texte attendu, autres colonnes identiques.
  v_apres := (SELECT count(*) FROM oi_forme t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie WHERE md5(c.sgc_content) = ANY (t.md5_apres))
     + (SELECT count(*) FROM oi_forme t JOIN public.__seo_gamme g ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id WHERE md5(g.sg_content) = ANY (t.md5_apres));
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_forme : relecture, % texte(s) conforme(s) sur % ; rien n''est écrit', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM jsonb_build_array((SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_forme t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie),
         (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content') FROM public.__seo_gamme g JOIN oi_forme t ON t.partie = 'R1' AND g.sg_pg_id = t.pg_id)) THEN
    RAISE EXCEPTION 'mandat OI oi_forme : une autre colonne a changé ; rien n''est écrit';
  END IF;
  RAISE NOTICE 'mandat OI oi_forme : % ligne(s) écrite(s)', v_lignes;
END
$oi_forme$;
