-- =============================================================================
-- Retour arrière de 20261224_legal_pages_cheque_livraison_capital_retours_mandat_nd.sql
-- Date      : 2026-12-24
-- Scope     : public.___legal_pages (content de cgv, cpuc, gcrg, liv, ml, paiement
--             et us ; description de paiement et de liv). Aucun DDL, aucun DELETE.
-- =============================================================================
-- Ignoré par le moteur (README) : à lancer à la main, dans une transaction.

DO $mandat_nd$
DECLARE
  v_avant integer;
  v_apres integer;
  v_rows  integer;
  r       record;
BEGIN
  CREATE TEMP TABLE nd_empreintes (alias text, avant text, apres text, desc_avant text, desc_apres text) ON COMMIT DROP;
  INSERT INTO nd_empreintes (alias, avant, apres, desc_avant, desc_apres) VALUES
    ('cgv', 'b1dcbe321e82fe0793a62a552f2fda1a', 'ff59043af9d2cbfdc10ed5316197039b',
      'fd8a1e434d0842446d0d7ab1cf1b18e4', 'fd8a1e434d0842446d0d7ab1cf1b18e4'),
    ('cpuc', 'dd58881346d818ec7fefc1235b8f5f44', '0da2d6e54ec0268766596f9b91fb19bf',
      '2b13c963b9126892e7ecb49737ac9eed', '2b13c963b9126892e7ecb49737ac9eed'),
    ('gcrg', '29f8defb6c6fcbf5bf94c3a6b98b5dfd', '2ed399e26ede2e72449bbd075bf88524',
      '42383f016cc3d9c3e9b3821729861b3c', '42383f016cc3d9c3e9b3821729861b3c'),
    ('liv', '379b33c534a2c5cd22263c0615fb0f72', '9acce49018be085820db8d664ab3fee1',
      '4ea3cd1683158e76c38612158de10e02', 'dc4859723cc9ce1d2454de0da4184500'),
    ('ml', '6158bf4399ad7c155300abfc0db06e61', 'f0d8354abaceb394d3e5b65a2015ca89',
      '8d4eac475606b539104882339ca9ae05', '8d4eac475606b539104882339ca9ae05'),
    ('paiement', 'bbb5f379928e060140fce1ac0d5eac23', 'c104d5028a89686be7523fcf6ca085a5',
      'ab4c43f610a03bff0735b4f7d9f1ae78', 'c61e983bb53a2066f757197d26d7d05a'),
    ('us', '053870ebab13dcb277d7fd0ebe8fd5e8', '0e311541101a96be60d5a674f2b32ecb',
      '785854c5842fd35b0e3d54314f3ff7b0', '785854c5842fd35b0e3d54314f3ff7b0');

  CREATE TEMP TABLE nd_phrases (alias text, champ text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd_phrases (alias, champ, avant, apres) VALUES
    ('cgv', 'content', E'<h3>3.1. Consigne</h3>\r\n<p>Certaines pièces sont vendues avec une consigne. Son montant est affiché avant le paiement et s''ajoute au prix de la pièce. Renvoyez-nous l''ancienne pièce dans les 30 jours après la réception de votre commande : nous vous remboursons la consigne en entier, par le moyen de paiement utilisé lors de la commande. Sans retour de l''ancienne pièce dans ce délai, la consigne n''est pas remboursée. Si vous annulez votre achat dans les 14 jours et renvoyez la pièce neuve, la consigne vous est aussi remboursée.</p>\r\n\r\n<h2>4. Commande</h2>',
      '<h2>4. Commande</h2>'),
    ('gcrg', 'content', E'<h3>Consigne</h3>\r\n<p>Certaines pièces sont vendues avec une consigne. Son montant est affiché avant le paiement et s''ajoute au prix de la pièce. Renvoyez-nous l''ancienne pièce dans les 30 jours après la réception de votre commande : nous vous remboursons la consigne en entier, par le moyen de paiement utilisé lors de la commande. Sans retour de l''ancienne pièce dans ce délai, la consigne n''est pas remboursée. Si vous annulez votre achat dans les 14 jours et renvoyez la pièce neuve, la consigne vous est aussi remboursée.</p>\r\n\r\n<h3>Procédure de retour</h3>',
      '<h3>Procédure de retour</h3>'),
    ('liv', 'content', E'<h3>Zones livrées</h3>\r\n<p>Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas en outre-mer.</p>\r\n\r\n<h3>Frais de livraison</h3>',
      '<h3>Frais de livraison</h3>'),
    ('cgv', 'content', 'livrés en France métropolitaine, en Corse et à Monaco',
      'livrés en France métropolitaine et en Corse'),
    ('cgv', 'content', 'Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas en outre-mer.',
      'Livraison en France métropolitaine et Corse.'),
    ('liv', 'content', 'France métropolitaine, Corse et Monaco</li>',
      'France métropolitaine et Corse</li>'),
    ('liv', 'content', 'dès 150€ d''achat en France métropolitaine et à Monaco, hors Corse',
      'dès 150€ d''achat en France métropolitaine, hors Corse'),
    ('cgv', 'content', 'au capital de 10 000 €',
      'au capital de 8.000 Euros'),
    ('cpuc', 'content', 'au capital de 10 000 €',
      'au capital de 8.000 Euros'),
    ('ml', 'content', 'Capital : 10 000 €',
      'Capital : 8.000 Euros'),
    ('us', 'content', 'au capital de 10 000 €',
      'au capital de 8.000 Euros'),
    ('cgv', 'content', '<li>Virement bancaire</li>',
      E'<li>Chèque bancaire</li>\r\n<li>Virement bancaire</li>'),
    ('cgv', 'content', E'<p>Vous disposez de 14 jours calendaires après réception pour changer d''avis, sans donner de motif. Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement la valeur qu''elle a perdue, jusqu''au prix entier si elle n''a plus aucune valeur. Cette déduction ne s''applique pas à une pièce défectueuse ni à une erreur de notre part. Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part.</p>\r\n<p>Renvoyez la pièce dans les 14 jours après nous avoir prévenus. Nous vous remboursons dans les 14 jours après votre demande, livraison standard comprise. Nous pouvons attendre d''avoir reçu la pièce ou la preuve de son envoi. Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.</p>',
      '<p>Vous disposez de 14 jours ouvrés à compter de la réception pour exercer votre droit de rétractation.</p>'),
    ('gcrg', 'content', E'<p>Vous disposez de 14 jours calendaires après réception pour changer d''avis, sans donner de motif. Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement la valeur qu''elle a perdue, jusqu''au prix entier si elle n''a plus aucune valeur. Cette déduction ne s''applique pas à une pièce défectueuse ni à une erreur de notre part. Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part.</p>\r\n<p>Renvoyez la pièce dans les 14 jours après nous avoir prévenus. Nous vous remboursons dans les 14 jours après votre demande, livraison standard comprise. Nous pouvons attendre d''avoir reçu la pièce ou la preuve de son envoi. Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.</p>',
      '<p>Vous disposez de <strong>14 jours</strong> à compter de la réception de votre commande pour exercer votre droit de rétractation.</p>'),
    ('gcrg', 'content', E'<h4>Bon de retour</h4>\r\n<p>Joignez le bon de retour au colis : votre remboursement ira plus vite.</p>',
      E'<h4>Conditions</h4>\r\n<ul>\r\n  <li>Le produit doit être en état neuf, non monté et sans trace d''utilisation</li>\r\n  <li>Le produit doit être retourné dans son emballage d''origine</li>\r\n  <li>Le bon de retour doit accompagner le colis</li>\r\n</ul>'),
    ('gcrg', 'content', E'<h4>Pièces électriques et électroniques</h4>\r\n<p>Les pièces électriques et électroniques suivent la même règle : ouvrir la boîte ne vous fait pas perdre votre droit de retour. Si la pièce a été montée ou abîmée, nous déduisons la valeur qu''elle a perdue.</p>\r\n<p>Cette déduction ne s''applique pas à une pièce défectueuse ni à une erreur de notre part.</p>',
      E'<h4>Exclusions</h4>\r\n<p>Les pièces électriques et électroniques ne sont ni reprises ni échangées après ouverture.</p>'),
    ('paiement', 'content', '<h3>🏦 Virement bancaire</h3>',
      E'<h3>📝 Chèque bancaire</h3>\r\n<p>Suite à la réception du chèque chez Automecanik.com, la commande sera validée. Un mail de confirmation vous sera envoyé.</p>\r\n\r\n<h3>🏦 Virement bancaire</h3>'),
    ('paiement', 'description', '(3D Secure), virement',
      '(3D Secure), chèque, virement'),
    ('liv', 'content', E'1 à 3 jours ouvrés en France continentale et à Monaco, 3 à 5 jours ouvrés en Corse, après l''expédition</li>\r\n  <li><strong>Traçabilité',
      E'24-48h (1 à 2 jours ouvrables) après départ de nos entrepôts</li>\r\n  <li><strong>Traçabilité'),
    ('liv', 'content', E'1 à 3 jours ouvrés en France continentale et à Monaco, 3 à 5 jours ouvrés en Corse, après l''expédition</li>\r\n  <li><strong>Pratique',
      E'24-48h après départ de nos entrepôts</li>\r\n  <li><strong>Pratique'),
    ('liv', 'description', 'Livraison à domicile ou en point relais : 1 à 3 jours ouvrés en France continentale, 3 à 5 en Corse, après l''expédition. Port offert dès 150 €, hors Corse.',
      'Livraison Automecanik en 24-48h à domicile ou en point relais. Frais de port offerts dès 150€ d''achat en France métropolitaine, hors Corse.');

  -- Lignes tenues jusqu'à la fin : rien ne change entre la garde et l'écriture.
  PERFORM 1 FROM public.___legal_pages WHERE alias IN (SELECT alias FROM nd_empreintes) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(p.content) = e.avant AND md5(p.description) = e.desc_avant),
         count(*) FILTER (WHERE md5(p.content) = e.apres AND md5(p.description) = e.desc_apres)
    INTO v_avant, v_apres
    FROM nd_empreintes e JOIN public.___legal_pages p USING (alias);

  IF v_apres = 7 THEN
    RAISE NOTICE 'mandat ND, retour arrière : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_avant <> 7 THEN
    RAISE EXCEPTION 'mandat ND, retour arrière : pages modifiées depuis le relevé (% sur 7 au texte attendu, % sur 7 déjà changées)',
      v_avant, v_apres;
  END IF;

  FOR r IN SELECT * FROM nd_phrases LOOP
    UPDATE public.___legal_pages
       SET content     = CASE r.champ WHEN 'content'     THEN replace(content, r.avant, r.apres)     ELSE content END,
           description = CASE r.champ WHEN 'description' THEN replace(description, r.avant, r.apres) ELSE description END
     WHERE alias = r.alias;
  END LOOP;

  SELECT count(*) INTO v_rows
    FROM nd_empreintes e JOIN public.___legal_pages p USING (alias)
   WHERE md5(p.content) = e.apres AND md5(p.description) = e.desc_apres;
  IF v_rows <> 7 THEN
    RAISE EXCEPTION 'mandat ND, retour arrière : % page au texte final, 7 attendues', v_rows;
  END IF;
END
$mandat_nd$;
