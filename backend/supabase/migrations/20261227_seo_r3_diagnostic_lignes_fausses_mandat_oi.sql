-- =============================================================================
-- Migration : pages conseils R3, retirer les lignes fausses du tableau « Diagnostic rapide » (mandat OI, lot 1)
-- =============================================================================
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), partie S2_DIAG, 114 gammes.
--    Aucun DDL, aucun DELETE. Titres inchangés.
-- POURQUOI : la colonne « Cause probable » portait le plus souvent une consigne générique ou un autre
--    symptôme. Le client lisait une cause fausse.
-- TEXTE : 100 tableaux ne gardent aucune ligne, leur contenu devient vide. 12 perdent une partie de
--    leurs lignes. 2 gardent toutes leurs lignes et sont corrigés. Dans une ligne gardée, une action qui
--    n'était qu'une question devient « Faites contrôler la pièce avant de la remplacer. », et les accents
--    sont remis. Le mot anglais « (chattering) » (298), doublé en français, est retiré. Aucune cause nouvelle.
-- PARTIE VIDE : le serveur écarte toute partie de moins de 80 caractères (blog-seo.service.ts,
--    sanitizeConseilContent). Titre, sommaire et raccourci partent avec elle, la page reste servie.
-- GARDE : chaque ligne est tenue par sa gamme, sa partie et le md5 de son texte entier. Toutes au texte
--    d'origine : corrigées. Toutes déjà corrigées : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_diagnostic_lignes_fausses_mandat_oi.down.sql, à la main.
-- @texte-remplace: <tr><td>Balai qui sautille sur le pare-brise (chattering)</td><td>Pare-brise contamine par cire, gras ou traitement hydrophobe mal applique (5%)</td><td>Vérifier visuellement l'état de la raclette sur toute sa longueur</td></tr>

DO $oi_diag$
DECLARE
  v_total  constant integer := 114;
  v_lignes integer;
  v_avant  integer;
  v_apres  integer;
  v_reste  jsonb;
  p        record;
