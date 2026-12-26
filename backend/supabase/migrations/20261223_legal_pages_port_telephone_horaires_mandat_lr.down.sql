-- =============================================================================
-- Retour arrière de 20261223_legal_pages_port_telephone_horaires_mandat_lr.sql
-- Date      : 2026-12-23
-- Scope     : public.___legal_pages (content ; description de contact et de liv)
--             public.___config (cnf_phone, cnf_phone_call)
--             et public.__marketing_brand_rules (delivery_claims, exact_wording).
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- Ignoré par le moteur (README) : à lancer à la main, dans une transaction.

DO $mandat_lr$
DECLARE
  v_tel      integer;
  v_tel_new  integer;
  v_phrases  integer;
  v_rows     integer;
  r          record;
BEGIN
  CREATE TEMP TABLE lr_phrases (alias text, champ text, avant text, apres text) ON COMMIT DROP;
  INSERT INTO lr_phrases (alias, champ, avant, apres) VALUES
    ('liv', 'description', 'Frais de port offerts dès 150€ d''achat en France métropolitaine, hors Corse.',
      'Frais de port offerts dès 100€ d''achat.'),
    ('liv', 'content', '<strong>Frais de port offerts</strong> dès 150€ d''achat en France métropolitaine, hors Corse (hors',
      '<strong>Frais de port offerts</strong> en France métropolitaine pour les commandes supérieures à 100€ (hors'),
    ('contact', 'content', 'Du lundi au vendredi, de 9h à 18h, et le samedi, de 9h à 13h',
      'Du lundi au vendredi, de 8h à 18h'),
    ('contact', 'content', '<strong>Lundi - Vendredi :</strong> 9h00 - 18h00',
      '<strong>Lundi - Vendredi :</strong> 8h00 - 18h00'),
    ('contact', 'content', E'<strong>Samedi :</strong> 9h00 - 13h00</li>\r\n  <li><strong>Dimanche :</strong> Fermé',
      '<strong>Samedi - Dimanche :</strong> Fermé'),
    ('cpuc', 'content', '(lundi au vendredi, 9h-18h ; samedi, 9h-13h)',
      '(lundi au vendredi, 8h-18h)'),
    ('ml', 'content', 'Lundi au vendredi de 09h00 à 18h00, samedi de 09h00 à 13h00',
      'Lundi au vendredi de 08h00 à 18h00'),
    ('us', 'content', 'du lundi au vendredi de 09h00 à 18h00 et le samedi de 09h00 à 13h00',
      'du lundi au vendredi de 08h00 à 18h00');

  -- Occurrences du numéro, écrit et composé, dans description et content.
  SELECT coalesce(sum(
           (length(t) - length(replace(t, '01 48 47 96 27', ''))) / length('01 48 47 96 27')
         + (length(t) - length(replace(t, '+33148479627', ''))) / length('+33148479627')), 0),
         coalesce(sum(
           (length(t) - length(replace(t, '01 77 69 58 92', ''))) / length('01 77 69 58 92')
         + (length(t) - length(replace(t, '+33177695892', ''))) / length('+33177695892')), 0)
    INTO v_tel, v_tel_new
    FROM (SELECT coalesce(description, '') || '|' || content AS t FROM public.___legal_pages) p;

  SELECT count(*) INTO v_phrases
    FROM lr_phrases f JOIN public.___legal_pages p USING (alias)
   CROSS JOIN LATERAL (SELECT CASE f.champ WHEN 'content' THEN p.content ELSE p.description END AS t) x
   WHERE length(x.t) - length(replace(x.t, f.avant, '')) = length(f.avant);

  IF v_tel = 0 AND v_tel_new = 31 AND v_phrases = 0 THEN
    RAISE NOTICE 'mandat LR : déjà fait, rien à changer';
    RETURN;
  END IF;
  IF v_tel <> 31 OR v_tel_new <> 0 OR v_phrases <> 8 THEN
    RAISE EXCEPTION 'mandat LR : pages modifiées depuis le relevé (numéro % sur 31, nouveau % sur 0, phrases % sur 8)',
      v_tel, v_tel_new, v_phrases;
  END IF;

  FOR r IN SELECT * FROM lr_phrases LOOP
    UPDATE public.___legal_pages
       SET content     = CASE r.champ WHEN 'content'     THEN replace(content, r.avant, r.apres)     ELSE content END,
           description = CASE r.champ WHEN 'description' THEN replace(description, r.avant, r.apres) ELSE description END
     WHERE alias = r.alias;
  END LOOP;

  UPDATE public.___legal_pages
     SET content     = replace(replace(content, '01 48 47 96 27', '01 77 69 58 92'), '+33148479627', '+33177695892'),
         description = replace(replace(description, '01 48 47 96 27', '01 77 69 58 92'), '+33148479627', '+33177695892')
   WHERE strpos(content, '01 48 47 96 27') > 0 OR strpos(content, '+33148479627') > 0
      OR strpos(coalesce(description, ''), '01 48 47 96 27') > 0;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 14 THEN
    RAISE EXCEPTION 'mandat LR : % pages touchées par le numéro, 14 attendues', v_rows;
  END IF;

  UPDATE public.___config
     SET cnf_phone = '01 48 49 78 69', cnf_phone_call = '+33148497869'
   WHERE cnf_phone = '01 48 47 96 27' AND cnf_phone_call = '+33148479627';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat LR : % ligne ___config touchée, 1 attendue', v_rows;
  END IF;

  UPDATE public.__marketing_brand_rules
     SET rule_value = jsonb_set(rule_value, '{exact_wording}', to_jsonb('Livraison gratuite des 150€'::text), false)
   WHERE rule_type = 'claims_policy' AND rule_key = 'delivery_claims' AND channel IS NULL
     AND rule_value->>'exact_wording' = 'Livraison gratuite dès 150€ en France métropolitaine, hors Corse';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat LR : % règle delivery_claims touchée, 1 attendue', v_rows;
  END IF;
END
$mandat_lr$;
