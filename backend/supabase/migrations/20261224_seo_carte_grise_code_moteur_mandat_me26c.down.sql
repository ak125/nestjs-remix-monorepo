-- =============================================================================
-- Retour    : la carte grise ne donne pas le code moteur (hors 17 pages)
-- Date      : 2026-12-24. Mandat ME-26. PRÉPARÉE, NON LANCÉE : lancement sur accord de Marwane.
-- Rend les textes d'avant me26c.
-- Scope     : 53 lignes de __seo_gamme_conseil, __seo_gamme_purchase_guide, __seo_reference, __seo_r1_gamme_slots, __seo_gamme, 82 textes.
-- GARDES   : lignes verrouillées ; état « avant » exact exigé sur tous les textes, sinon refus
--    sans rien écrire ; rejeu sans effet ; chaque ligne entière relue après écriture.
--    Aucun DDL, aucun DELETE, aucune adresse changée.
-- =============================================================================

DO $retour_me26c$
DECLARE
  v_total    constant integer := 82;
  v_lignes   constant integer := 53;
  v_avant    integer;
  v_apres    integer;
  v_trouvees integer;
  v_rows     integer;
  v_somme    integer := 0;
  v_reste    text;
  c          record;
BEGIN
  -- entier : la colonne vaut exactement ce texte. garde : mot que le déclencheur d'accents
  -- abîmerait ; il peut déjà être corrigé. nb : nombre d'apparitions du passage.
  CREATE TEMP TABLE me26c_textes (
    n integer PRIMARY KEY, t text NOT NULL, id text NOT NULL, col text NOT NULL,
    entier boolean NOT NULL, garde boolean NOT NULL, nb integer NOT NULL,
    avant text NOT NULL, apres text NOT NULL
  ) ON COMMIT DROP;
  INSERT INTO me26c_textes (n, t, id, col, entier, garde, nb, avant, apres) VALUES
    (1, 'conseil', 'conseil-455-S3-1771509137008', 'sgc_content', false, false, 1,
      '(gravée sur le bloc moteur, ou inscrite sur une étiquette ou une plaque)',
      '(P.5 sur la carte grise ou gravée sur le bloc)'),
    (2, 'conseil', 'conseil-903-S7', 'sgc_content', false, false, 1,
      'inscrit sur le bloc moteur, une étiquette ou une plaque, lors',
      'inscrit sur le bloc ou la carte grise lors'),
    (3, 'conseil', 'conseil-321-S3-1771509136648', 'sgc_content', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(3-4 lettres gravées sur le bloc ou visible sur la carte grise rubrique P.5)'),
    (4, 'conseil', 'conseil-318-S3-1771509138704', 'sgc_content', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(P.5 carte grise ou gravé sur le bloc)'),
    (5, 'conseil', 'conseil-596-S5-1771509156147', 'sgc_content', false, false, 1,
      'Identifier le code moteur (gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      'Identifier le code moteur (case P.5 de la carte grise)'),
    (6, 'conseil', 'conseil-146-S3', 'sgc_content', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(visible sur la carte grise ou sur le bloc moteur)'),
    (7, 'conseil', 'conseil-1600-S3-1772410131', 'sgc_content', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(gravé sur le bloc ou indiqué sur la carte grise sous "type de moteur")'),
    (8, 'conseil', 'conseil-307-S3-1771439258261', 'sgc_content', false, false, 1,
      'Relever le code moteur sur le bloc moteur, une étiquette ou une plaque',
      'Relever le code moteur sur le bloc ou sur la carte grise (champ P5)'),
    (9, 'conseil', 'conseil-40-S3-1771439218850', 'sgc_content', false, false, 1,
      '(visible sur le bloc moteur, une étiquette ou une plaque)',
      '(visible sur le bloc ou en rubrique P.5 de la carte grise)'),
    (10, 'conseil', 'conseil-1644-S3-1772410186', 'sgc_content', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(gravé sur le bloc ou indiqué sur la carte grise sous "type moteur")'),
    (11, 'guide', '161', 'sgpg_how_to_choose', false, false, 1,
      '(visible sur le bloc moteur, une étiquette ou une plaque)',
      '(visible sur le bloc ou en rubrique P.5 de la carte grise)'),
    (12, 'guide', '218', 'sgpg_compatibility_axes', true, false, 1,
      '{"axes":[{"label":"Identification véhicule exacte","axis_id":"ax1","description":"Marque, modèle, type moteur (essence/diesel/cylindrée) et année de mise en circulation.","risk_if_wrong":"Contacteur non compatible — retour pièce obligatoire.","where_to_find":"Carte grise — cases D.1 (marque), D.3 (modèle), P.1 (cylindrée), B (date)."},{"label":"Référence constructeur du contacteur","axis_id":"ax2","description":"La référence exacte de la pièce d''origine est indispensable. Le nombre de positions (2, 3 ou 4) et la connectique doivent correspondre.","risk_if_wrong":"Immobilisation définitive du véhicule si le nombre de positions est incorrect.","where_to_find":"Étiquette sur le contacteur d''origine ou catalogue technique véhicule."},{"label":"Compatibilité immobilisateur / antivol","axis_id":"ax3","description":"Sur les véhicules post-1998, le contacteur est lié au système immobilisateur. Un contacteur non adapté peut déclencher l''antidémarrage électronique.","risk_if_wrong":"Véhicule immobilisé par le système antivol après remplacement.","where_to_find":"Notice constructeur ou diagnostic atelier (code immobilisateur)."}],"intro":"La compatibilité d''un contacteur démarreur repose sur 3 axes cumulatifs. Un seul axe manquant peut rendre la pièce inutilisable.","section_id":"compatibility","forbidden_terms":["universel","tous modeles","compatible tout vehicule"]}',
      '{"axes":[{"label":"Identification vehicule exacte","axis_id":"ax1","description":"Marque, modele, type moteur (essence/diesel/cylindree) et annee de mise en circulation.","risk_if_wrong":"Contacteur non compatible — retour piece obligatoire.","where_to_find":"Carte grise — cases D.1 (marque), D.2 (modele), D.3 (cylindree), B (date)."},{"label":"Reference constructeur du contacteur","axis_id":"ax2","description":"La reference exacte de la piece origine est indispensable. Le nombre de positions (2, 3 ou 4) et la connectique doivent correspondre.","risk_if_wrong":"Immobilisation definitive du vehicule si le nombre de positions est incorrect.","where_to_find":"Etiquette sur le contacteur origine ou catalogue technique vehicule."},{"label":"Compatibilite immobilisateur / antivol","axis_id":"ax3","description":"Sur les vehicules post-1998, le contacteur est lie au systeme immobilisateur. Un contacteur non adapte peut declencher l''antidemarrage electronique.","risk_if_wrong":"Vehicule immobilise par le systeme antivol apres remplacement.","where_to_find":"Notice constructeur ou diagnostic atelier (code immobilisateur)."}],"intro":"La compatibilite d''un contacteur demarreur repose sur 3 axes cumulatifs. Un seul axe manquant peut rendre la piece inutilisable.","section_id":"compatibility","forbidden_terms":["universel","tous modeles","compatible tout vehicule"]}'),
    (13, 'guide', '162', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(P.5 carte grise ou gravé sur le bloc)'),
    (14, 'guide', '214', 'sgpg_how_to_choose', false, false, 1,
      '(visible sur le bloc moteur, une étiquette ou une plaque)',
      '(visible sur le bloc ou en carte grise)'),
    (15, 'guide', '202', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(inscrit sur la plaque signalétique du moteur ou sur la carte grise)'),
    (16, 'guide', '158', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(visible sur la carte grise ou sur le bloc moteur)'),
    (17, 'guide', '248', 'sgpg_compatibility_axes', false, false, 1,
      'Carte grise (rubriques P.1 et P.3), plaque constructeur',
      'Carte grise (rubrique P3), plaque constructeur'),
    (18, 'guide', '234', 'sgpg_compatibility_axes', false, false, 1,
      'Bloc moteur, étiquette ou plaque du moteur, revue technique',
      'Carte grise (rubrique D.5), plaque moteur, revue technique'),
    (19, 'guide', '163', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(gravé sur le bloc ou sur la carte grise)'),
    (20, 'guide', '153', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(gravé sur le bloc ou visible sur la carte grise au champ P5)'),
    (21, 'guide', '160', 'sgpg_how_to_choose', false, false, 1,
      '(gravée sur le bloc moteur, ou inscrite sur une étiquette ou une plaque)',
      '(P.5 sur la carte grise ou gravée sur le bloc)'),
    (22, 'guide', '166', 'sgpg_how_to_choose', false, false, 1,
      'Identifier le code moteur sur le bloc moteur, une étiquette ou une plaque',
      'Identifier le code moteur sur le bloc ou sur la carte grise (champ P5)'),
    (23, 'guide', '164', 'sgpg_how_to_choose', false, false, 1,
      'figure sur le bloc moteur, une étiquette ou une plaque.',
      'figure sur la plaque constructeur, le certificat d''immatriculation ou le boîtier du filtre à air.'),
    (24, 'guide', '159', 'sgpg_how_to_choose', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(3-4 lettres gravées sur le bloc ou visible sur la carte grise rubrique P.5)'),
    (25, 'guide', '75', 'sgpg_how_to_choose', false, false, 1,
      'Le code moteur (gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      'Le code moteur (P.5 carte grise)'),
    (26, 'reference', 'joint-de-cache-culbuteurs', 'common_questions', false, false, 1,
      'moteur est gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque',
      'moteur (3-4 caractères) est gravé sur le bloc ou indiqué sur la carte grise (rubrique P.5)'),
    (27, 'reference', 'joint-tige-de-soupape', 'common_questions', false, false, 1,
      '(gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      '(gravé sur le bloc ou sur la carte grise)'),
    (28, 'reference', 'pochette-joints-moteur', 'takeaways', false, false, 1,
      '(visible sur le bloc moteur, une étiquette ou une plaque)',
      '(visible sur le bloc ou champ P5 de la carte grise)'),
    (29, 'reference', 'pochette-joints-moteur', 'definition', false, false, 1,
      'inscrit sur le bloc moteur, une étiquette ou une plaque',
      'inscrit sur le bloc ou sur la carte grise (champ P5)'),
    (30, 'reference', 'pochette-joints-moteur', 'regles_metier', false, false, 1,
      '(visible sur le bloc moteur, une étiquette ou une plaque)',
      '(visible sur le bloc ou champ P5 de la carte grise)'),
    (31, 'reference', 'pompe-a-air', 'regles_metier', false, false, 1,
      '(cylindrée, code inscrit sur le bloc moteur, une étiquette ou une plaque)',
      '(cylindrée, code inscrit sur bloc ou carte grise)'),
    (32, 'reference', 'poulie-d-arbre-a-came', 'common_questions', false, false, 1,
      'Le code moteur (gravé sur le bloc moteur, ou inscrit sur une étiquette ou une plaque)',
      'Le code moteur (case P.5 de la carte grise)'),
    (33, 'reference', 'culbuteur', 'regles_metier', false, false, 1,
      '(gravure sur le bloc moteur, étiquette ou plaque)',
      '(gravure bloc ou champ P5 carte grise)'),
    (34, 'reference', 'culbuteur', 'common_questions', false, false, 1,
      '(gravure sur le bloc moteur, étiquette ou plaque)',
      '(champ P5 de la carte grise ou gravure sur le bloc)'),
    (35, 'slot', '3902', 'r1s_safe_table_rows', false, false, 1,
      '(code moteur gravé sur le bloc, ou inscrit sur une étiquette ou une plaque)',
      '(référence moteur sur carte grise)'),
    (36, 'gamme', '55/415', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (37, 'gamme', '50/387', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (38, 'gamme', '24/183', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (39, 'gamme', '103/1298', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (40, 'gamme', '104/1367', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (41, 'gamme', '58/432', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (42, 'gamme', '102/1289', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (43, 'gamme', '105/1385', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (44, 'gamme', '77/597', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (45, 'gamme', '67/471', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (46, 'gamme', '16/73', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (47, 'gamme', 'seo_817/817', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (48, 'gamme', '85/807', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (49, 'gamme', '95/1211', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (50, 'gamme', '88/833', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (51, 'gamme', '101/1288', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (52, 'gamme', 'seo_599/599', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (53, 'gamme', '91/1067', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (54, 'gamme', 'seo_751/751', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (55, 'gamme', 'seo_593/593', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (56, 'gamme', 'seo_568/568', 'sg_content', false, false, 1,
      'doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d''identifier la motorisation.',
      'doute, le <strong>code moteur</strong> figure sur votre carte grise (case D.2).'),
    (57, 'conseil', 'conseil-321-S3-1771509136648', 'sgc_content', false, false, 1,
      'Payen)',
      'Payen, Victor Reinz)'),
    (58, 'conseil', 'conseil-596-S5-1771509156147', 'sgc_content', false, false, 1,
      'choisir une marque identifiée (Febi, Sasic)',
      'conserver les marques OES reconnues (Elring, Febi, Ajusa)'),
    (59, 'conseil', 'conseil-1600-S3-1772410131', 'sgc_content', false, false, 1,
      'Tuyau référencé</strong> : éviter',
      'Marques OEM-compatibles</strong> : Vaico, Febi Bilstein, Gates, Elring produisent des tuyaux PCV conformes aux spécifications constructeur. Éviter'),
    (60, 'conseil', 'conseil-307-S3-1771439258261', 'sgc_content', false, false, 1,
      'Gates, Dayco et Contitech sont en vente dans cette gamme.',
      '<b>Premium :</b> Gates, Continental/Contitech — fournisseurs OEM pour PSA, Renault, VAG, BMW</li>
  <li><b>Standard :</b> Dayco, SKF, INA</li>
  <li><b>Budget :</b> Ridex — à éviter sur distributions interférences'),
    (61, 'conseil', 'conseil-1644-S3-1772410186', 'sgc_content', false, false, 1,
      'Marque identifiée</strong> : les',
      'Marques certifiées aux tolérances constructeur</strong> : Elring, Metelli, Mahle, Victor Reinz et Goetze produisent des guides vérifiés sur banc dimensionnel. Les'),
    (62, 'guide', '214', 'sgpg_how_to_choose', false, false, 1,
      'injecteurs,',
      'injeurs,'),
    (63, 'guide', '214', 'sgpg_how_to_choose', false, false, 1,
      'une marque identifiée : Bosch et Delphi sont en vente dans cette gamme.',
      'les références équipementier d''origine : Bosch, Delphi, Denso et Continental fournissent des tubes conformes aux pressions d''injection constructeur.'),
    (64, 'guide', '202', 'sgpg_how_to_choose', false, false, 1,
      'marque identifiée : Bosch, Elring et Corteco sont en vente dans cette gamme.',
      'référence OEM ou équipementier de rang 1 : Bosch, Delphi, Denso et Continental sont les principaux fabricants de pompes à injection ; leurs joints de remplacement garantissent la conformité aux tolérances d''étanchéité d''origine.'),
    (65, 'guide', '158', 'sgpg_how_to_choose', false, false, 1,
      'le joint de boîte de vitesses. Vérifier la référence OE ou l''équivalence constructeur pour le véhicule exact. Comparer les dimensions et le type de montage avec la pièce d''origine. Choisir un équipementier reconnu.',
      'Joint de boîte vitesse.. Verifier la référence OE ou equivalence constructeur pour le vehicule exact. Comparer les dimensions et le type de montage avec la piece d origine. Choisir un equipementier reconnu pour garantir qualité et compatibilite'),
    (66, 'guide', '248', 'sgpg_compatibility_axes', false, false, 1,
      'grise, plaque constructeur',
      'grise, plaque constructeur, outil de recherche par immatriculation'),
    (67, 'guide', '163', 'sgpg_how_to_choose', false, false, 1,
      '. Elring, Corteco et Payen sont en vente dans cette gamme.',
      ' (Victor Reinz, Elring, Corteco, Payen). Ces équipementiers fabriquent les joints selon les tolérances OEM et garantissent la conformité dimensionnelle et thermique sur des durées de 150 000 km ou plus.'),
    (68, 'guide', '163', 'sgpg_how_to_choose', false, false, 1,
      'Modèle',
      'Modele'),
    (69, 'guide', '163', 'sgpg_how_to_choose', false, false, 1,
      'Année',
      'Annee'),
    (70, 'guide', '153', 'sgpg_how_to_choose', false, false, 1,
      'Febi, NPS et Blue Print sont en vente dans cette gamme.',
      'Privilégier les fabricants référencés OEM (INA, Febi, Victor Reinz pour les composants moteur) pour garantir la conformité dimensionnelle et métallurgique.'),
    (71, 'guide', '153', 'sgpg_how_to_choose', false, false, 1,
      'Modèle',
      'Modele'),
    (72, 'guide', '153', 'sgpg_how_to_choose', false, false, 1,
      'Année',
      'Annee'),
    (73, 'guide', '160', 'sgpg_how_to_choose', false, false, 1,
      'Modèle',
      'Modele'),
    (74, 'guide', '160', 'sgpg_how_to_choose', false, false, 1,
      'Année',
      'Annee'),
    (75, 'guide', '166', 'sgpg_how_to_choose', false, false, 1,
      '. Elring, Payen et Corteco sont en vente dans cette gamme.',
      ' (Victor Reinz, Elring, Payen/Dana, Corteco, Goetze). Ces équipementiers fournissent les constructeurs en premier montage et garantissent les cotes et les matériaux selon les spécifications constructeur.'),
    (76, 'guide', '164', 'sgpg_how_to_choose', false, false, 1,
      'une marque identifiée : Febi et Sasic sont en vente dans cette gamme.',
      'les équipementiers de rang 1 : Elring, Mahle, Febi Bilstein et INA sont des fournisseurs reconnus pour les composants de distribution, garantissant des tolérances conformes aux spécifications constructeur.'),
    (77, 'guide', '159', 'sgpg_how_to_choose', false, false, 1,
      'Payen)',
      'Payen, Victor Reinz)'),
    (78, 'guide', '159', 'sgpg_how_to_choose', false, false, 1,
      'Modèle',
      'Modele'),
    (79, 'guide', '159', 'sgpg_how_to_choose', false, false, 1,
      'Année',
      'Annee'),
    (80, 'slot', '3902', 'r1s_safe_table_rows', false, false, 1,
      'Sélectionner marque, modèle et motorisation',
      'Utiliser le sélecteur par immatriculation'),
    (81, 'slot', '3902', 'r1s_safe_table_rows', false, false, 1,
      '(pièce d''origine), Bosch ou Delphi, ou reconditionné',
      '(identique usine), OES Bosch/Delphi/Denso (même qualité), ou reconditionné certifié (option économique viable si kilométrage adapté)'),
    (82, 'slot', '3902', 'r1s_safe_table_rows', false, false, 1,
      'Delphi et VDO sont en vente dans cette gamme',
      'Delphi, Denso et Siemens VDO sont fournisseurs de premier monte — Pierburg en alternative OES reconnue');

  -- Verrou : personne ne modifie ces lignes entre le contrôle et l'écriture.
  PERFORM 1 FROM public.__seo_gamme_conseil g WHERE g.sgc_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'conseil') FOR UPDATE;
  PERFORM 1 FROM public.__seo_gamme_purchase_guide g WHERE g.sgpg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'guide') FOR UPDATE;
  PERFORM 1 FROM public.__seo_reference g WHERE g.slug::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'reference') FOR UPDATE;
  PERFORM 1 FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'slot') FOR UPDATE;
  PERFORM 1 FROM public.__seo_gamme g WHERE g.sg_id::text || '/' || g.sg_pg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'gamme') FOR UPDATE;

  CREATE TEMP TABLE me26c_lignes (t text, id text, origine jsonb, attendu jsonb, PRIMARY KEY (t, id)) ON COMMIT DROP;
  INSERT INTO me26c_lignes SELECT 'conseil', g.sgc_id::text, to_jsonb(g), to_jsonb(g) FROM public.__seo_gamme_conseil g
   WHERE g.sgc_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'conseil');
  INSERT INTO me26c_lignes SELECT 'guide', g.sgpg_id::text, to_jsonb(g), to_jsonb(g) FROM public.__seo_gamme_purchase_guide g
   WHERE g.sgpg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'guide');
  INSERT INTO me26c_lignes SELECT 'reference', g.slug::text, to_jsonb(g), to_jsonb(g) FROM public.__seo_reference g
   WHERE g.slug::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'reference');
  INSERT INTO me26c_lignes SELECT 'slot', g.r1s_pg_id::text, to_jsonb(g), to_jsonb(g) FROM public.__seo_r1_gamme_slots g
   WHERE g.r1s_pg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'slot');
  INSERT INTO me26c_lignes SELECT 'gamme', g.sg_id::text || '/' || g.sg_pg_id::text, to_jsonb(g), to_jsonb(g) FROM public.__seo_gamme g
   WHERE g.sg_id::text || '/' || g.sg_pg_id::text IN (SELECT x.id FROM me26c_textes x WHERE x.t = 'gamme');
  SELECT count(*) INTO v_trouvees FROM me26c_lignes;

  -- Les textes sont comparés sous leur forme JSON : même règle pour texte, liste et objet.
  CREATE TEMP TABLE me26c_etat ON COMMIT DROP AS
  SELECT x.n, x.garde,
         CASE WHEN x.entier THEN l.origine -> x.col = CASE WHEN x.entier AND x.col IN ('sgpg_compatibility_axes') THEN x.avant::jsonb ELSE to_jsonb(x.avant) END
              ELSE (length(s.v) - length(replace(s.v, s.a, ''))) / length(s.a) = x.nb AND (strpos(s.v, s.p) = 0 OR strpos(s.a, s.p) > 0) END AS est_avant,
         CASE WHEN x.entier THEN l.origine -> x.col = CASE WHEN x.entier AND x.col IN ('sgpg_compatibility_axes') THEN x.apres::jsonb ELSE to_jsonb(x.apres) END
              ELSE (length(s.v) - length(replace(s.v, s.p, ''))) / length(s.p) = x.nb AND (strpos(s.v, s.a) = 0 OR strpos(s.p, s.a) > 0) END AS est_apres
    FROM me26c_textes x
    JOIN me26c_lignes l ON l.t = x.t AND l.id = x.id
   CROSS JOIN LATERAL (SELECT (l.origine -> x.col)::text AS v,
                              substr(to_jsonb(x.avant)::text, 2, length(to_jsonb(x.avant)::text) - 2) AS a,
                              substr(to_jsonb(x.apres)::text, 2, length(to_jsonb(x.apres)::text) - 2) AS p) s;
  SELECT count(*) FILTER (WHERE e.est_avant OR (e.garde AND e.est_apres)), count(*) FILTER (WHERE e.est_apres),
         string_agg(e.n::text, ', ' ORDER BY e.n) FILTER (WHERE NOT COALESCE(e.est_avant OR (e.garde AND e.est_apres), false))
    INTO v_avant, v_apres, v_reste FROM me26c_etat e;

  IF v_trouvees = v_lignes AND v_apres = v_total THEN
    RAISE NOTICE 'me26c retour : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_trouvees <> v_lignes OR v_avant <> v_total THEN
    RAISE EXCEPTION 'me26c retour : textes modifiés depuis le relevé (% lignes sur %, % textes sur % à l''état attendu ; écarts : %)',
      v_trouvees, v_lignes, v_avant, v_total, left(COALESCE(v_reste, 'ligne absente'), 200);
  END IF;

  -- Ligne complète attendue : l'ancienne, avec les seuls textes corrigés.
  FOR c IN SELECT x.t, x.id, x.col, x.entier, x.apres,
                  substr(to_jsonb(x.avant)::text, 2, length(to_jsonb(x.avant)::text) - 2) AS a,
                  substr(to_jsonb(x.apres)::text, 2, length(to_jsonb(x.apres)::text) - 2) AS p
             FROM me26c_textes x ORDER BY x.n LOOP
    UPDATE me26c_lignes l
       SET attendu = jsonb_set(l.attendu, ARRAY[c.col],
             CASE WHEN c.entier THEN CASE WHEN c.entier AND c.col IN ('sgpg_compatibility_axes') THEN c.apres::jsonb ELSE to_jsonb(c.apres) END ELSE replace((l.attendu -> c.col)::text, c.a, c.p)::jsonb END)
     WHERE l.t = c.t AND l.id = c.id;
  END LOOP;
  -- Note de qualité effacée par l'aller : rendue si personne ne l'a recalculée depuis,
  -- sinon le déclencheur l'efface, comme à tout changement de texte.
  UPDATE me26c_lignes l
     SET attendu = l.attendu || CASE WHEN l.origine -> 'sgpg_gatekeeper_score' = 'null'::jsonb
           THEN jsonb_build_object('sgpg_gatekeeper_score', n.score, 'sgpg_gatekeeper_flags', n.flags, 'sgpg_gatekeeper_checks', n.checks)
           ELSE '{"sgpg_gatekeeper_score": null, "sgpg_gatekeeper_flags": null, "sgpg_gatekeeper_checks": null}'::jsonb END
    FROM (VALUES
    ('161', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:45:32.397Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('162', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:43:58.711Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('214', 84::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_REQUIRED_TERMS","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:45:20.849Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":false,"selection_criteria":true},"min_threshold":70,"quality_score":84}'::jsonb),
    ('202', 100::numeric, '["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:44:41.059Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":true,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('158', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (7/8 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (7/8 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:41:21.657Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('163', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:44:08.908Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('153', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:46:00.225Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('160', 100::numeric, '["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:46:07.780Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":true,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('166', 84::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_REQUIRED_TERMS","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:46:57.319Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":false,"selection_criteria":true},"min_threshold":70,"quality_score":84}'::jsonb),
    ('164', 100::numeric, '["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:44:21.398Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":true,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('159', 100::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:44:01.282Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":true,"selection_criteria":true},"min_threshold":70,"quality_score":100}'::jsonb),
    ('75', 84::numeric, '["ANTI_MISTAKES_NO_ACTION","MISSING_REQUIRED_TERMS","MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]'::jsonb,
      '{"passed":false,"anti_wiki":{"ok":false,"reasons":["MISSING_ANTI_MISTAKES (got 0, need 4)","GUIDANCE_COPIES_LABEL (6/7 criteria have guidance identical to label)","USE_CASES_NOT_PROFILES (use_cases should describe driver profiles, not product types)"]},"computed_at":"2026-04-23T16:39:08.957Z","sections_ok":{"faq":true,"use_cases":true,"anti_mistakes":false,"decision_tree":true,"how_to_choose":false,"selection_criteria":true},"min_threshold":70,"quality_score":84}'::jsonb)
    ) AS n(id, score, flags, checks)
   WHERE l.t = 'guide' AND l.id = n.id;

  UPDATE public.__seo_gamme_conseil g
     SET sgc_content = r.sgc_content
    FROM me26c_lignes l CROSS JOIN LATERAL jsonb_populate_record(NULL::public.__seo_gamme_conseil, l.attendu) r
   WHERE l.t = 'conseil' AND g.sgc_id::text = l.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  v_somme := v_somme + v_rows;
  UPDATE public.__seo_gamme_purchase_guide g
     SET sgpg_how_to_choose = r.sgpg_how_to_choose,
         sgpg_compatibility_axes = r.sgpg_compatibility_axes,
         sgpg_gatekeeper_score = r.sgpg_gatekeeper_score,
         sgpg_gatekeeper_flags = r.sgpg_gatekeeper_flags,
         sgpg_gatekeeper_checks = r.sgpg_gatekeeper_checks
    FROM me26c_lignes l CROSS JOIN LATERAL jsonb_populate_record(NULL::public.__seo_gamme_purchase_guide, l.attendu) r
   WHERE l.t = 'guide' AND g.sgpg_id::text = l.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  v_somme := v_somme + v_rows;
  UPDATE public.__seo_reference g
     SET common_questions = r.common_questions,
         takeaways = r.takeaways,
         definition = r.definition,
         regles_metier = r.regles_metier
    FROM me26c_lignes l CROSS JOIN LATERAL jsonb_populate_record(NULL::public.__seo_reference, l.attendu) r
   WHERE l.t = 'reference' AND g.slug::text = l.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  v_somme := v_somme + v_rows;
  UPDATE public.__seo_r1_gamme_slots g
     SET r1s_safe_table_rows = r.r1s_safe_table_rows
    FROM me26c_lignes l CROSS JOIN LATERAL jsonb_populate_record(NULL::public.__seo_r1_gamme_slots, l.attendu) r
   WHERE l.t = 'slot' AND g.r1s_pg_id::text = l.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  v_somme := v_somme + v_rows;
  UPDATE public.__seo_gamme g
     SET sg_content = r.sg_content
    FROM me26c_lignes l CROSS JOIN LATERAL jsonb_populate_record(NULL::public.__seo_gamme, l.attendu) r
   WHERE l.t = 'gamme' AND g.sg_id::text || '/' || g.sg_pg_id::text = l.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  v_somme := v_somme + v_rows;
  IF v_somme <> v_lignes THEN
    RAISE EXCEPTION 'me26c retour : % lignes écrites, % attendues', v_somme, v_lignes;
  END IF;

  -- Relecture : chaque ligne entière doit être celle attendue, sans autre changement
  -- (index de recherche et date de mise à jour, recalculés par la base, mis à part).
  SELECT count(*), string_agg(l.t || ' ' || l.id, ', ') INTO v_rows, v_reste
    FROM me26c_lignes l
    LEFT JOIN (SELECT 'conseil' AS t, g.sgc_id::text AS id, to_jsonb(g) AS ligne FROM public.__seo_gamme_conseil g
               UNION ALL SELECT 'guide' AS t, g.sgpg_id::text AS id, to_jsonb(g) AS ligne FROM public.__seo_gamme_purchase_guide g
               UNION ALL SELECT 'reference' AS t, g.slug::text AS id, to_jsonb(g) - 'search_vector' AS ligne FROM public.__seo_reference g
               UNION ALL SELECT 'slot' AS t, g.r1s_pg_id::text AS id, to_jsonb(g) - 'r1s_updated_at' AS ligne FROM public.__seo_r1_gamme_slots g
               UNION ALL SELECT 'gamme' AS t, g.sg_id::text || '/' || g.sg_pg_id::text AS id, to_jsonb(g) AS ligne FROM public.__seo_gamme g) f
           ON f.t = l.t AND f.id = l.id
   WHERE f.ligne IS DISTINCT FROM (l.attendu - 'search_vector' - 'r1s_updated_at');
  IF v_rows <> 0 THEN
    RAISE EXCEPTION 'me26c retour : un déclencheur a changé autre chose (% lignes : %)', v_rows, left(v_reste, 200);
  END IF;

  RAISE NOTICE 'me26c retour : % lignes corrigées, % textes', v_lignes, v_total;
END
$retour_me26c$;
