-- =============================================================================
-- Migration : pages légales, retrait du chèque et délai de livraison (mandat ND)
-- Date      : 2026-12-24
-- Scope     : public.___legal_pages (content de cgv, paiement et liv ; description
--             de paiement et de liv).
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : les CGV et la page « Modes de paiement » proposent le chèque, que le
-- site ne reçoit jamais. La page « liv » annonce 24-48h après le départ.
-- Décisions de Marwane du 24 déc. 2026 : retrait du chèque ; après l'expédition,
-- 1 à 3 jours ouvrés en France continentale, 3 à 5 jours ouvrés en Corse
-- (questions 175 et 176). Zone servie et port offert inchangés.
-- Fins de ligne \r\n en base, reprises telles quelles.
-- description (balise lue par Google) : celle de paiement perd « chèque, » ; celle
-- de liv prend les mêmes délais que la page. Sa phrase sur le port offert reste.
-- GARDE : refuse si le texte ou la description d'une des trois pages a changé
-- depuis le relevé (md5) ; relancée, ne fait rien.

DO $mandat_nd$
DECLARE
  v_avant integer;
  v_apres integer;
  v_rows  integer;
  r       record;
BEGIN
  CREATE TEMP TABLE nd_empreintes (alias text, avant text, apres text, desc_avant text, desc_apres text) ON COMMIT DROP;
  INSERT INTO nd_empreintes (alias, avant, apres, desc_avant, desc_apres) VALUES
    ('cgv', 'ff59043af9d2cbfdc10ed5316197039b', 'bad4169e72bbb7e39da1054b0aa6753d',
      'fd8a1e434d0842446d0d7ab1cf1b18e4', 'fd8a1e434d0842446d0d7ab1cf1b18e4'),
    ('paiement', 'c104d5028a89686be7523fcf6ca085a5', 'bbb5f379928e060140fce1ac0d5eac23',
      'c61e983bb53a2066f757197d26d7d05a', 'ab4c43f610a03bff0735b4f7d9f1ae78'),
    ('liv', '9acce49018be085820db8d664ab3fee1', '83517407048fdb6b840282f3b5df0683',
      'dc4859723cc9ce1d2454de0da4184500', 'd36f33e51e8952a2002eece3ab397800');

  CREATE TEMP TABLE nd_phrases (alias text, champ text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd_phrases (alias, champ, avant, apres) VALUES
    ('cgv', 'content', E'<li>Chèque bancaire</li>\r\n<li>Virement bancaire</li>',
      '<li>Virement bancaire</li>'),
    ('paiement', 'content', E'<h3>📝 Chèque bancaire</h3>\r\n<p>Suite à la réception du chèque chez Automecanik.com, la commande sera validée. Un mail de confirmation vous sera envoyé.</p>\r\n\r\n<h3>🏦 Virement bancaire</h3>',
      '<h3>🏦 Virement bancaire</h3>'),
    ('liv', 'content', E'24-48h (1 à 2 jours ouvrables) après départ de nos entrepôts</li>\r\n  <li><strong>Traçabilité',
      E'1 à 3 jours ouvrés en France continentale, 3 à 5 jours ouvrés en Corse, après l''expédition</li>\r\n  <li><strong>Traçabilité'),
    ('liv', 'content', E'24-48h après départ de nos entrepôts</li>\r\n  <li><strong>Pratique',
      E'1 à 3 jours ouvrés en France continentale, 3 à 5 jours ouvrés en Corse, après l''expédition</li>\r\n  <li><strong>Pratique'),
    ('paiement', 'description', '(3D Secure), chèque, virement', '(3D Secure), virement'),
    ('liv', 'description', 'Livraison Automecanik en 24-48h à domicile ou en point relais.',
      'Livraison Automecanik après l''expédition : 1 à 3 jours ouvrés en France continentale, 3 à 5 jours ouvrés en Corse. À domicile ou en point relais.');

  -- Lignes tenues jusqu'à la fin : rien ne change entre la garde et l'écriture.
  PERFORM 1 FROM public.___legal_pages WHERE alias IN (SELECT alias FROM nd_empreintes) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(p.content) = e.avant AND md5(p.description) = e.desc_avant),
         count(*) FILTER (WHERE md5(p.content) = e.apres AND md5(p.description) = e.desc_apres)
    INTO v_avant, v_apres
    FROM nd_empreintes e JOIN public.___legal_pages p USING (alias);

  IF v_apres = 3 THEN
    RAISE NOTICE 'mandat ND : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_avant <> 3 THEN
    RAISE EXCEPTION 'mandat ND : pages modifiées depuis le relevé (% sur 3 au texte attendu, % sur 3 déjà changées)',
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
  IF v_rows <> 3 THEN
    RAISE EXCEPTION 'mandat ND : % page au texte final, 3 attendues', v_rows;
  END IF;
END
$mandat_nd$;