BEGIN
  -- Empreintes : md5 du texte seul. Plusieurs valeurs quand le déclencheur d'accents réécrit un mot.
  CREATE TEMP TABLE oi_diag (pg_id text, partie text, md5_avant text[], md5_apres text[], texte text, PRIMARY KEY (pg_id, partie)) ON COMMIT DROP;
  INSERT INTO oi_diag (pg_id, partie, md5_avant, md5_apres) VALUES
    ('10', 'S2_DIAG', ARRAY['bc48a26f220743694288d58ebd6d1a61'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1067', 'S2_DIAG', ARRAY['5b6bbf624665af88432a59648be8e91b'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('107', 'S2_DIAG', ARRAY['38fbc13336bea04928c5446d8b0df80a'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1145', 'S2_DIAG', ARRAY['cbdd4fa7185f7949036da160a981dbd9', 'aaeb6e8148190ccc7fa11cfa5838621a'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('115', 'S2_DIAG', ARRAY['b41952819f160b07d19c19bf2720e467'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('117', 'S2_DIAG', ARRAY['94d3d61f0c03de7d4fbcdc41a5e2e9f4'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1211', 'S2_DIAG', ARRAY['212f08b8424dc35ef91789595091f234'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1238', 'S2_DIAG', ARRAY['3c9d5cd027b2a11f27a31540a6ba8a56'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('124', 'S2_DIAG', ARRAY['53fdc5bf9689c808d5b3b4ac8a4592af'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1260', 'S2_DIAG', ARRAY['484b15e8c92b96a60c336afa47670304'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1288', 'S2_DIAG', ARRAY['f3535f7d1e46cb968679d17f314bfa1c'], ARRAY['f46e5ec0fc3963d884aaf0c5e0d88f5f']),
    ('1289', 'S2_DIAG', ARRAY['9b19a983489f57b13fd3f920406f9863'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1298', 'S2_DIAG', ARRAY['ccc21cf43f4aee7c40de2426e6cc3207'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('13', 'S2_DIAG', ARRAY['f7fcd9c6667d247c5d508eca3d18eb69', 'a10a226f7d8c1788a41454fc2013f40e'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1303', 'S2_DIAG', ARRAY['fa0c6b7a7cb4cbd10d0aff66758693e3'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1373', 'S2_DIAG', ARRAY['8815fcdd527f92ff6a15d24f334231d7'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1432', 'S2_DIAG', ARRAY['9d757fdf99324e4cdca4759dd1751182'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('146', 'S2_DIAG', ARRAY['542d4e4c57885dc09d5042b90bb1bcce'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1533', 'S2_DIAG', ARRAY['6639b02b66a87f9fc7b1fb4ea192c739', '6c61318a6b1d43be37c1fa43fdda0005'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1561', 'S2_DIAG', ARRAY['0c36690548a2bbfd7f1144ae5476a694'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('1750', 'S2_DIAG', ARRAY['65db0f7dd48267de7136db40947da45f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('183', 'S2_DIAG', ARRAY['d5039bed474940955773a45f8ed720c1'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2', 'S2_DIAG', ARRAY['bafa18abca12ba95688194316565d15a'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2054', 'S2_DIAG', ARRAY['8367e4a9c0d4f458f6a75db0a12fca2d'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2066', 'S2_DIAG', ARRAY['551df88ccbdaafc54060c16681156bd8', 'df0b6a641d2eb62ae419c62a96a939ee'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2234', 'S2_DIAG', ARRAY['5937f0e85bb9bdf4cbfab137160afa53'], ARRAY['f2b04d716742256bee1ca6d245ce51d1']),
    ('2275', 'S2_DIAG', ARRAY['61008baa33729a3f89c971f078483909'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('234', 'S2_DIAG', ARRAY['3cbce2c157611765764219886cf6eb15'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2408', 'S2_DIAG', ARRAY['c133c8630ab8cc59d2814e7af3ed1bda'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('243', 'S2_DIAG', ARRAY['105919c2d050854b12675bd087b3a287'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('2454', 'S2_DIAG', ARRAY['7c41354558ec13f387d1eddf2d8637df'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('247', 'S2_DIAG', ARRAY['a33f0c5dd816c6d4bd873ca9ee1f4192', '151dc307a599d090a7e3727925de14bf'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('248', 'S2_DIAG', ARRAY['10d7e0331d94f37f4d038f1d913512ed'], ARRAY['9e4729f14a192c688744367f4602f7ef']),
    ('249', 'S2_DIAG', ARRAY['4cb339dd2b837403cf0735f55542e5b2'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('258', 'S2_DIAG', ARRAY['d6d64ebe0b792fabb2225fb979fd5d56'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('259', 'S2_DIAG', ARRAY['300f60583c387e9823b0f2bfc69a730b'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('26', 'S2_DIAG', ARRAY['8ae970a730aa78bc8d63296f1ff2338f'], ARRAY['cff42de23f2fc93a0d9d3a47b656e6b2']),
    ('273', 'S2_DIAG', ARRAY['36fa264d542faf434de470e7c288a016', '5c30335f15c7bc48110c3efb021af00f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('286', 'S2_DIAG', ARRAY['6b9be6aa69a7d682f2e9fbed158e253f'], ARRAY['a57ebbcf30ed24407eccdebfa38aef33']),
    ('289', 'S2_DIAG', ARRAY['518941299a3539656986d016536dd5d3'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('290', 'S2_DIAG', ARRAY['34f04990bb3835a7534dd5d10ef01495'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('297', 'S2_DIAG', ARRAY['6d016cc3ff06bc41ea4da1b638aaa370'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('298', 'S2_DIAG', ARRAY['7714d3928a802b9eee943b665b456045'], ARRAY['27e0346e40986204944d817c23c57272']),
    ('306', 'S2_DIAG', ARRAY['8f7f629af1a9602802f8a30e4f0b9613'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('307', 'S2_DIAG', ARRAY['920d1e554aba3d4bcbc0bf38099c84b8', '34360c7ee72a4bbfffa09267ea646d12'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3072', 'S2_DIAG', ARRAY['a94026435b2c1fb7ac8ce931554d1f02'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('308', 'S2_DIAG', ARRAY['67f8c6eabdf0d6060d5d7373d2b617d2'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('310', 'S2_DIAG', ARRAY['1564965676f3c50df6eac0831177c78f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('321', 'S2_DIAG', ARRAY['1f4626829130b1ab33d58ba3a0253069', 'f4aea807278738d9ab00ffa8b1aa65c5'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('322', 'S2_DIAG', ARRAY['463a0d904e343a3d77ce650c8d0eb0cd'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3230', 'S2_DIAG', ARRAY['25187ff31361a5672863fba30678f051', '26fd569d3b3dcdfe9f75057a29d348fc'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3314', 'S2_DIAG', ARRAY['39f501b085b088989afb828553024b6d'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3419', 'S2_DIAG', ARRAY['dfe7ad1626957a1788bce3e82ce841fe'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3553', 'S2_DIAG', ARRAY['1e985334ab6d09cfb7773e6fc35102ce'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3640', 'S2_DIAG', ARRAY['a901788c4e970883bda6c2bbac6c9912'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3874', 'S2_DIAG', ARRAY['6e208852430cd1826e32fe5d730c2239'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3890', 'S2_DIAG', ARRAY['4b475bbe85d9f8caf6a23b6210baee9c'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3902', 'S2_DIAG', ARRAY['7d16a3cc6ba3d556b0c99faff8f9ac9f', '7764bfb6e7f76aab88e7ecbcaf517970'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3904', 'S2_DIAG', ARRAY['f536ea124936fa712e9ff1534b0b671f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3908', 'S2_DIAG', ARRAY['b46dda604b89d9bf99f2d3ce5060193d'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3916', 'S2_DIAG', ARRAY['ee6796d99f37adac4bed0e3b7a72cab9'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3918', 'S2_DIAG', ARRAY['c28e75d0101a3d97c08e297a4d1b4a0f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3922', 'S2_DIAG', ARRAY['a1abcd0f6711076511cb00f6867779b0'], ARRAY['443eebcf512f8d77591d30d434da2785']),
    ('3927', 'S2_DIAG', ARRAY['849d8899193824de306fab722a73ab73'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3939', 'S2_DIAG', ARRAY['2fdec765badbdc536fc3ca09f5860dbf'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3940', 'S2_DIAG', ARRAY['1e95741fc36d6e6789af3db23b4c0b36', 'd8fc7342187af2d307367dafbfd93093'], ARRAY['f380fc346ec28793a9f24cde6e33c64b']),
    ('3946', 'S2_DIAG', ARRAY['b557af0e7469854c908e7ae31a34f0fa'], ARRAY['dd74cde1668dd8149a68b01c391489d6']),
    ('3947', 'S2_DIAG', ARRAY['ddb08a88c66043c7413b2eddd593227f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3964', 'S2_DIAG', ARRAY['03b95ed2020b9139b551cd77e55d00eb'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('3996', 'S2_DIAG', ARRAY['9845db20dde47916346f6f7f8f898c46'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('4', 'S2_DIAG', ARRAY['7f7ed42ad8b53011bbe5da5cf3eeba71', '1536eefad5cd22d0e0ab2eb34ed29a37'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('412', 'S2_DIAG', ARRAY['5bedae67162481e95349bfb85101c6ea', 'f2e4754a5b59957bdb353df5a7abba6f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('4175', 'S2_DIAG', ARRAY['f9de096ac520cef8335002a3d9e3e0d3'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('4272', 'S2_DIAG', ARRAY['b61ce17ab8716f2d643dc49788b5a4b7'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('429', 'S2_DIAG', ARRAY['dbfd238d747cd95e6e3da9ed6d50c772'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('432', 'S2_DIAG', ARRAY['8162a9e214b656a495badafe9d8d04a3'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('447', 'S2_DIAG', ARRAY['adb1d7d0145fc62298974c9c0597ce76', '48bea982e6e61e31511ed536de291d48'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('455', 'S2_DIAG', ARRAY['00e464ddb1a806dd2454088a48c97058'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('467', 'S2_DIAG', ARRAY['338d6a3ffc39e1a1b9f1d8db64f7b5e1'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('4688', 'S2_DIAG', ARRAY['4dc921d4de425478abfe44435cca7850'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('470', 'S2_DIAG', ARRAY['1f3105be4453a1e1837a34b0f8b02bf1'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('475', 'S2_DIAG', ARRAY['c13e45f8d676bd9e1ff51218a295164e', 'ce4b7b12515e660fb649a44ed0c765b0'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('478', 'S2_DIAG', ARRAY['eaac60c55597d6646d4139c6f688a777'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('479', 'S2_DIAG', ARRAY['978d5b0b31d084b027c859e9c087a4ef'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('4813', 'S2_DIAG', ARRAY['74b96400fee0f8559526b34130182c9f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('5032', 'S2_DIAG', ARRAY['4a0e42d0ee16149cc263e8762fdd72a9'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('508', 'S2_DIAG', ARRAY['4c7019988110bcfc5549dec260014c77'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('514', 'S2_DIAG', ARRAY['301361232725c5844779e60632a3f275'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('54', 'S2_DIAG', ARRAY['1f4b47dbbe779f45f3e76f9cf0cd5207'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('548', 'S2_DIAG', ARRAY['1fed4517fc0d45cf04de02f74c7a62e1'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('560', 'S2_DIAG', ARRAY['6e6effd9de8cb5f6f6574819fb439ccc'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('5656', 'S2_DIAG', ARRAY['1916709d699f10898d0a6585902188b6'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('568', 'S2_DIAG', ARRAY['4d689dda23d9bb9846b69b059429be32'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('577', 'S2_DIAG', ARRAY['ee919d325cee4648bcd1348696f71d04'], ARRAY['d9d582f468a0e0686ab9431a4ef845d8']),
    ('597', 'S2_DIAG', ARRAY['4667d6b3a9c556cf0cbec503552cf85d'], ARRAY['ea6df567b7bf83042b25dcd38fc80ca0']),
    ('61', 'S2_DIAG', ARRAY['d95c221eb9f341491e912b168bbf46be'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('62', 'S2_DIAG', ARRAY['7dc2ded1df4349339794347c2c29f1ca'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('620', 'S2_DIAG', ARRAY['253a13a2c9dc55f8cd44add952e4379f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('624', 'S2_DIAG', ARRAY['184043a383ae07a3a6f7b576e3c73c9c'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('626', 'S2_DIAG', ARRAY['d1c8143a7cccc4ceae1a3d6ccf562458'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('657', 'S2_DIAG', ARRAY['e684189aa45165a7295569c0f79ba0ef'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('683', 'S2_DIAG', ARRAY['2a7fbc992affff61c9b796a663670a9f'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('685', 'S2_DIAG', ARRAY['4948d548f68e52885915fd6fdab79834'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('73', 'S2_DIAG', ARRAY['7b1c48cfd5933a615d652be579b18e2a'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('792', 'S2_DIAG', ARRAY['b44b4428d736a206561562b078798e3b'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('794', 'S2_DIAG', ARRAY['efbf26e2764bf3a937e3173a64baf50a'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('805', 'S2_DIAG', ARRAY['bd8696e5e82f59efbd18d4cbaddb62ac'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('807', 'S2_DIAG', ARRAY['19e1b909ec05f7f21362ca6a4cd7c088'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('809', 'S2_DIAG', ARRAY['31b72068997603ec2fc84f0ecd34b2eb'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('817', 'S2_DIAG', ARRAY['53567cf99db60891bb32c8fd873a7411', '78b36f7b612044691a45285b178b59c5'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('829', 'S2_DIAG', ARRAY['5e801ba7c14e7c75045f2f888724b841'], ARRAY['d17e6e2b7998927409577deba729e432']),
    ('833', 'S2_DIAG', ARRAY['9ad0f5db4123f665b48f62abe56ef69a'], ARRAY['aef1bcab231140928fd7add4ffed4802']),
    ('864', 'S2_DIAG', ARRAY['eac1cdbb50cf1a067d78418d7c80cebd'], ARRAY['d41d8cd98f00b204e9800998ecf8427e']),
    ('191', 'S2_DIAG', ARRAY['fa9a1116b2e2d54d5d3e270f7abac29d'], ARRAY['33f5a6186299723acfd5712b98f5c570']);

  -- Passages remplacés, chacun présent une seule fois dans sa ligne. Deux formes quand le
  -- déclencheur d'accents peut avoir réécrit l'ancien passage.
  CREATE TEMP TABLE oi_diag_p (pg_id text, partie text, rang integer, ancien text[], nouveau text, PRIMARY KEY (pg_id, partie, rang)) ON COMMIT DROP;
  INSERT INTO oi_diag_p (pg_id, partie, rang, ancien, nouveau) VALUES
    ('1288', 'S2_DIAG', 1,
     ARRAY['<tr><td>Voyant niveau liquide de refroidissement allume alors que le niveau est correct</td><td>flotteur bloqué par des dépôts de tartre ou de rouille</td><td>Voyant niveau liquide de refroidissement allume alors que le niveau est correct ?</td></tr>'],
     '<tr><td>Voyant niveau liquide de refroidissement allumé alors que le niveau est correct</td><td>flotteur bloqué par des dépôts de tartre ou de rouille</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('1288', 'S2_DIAG', 2,
     ARRAY['<tr><td>Pas d''alerte malgré un niveau bas réel</td><td>connecteur oxyde ou fil coupé</td><td>Observer : pas d''alerte malgré un niveau bas réel ?</td></tr>'],
     '<tr><td>Pas d''alerte malgré un niveau bas réel</td><td>connecteur oxydé ou fil coupé</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('1288', 'S2_DIAG', 3,
     ARRAY['<tr><td>Alerte intermittente en virage ou sur route bosselée</td><td>capteur thermistance défaillant (court-circuit ou circuit ouvert)</td><td>Observer : alerte intermittente en virage ou sur route bosselée ?</td></tr>'],
     ''),
    ('1288', 'S2_DIAG', 4,
     ARRAY['<tr><td>Surchauffe moteur non détectée à temps</td><td>flotteur bloqué par des dépôts de tartre ou de rouille</td><td>Observer : surchauffe moteur non détectée à temps ?</td></tr>'],
     '<tr><td>Surchauffe moteur non détectée à temps</td><td>flotteur bloqué par des dépôts de tartre ou de rouille</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('2234', 'S2_DIAG', 1,
     ARRAY['<tr>' || chr(10) || '    <td><b>Fumée noire dense à l''échappement</b></td>' || chr(10) || '    <td>Suralimentation excessive due à un actionneur de wastegate bloqué fermé, ou encrassement de l''intercooler réduisant le refroidissement de la charge</td>' || chr(10) || '    <td>Contrôle de la pression de suralimentation avec un appareil de diagnostic ; inspecter l''intercooler et ses durites pour traces de suie huileuse</td>' || chr(10) || '  </tr>' || chr(10) || ''],
     ''),
    ('248', 'S2_DIAG', 1,
     ARRAY['<tr><td>Vibrations excessives au ralenti en position D ou R</td><td>usure naturelle du caoutchouc (chaleur, vibrations, age)</td><td>Vibrations excessives au ralenti en position D ou R ?</td></tr>'],
     '<tr><td>Vibrations excessives au ralenti en position D ou R</td><td>usure naturelle du caoutchouc (chaleur, vibrations, âge)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('248', 'S2_DIAG', 2,
     ARRAY['<tr><td>À-coups lors des passages de rapport</td><td>fuite d''huile sur le support hydraulique</td><td>Observer : à-coups lors des passages de rapport ?</td></tr>'],
     '<tr><td>À-coups lors des passages de rapport</td><td>fuite d''huile sur le support hydraulique</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('248', 'S2_DIAG', 3,
     ARRAY['<tr><td>Bruit sourd ou cognement en passant de P à D ou R</td><td>contraintes mécaniques excessives (conduite sportive)</td><td>Bruit sourd ou cognement en passant de P à D ou R ?</td></tr>'],
     ''),
    ('248', 'S2_DIAG', 4,
     ARRAY['<tr><td>Mouvement excessif du groupe motopropulseur à l''accélération</td><td>usure naturelle du caoutchouc (chaleur, vibrations, age)</td><td>Observer : mouvement excessif du groupe motopropulseur à l''accélération ?</td></tr>'],
     '<tr><td>Mouvement excessif du groupe motopropulseur à l''accélération</td><td>usure naturelle du caoutchouc (chaleur, vibrations, âge)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('248', 'S2_DIAG', 5,
     ARRAY['<tr><td>Caoutchouc du silent-bloc fissuré ou affaissé</td><td>usure naturelle du caoutchouc (chaleur, vibrations, age)</td><td>Vibrations excessives au ralenti en position D ou R ?</td></tr>'],
     '<tr><td>Caoutchouc du silent-bloc fissuré ou affaissé</td><td>usure naturelle du caoutchouc (chaleur, vibrations, âge)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('26', 'S2_DIAG', 1,
     ARRAY['<tr><td>Grondement ou vrombissement permanent tous régimes</td><td>Perforation ou déchirure avancée de la paroi du silencieux par corrosion</td><td>Inspection visuelle sous le véhicule ; tâche de rouille perforante visible = remplacement immédiat</td></tr>' || chr(10) || ''],
     '<tr><td>Grondement ou vrombissement permanent tous régimes</td><td>Perforation ou déchirure avancée de la paroi du silencieux par corrosion</td><td>Inspection visuelle sous le véhicule ; tache de rouille perforante visible = remplacement immédiat</td></tr>' || chr(10) || ''),
    ('286', 'S2_DIAG', 1,
     ARRAY['<tr><td>Fuite liquide direction visible sous le véhicule</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Fuite liquide direction visible sous le véhicule ?</td></tr>'],
     '<tr><td>Fuite liquide direction visible sous le véhicule</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('286', 'S2_DIAG', 2,
     ARRAY['<tr><td>Direction dure ou assistance intermittente</td><td>Fuite hydraulique : joints d''étanchéité détériorés, soufflets fissurés laissant entrer eau/poussière</td><td>Observer : direction dure ou assistance intermittente ?</td></tr>'],
     '<tr><td>Direction dure ou assistance intermittente</td><td>Fuite hydraulique : joints d''étanchéité détériorés, soufflets fissurés laissant entrer eau/poussière</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('286', 'S2_DIAG', 3,
     ARRAY['<tr><td>Jeu excessif dans le volant</td><td>Défaillance capteur de couple (EPS) : panne électronique sur crémaillère électrique, direction dure intermittente</td><td>Observer : jeu excessif dans le volant ?</td></tr>'],
     ''),
    ('286', 'S2_DIAG', 4,
     ARRAY['<tr><td>Bruit de grincement ou de couinement en tournant</td><td>Sollicitations excessives : braquage en butée répété, chocs sur trottoirs, conduite sur pistes dégradées</td><td>Bruit de grincement ou de couinement en tournant ?</td></tr>'],
     ''),
    ('286', 'S2_DIAG', 5,
     ARRAY['<tr><td>Soufflets de crémaillère fissurés ou déchirés</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Fuite liquide direction visible sous le véhicule ?</td></tr>'],
     ''),
    ('286', 'S2_DIAG', 6,
     ARRAY['<tr><td>Niveau de liquide de direction qui baisse régulièrement</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Fuite liquide direction visible sous le véhicule ?</td></tr>'],
     '<tr><td>Niveau de liquide de direction qui baisse régulièrement</td><td>Usure mécanique : usure des pignons, de la tige dentée ou des joints internes (durée de vie ~150 000 km)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('298', 'S2_DIAG', 1,
     ARRAY['<tr><td>Balai qui sautille sur le pare-brise (chattering)</td><td>Pare-brise contamine par cire, gras ou traitement hydrophobe mal applique (5%)</td><td>Vérifier visuellement l''état de la raclette sur toute sa longueur</td></tr>'],
     '<tr><td>Balai qui sautille sur le pare-brise</td><td>Pare-brise contaminé par cire, gras ou traitement hydrophobe mal appliqué (5%)</td><td>Vérifier visuellement l''état de la raclette sur toute sa longueur</td></tr>'),
    ('298', 'S2_DIAG', 2,
     ARRAY['<tr><td>Essuyage irrégulier à haute vitesse</td><td>Usure du caoutchouc par UV et gel (70%) — la raclette se fissure et perd son élasticité</td><td>Passer le doigt sur le caoutchouc : fissures, durcissement, décollement ?</td></tr>'],
     ''),
    ('3922', 'S2_DIAG', 1,
     ARRAY['<tr>' || chr(10) || '    <td>Surconsommation inexpliquée (+1 à 3 L/100 km)</td>' || chr(10) || '    <td>Signal sonde figé en riche : le calculateur injecte trop de carburant faute de correction par la boucle fermée</td>' || chr(10) || '    <td>Comparer la consommation instantanée via OBD (paramètre STFT/LTFT). Un LTFT &gt; +10 % indique une correction excessive côté pauvre — sonde suspecte.</td>' || chr(10) || '  </tr>' || chr(10) || ''],
     ''),
    ('3940', 'S2_DIAG', 1,
     ARRAY['<tr><td>Ralenti instable ou irregulier</td><td>usure de la piste resistive du potentiometre</td><td>Observer : ralenti instable ou irregulier ?</td></tr>'],
     '<tr><td>Ralenti instable ou irrégulier</td><td>usure de la piste résistive du potentiomètre</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3940', 'S2_DIAG', 2,
     ARRAY['<tr><td>A-coups a l''acceleration</td><td>connecteur oxyde ou fil endommage</td><td>Observer : a-coups a l''acceleration ?</td></tr>',
           '<tr><td>A-coups a l''accélération</td><td>connecteur oxyde ou fil endommagé</td><td>Observer : a-coups a l''accélération ?</td></tr>'],
     '<tr><td>À-coups à l''accélération</td><td>connecteur oxydé ou fil endommagé</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3940', 'S2_DIAG', 3,
     ARRAY['<tr><td>Perte de puissance ou reponse lente a l''accelerateur</td><td>encrassement du papillon affectant le signal</td><td>Observer : perte de puissance ou reponse lente a l''accelerateur ?</td></tr>'],
     ''),
    ('3940', 'S2_DIAG', 4,
     ARRAY['<tr><td>Voyant moteur allume (codes P0120, P0121, P0122, P0123)</td><td>usure de la piste resistive du potentiometre</td><td>Voyant moteur allume (codes P0120, P0121, P0122, P0123) ?</td></tr>'],
     '<tr><td>Voyant moteur allumé (codes P0120, P0121, P0122, P0123)</td><td>usure de la piste résistive du potentiomètre</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3940', 'S2_DIAG', 5,
     ARRAY['<tr><td>Moteur qui cale au ralenti</td><td>usure de la piste resistive du potentiometre</td><td>Observer : ralenti instable ou irregulier ?</td></tr>'],
     '<tr><td>Moteur qui cale au ralenti</td><td>usure de la piste résistive du potentiomètre</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3946', 'S2_DIAG', 1,
     ARRAY['<tr><td>Démarrage long ou laborieux</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Observer : démarrage long ou laborieux ?</td></tr>'],
     '<tr><td>Démarrage long ou laborieux</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3946', 'S2_DIAG', 2,
     ARRAY['<tr><td>Voyant moteur allume (codes P0340, P0341, P0345)</td><td>connecteur oxyde ou fil endommagé</td><td>Voyant moteur allume (codes P0340, P0341, P0345) ?</td></tr>'],
     '<tr><td>Voyant moteur allumé (codes P0340, P0341, P0345)</td><td>connecteur oxydé ou fil endommagé</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3946', 'S2_DIAG', 3,
     ARRAY['<tr><td>Ratés d''allumage ou surconsommation</td><td>usure du capteur magnétique par la chaleur</td><td>Comparer la consommation : ratés d''allumage ou surconsommation ?</td></tr>'],
     '<tr><td>Ratés d''allumage ou surconsommation</td><td>usure du capteur magnétique par la chaleur</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3946', 'S2_DIAG', 4,
     ARRAY['<tr><td>Calage moteur aléatoire</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Observer : calage moteur aléatoire ?</td></tr>'],
     '<tr><td>Calage moteur aléatoire</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('3946', 'S2_DIAG', 5,
     ARRAY['<tr><td>Perte de puissance</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Observer : démarrage long ou laborieux ?</td></tr>'],
     '<tr><td>Perte de puissance</td><td>entrefer trop grand entre capteur et cible sur arbre à cames</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('577', 'S2_DIAG', 1,
     ARRAY['<tr><td>Craquement au démarrage ou à l''arrêt du moteur</td><td>Ressorts internes du bimasse brisés ou ressort de couronne de démarrage</td><td>Craquement isolé au démarrage/arrêt = ressort de couronne. Craquement répété en roulant = ressort interne bimasse cassé → remplacement urgent</td></tr>' || chr(10) || ''],
     ''),
    ('577', 'S2_DIAG', 2,
     ARRAY['<tr><td>Remplacement d''embrayage prévu</td><td>Volant bimasse à inspecter systématiquement lors du remplacement embrayage</td><td>Mesurer le jeu angulaire et l''état de la surface de friction lors de l''accès embrayage. Ne pas remonter un embrayage neuf sur un volant usé — durée de vie divisée par 2</td></tr>' || chr(10) || ''],
     ''),
    ('597', 'S2_DIAG', 1,
     ARRAY['<tr><td>Fuite d''huile autour du bouchon de remplissage</td><td>joint torique usé ou écrasé par le temps</td><td>Fuite d''huile autour du bouchon de remplissage ?</td></tr>'],
     '<tr><td>Fuite d''huile autour du bouchon de remplissage</td><td>joint torique usé ou écrasé par le temps</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('597', 'S2_DIAG', 2,
     ARRAY['<tr><td>Joint du bouchon écrasé ou durci</td><td>bouchon fissuré ou déformé</td><td>Observer : joint du bouchon écrasé ou durci ?</td></tr>'],
     ''),
    ('597', 'S2_DIAG', 3,
     ARRAY['<tr><td>Odeur d''huile brûlée dans l''habitacle</td><td>surpression carter due a un circuit de ventilation bouche</td><td>Odeur d''huile brûlée dans l''habitacle ?</td></tr>'],
     '<tr><td>Odeur d''huile brûlée dans l''habitacle</td><td>surpression carter due à un circuit de ventilation bouché</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('597', 'S2_DIAG', 4,
     ARRAY['<tr><td>Pression excessive dans le carter (bouchon qui saute)</td><td>joint torique usé ou écrasé par le temps</td><td>Observer : pression excessive dans le carter (bouchon qui saute) ?</td></tr>'],
     ''),
    ('829', 'S2_DIAG', 1,
     ARRAY['<tr><td>Indication de température d''huile incorrecte au tableau de bord</td><td>sonde thermistance défaillante (circuit ouvert ou court-circuit)</td><td>Observer : indication de température d''huile incorrecte au tableau de bord ?</td></tr>'],
     '<tr><td>Indication de température d''huile incorrecte au tableau de bord</td><td>sonde thermistance défaillante (circuit ouvert ou court-circuit)</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('829', 'S2_DIAG', 2,
     ARRAY['<tr><td>Voyant huile allume sans raison apparente</td><td>connecteur oxyde ou fil endommagé</td><td>Voyant huile allume sans raison apparente ?</td></tr>'],
     ''),
    ('829', 'S2_DIAG', 3,
     ARRAY['<tr><td>Surconsommation de carburant (mauvaise gestion moteur)</td><td>encrassement de la sonde par les dépôts d''huile</td><td>Comparer la consommation : surconsommation de carburant (mauvaise gestion moteur) ?</td></tr>'],
     ''),
    ('833', 'S2_DIAG', 1,
     ARRAY['<tr><td>Moteur ne démarre pas (pas de signal de rotation)</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Observer : moteur ne démarre pas (pas de signal de rotation) ?</td></tr>'],
     '<tr><td>Moteur ne démarre pas (pas de signal de rotation)</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('833', 'S2_DIAG', 2,
     ARRAY['<tr><td>Calages aléatoires en roulant</td><td>fil de signal coupe ou connecteur oxyde</td><td>Observer : calages aléatoires en roulant ?</td></tr>'],
     '<tr><td>Calages aléatoires en roulant</td><td>fil de signal coupé ou connecteur oxydé</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('833', 'S2_DIAG', 3,
     ARRAY['<tr><td>Perte de puissance intermittente</td><td>aimant du capteur désaimanté par la chaleur</td><td>Observer : perte de puissance intermittente ?</td></tr>'],
     '<tr><td>Perte de puissance intermittente</td><td>aimant du capteur désaimanté par la chaleur</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('833', 'S2_DIAG', 4,
     ARRAY['<tr><td>Voyant moteur allume (codes P0335, P0336, P0337)</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Voyant moteur allume (codes P0335, P0336, P0337) ?</td></tr>'],
     '<tr><td>Voyant moteur allumé (codes P0335, P0336, P0337)</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('833', 'S2_DIAG', 5,
     ARRAY['<tr><td>Ratés d''allumage ou tremblements moteur</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Observer : moteur ne démarre pas (pas de signal de rotation) ?</td></tr>'],
     '<tr><td>Ratés d''allumage ou tremblements moteur</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Faites contrôler la pièce avant de la remplacer.</td></tr>'),
    ('833', 'S2_DIAG', 6,
     ARRAY['<tr><td>Démarrage long ou difficile à chaud</td><td>entrefer trop grand entre capteur et couronne dentée du volant moteur</td><td>Observer : moteur ne démarre pas (pas de signal de rotation) ?</td></tr>'],
     ''),
    ('191', 'S2_DIAG', 1,
     ARRAY['<tr><td>Graisse noire qui s''échappe du soufflet</td><td>Soufflet percé — graisse de crémaillière projetée sous centrifugation. Crémaillière déjà contaminée</td><td>Dépôt de graisse sur la jante ou sous le véhicule = soufflet percé confirmé. Contrôler l''état de la crémaillière et des rotules de direction exposées</td></tr>' || chr(10) || ''],
     ''),
    ('191', 'S2_DIAG', 2,
     ARRAY['<tr><td>Plus de 100 000 km sans vérification des soufflets</td><td>Vieillissement préventif — caoutchouc durci, risque de microfissures non visibles</td><td>Inspection préventive tous les 60-80 000 km. Remplacer si le caoutchouc est dur, craquelé ou présente des soufflures</td></tr>' || chr(10) || ''],
     '');

  PERFORM 1 FROM public.__seo_gamme_conseil c JOIN oi_diag t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie FOR UPDATE OF c;

  UPDATE oi_diag t SET texte = coalesce(c.sgc_content, '') FROM public.__seo_gamme_conseil c WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;

  SELECT (SELECT count(*) FROM oi_diag t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_avant)),
         count(*) FILTER (WHERE md5(t.texte) = ANY (t.md5_apres))
    INTO v_lignes, v_avant, v_apres
    FROM oi_diag t;

  IF v_lignes = v_total AND v_apres = v_total THEN
    RAISE NOTICE 'mandat OI oi_diag : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> v_total OR v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_diag : % ligne(s) trouvée(s), % au texte attendu sur % ; rien n''est écrit', v_lignes, v_avant, v_total;
  END IF;

  -- Tableaux sans aucune ligne gardée : contenu vide.
  UPDATE oi_diag t SET texte = '' WHERE t.md5_apres = ARRAY[md5('')];
  FOR p IN SELECT * FROM oi_diag_p ORDER BY pg_id, partie, rang LOOP
    UPDATE oi_diag t SET texte = replace(t.texte, v.a, p.nouveau)
      FROM unnest(p.ancien) AS v(a)
     WHERE t.pg_id = p.pg_id AND t.partie = p.partie
       AND length(t.texte) - length(replace(t.texte, v.a, '')) = length(v.a);
    IF NOT FOUND THEN
      RAISE EXCEPTION 'mandat OI oi_diag : passage % absent ou répété, gamme % % ; rien n''est écrit', p.rang, p.pg_id, p.partie;
    END IF;
  END LOOP;
  SELECT count(*) INTO v_apres FROM oi_diag t WHERE md5(t.texte) = ANY (t.md5_apres);
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_diag : % texte(s) calculé(s) comme prévu sur % ; rien n''est écrit', v_apres, v_total;
  END IF;

  v_reste := (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_diag t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie);

  UPDATE public.__seo_gamme_conseil c SET sgc_content = t.texte FROM oi_diag t WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie;
  GET DIAGNOSTICS v_lignes = ROW_COUNT;
  IF v_lignes <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_diag : % ligne(s) écrite(s) au lieu de % ; rien n''est écrit', v_lignes, v_total;
  END IF;

  -- Relecture : texte attendu, autres colonnes identiques.
  v_apres := (SELECT count(*) FROM oi_diag t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie WHERE md5(c.sgc_content) = ANY (t.md5_apres));
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OI oi_diag : relecture, % texte(s) conforme(s) sur % ; rien n''est écrit', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') FROM public.__seo_gamme_conseil c JOIN oi_diag t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.partie) THEN
    RAISE EXCEPTION 'mandat OI oi_diag : une autre colonne a changé ; rien n''est écrit';
  END IF;
  RAISE NOTICE 'mandat OI oi_diag : % ligne(s) écrite(s)', v_lignes;
END
$oi_diag$;
