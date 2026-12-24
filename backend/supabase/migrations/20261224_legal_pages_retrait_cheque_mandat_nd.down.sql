-- =============================================================================
-- Retour arrière de 20261224_legal_pages_retrait_cheque_mandat_nd.sql
-- Date      : 2026-12-24
-- Scope     : public.___legal_pages, colonne content de cgv, paiement et liv.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- Ignoré par le moteur (README) : à lancer à la main, dans une transaction.

DO $mandat_nd$
DECLARE
  v_avant integer;
  v_apres integer;
  v_rows  integer;
  r       record;
BEGIN
  CREATE TEMP TABLE nd_empreintes (alias text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd_empreintes (alias, avant, apres) VALUES
    ('cgv', 'bad4169e72bbb7e39da1054b0aa6753d', 'ff59043af9d2cbfdc10ed5316197039b'),
    ('paiement', 'bbb5f379928e060140fce1ac0d5eac23', 'c104d5028a89686be7523fcf6ca085a5'),
    ('liv', '4de5a15fb5a35de86b0faf730dbeb7b8', '9acce49018be085820db8d664ab3fee1');

  CREATE TEMP TABLE nd_phrases (alias text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd_phrases (alias, avant, apres) VALUES
    ('cgv', '<li>Virement bancaire</li>',
      E'<li>Chèque bancaire</li>\r\n<li>Virement bancaire</li>'),
    ('paiement', '<h3>🏦 Virement bancaire</h3>',
      E'<h3>📝 Chèque bancaire</h3>\r\n<p>Suite à la réception du chèque chez Automecanik.com, la commande sera validée. Un mail de confirmation vous sera envoyé.</p>\r\n\r\n<h3>🏦 Virement bancaire</h3>'),
    ('liv', E'1 à 3 jours ouvrés après l''expédition</li>\r\n  <li><strong>Traçabilité',
      E'24-48h (1 à 2 jours ouvrables) après départ de nos entrepôts</li>\r\n  <li><strong>Traçabilité'),
    ('liv', E'1 à 3 jours ouvrés après l''expédition</li>\r\n  <li><strong>Pratique',
      E'24-48h après départ de nos entrepôts</li>\r\n  <li><strong>Pratique');

  -- Lignes tenues jusqu'à la fin : rien ne change entre la garde et l'écriture.
  PERFORM 1 FROM public.___legal_pages WHERE alias IN (SELECT alias FROM nd_empreintes) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(p.content) = e.avant),
         count(*) FILTER (WHERE md5(p.content) = e.apres)
    INTO v_avant, v_apres
    FROM nd_empreintes e JOIN public.___legal_pages p USING (alias);

  IF v_apres = 3 THEN
    RAISE NOTICE 'mandat ND, retour arrière : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_avant <> 3 THEN
    RAISE EXCEPTION 'mandat ND, retour arrière : pages modifiées depuis le relevé (% sur 3 au texte attendu, % sur 3 déjà changées)',
      v_avant, v_apres;
  END IF;

  FOR r IN SELECT * FROM nd_phrases LOOP
    UPDATE public.___legal_pages
       SET content = replace(content, r.avant, r.apres)
     WHERE alias = r.alias;
  END LOOP;

  SELECT count(*) INTO v_rows
    FROM nd_empreintes e JOIN public.___legal_pages p USING (alias)
   WHERE md5(p.content) = e.apres;
  IF v_rows <> 3 THEN
    RAISE EXCEPTION 'mandat ND, retour arrière : % page au texte final, 3 attendues', v_rows;
  END IF;
END
$mandat_nd$;
