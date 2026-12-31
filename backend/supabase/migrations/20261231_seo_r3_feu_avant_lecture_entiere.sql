-- =============================================================================
-- Migration : Feu avant, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 259, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_feu_avant_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_feu_avant_lecture_entiere$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_feu_avant_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_feu_avant_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('191', 'S4_DEPOSE', '653729757c19797e6644a96d54d59183', '15f8443a3fad5581a2cbba7ead949b99', 1,
     $sec_txt$- <b>Débranchez la batterie</b>.<br>$sec_txt$,
     $sec_txt$- Si le phare est au xénon, ne le démontez pas vous-même : il travaille sous haute tension et peut provoquer un choc électrique mortel. Confiez-le à un professionnel.<br>- Coupez le contact, éteignez les feux et laissez refroidir les ampoules.<br>- <b>Débranchez la batterie</b>.<br>$sec_txt$),
    ('192', 'S4_REPOSE', '92be62f97824ff7f584f8de9b1ae5f22', 'c6860d63bdcb6eae59a535474fed0185', 1,
     $sec_txt$si elles présentent un noircissement ou un filament cassé, remplacez-les avant la repose$sec_txt$,
     $sec_txt$feux éteints, batterie débranchée et ampoules froides, remplacez celles qui sont noircies ou dont le filament est cassé avant la repose$sec_txt$),
    ('192', 'S4_REPOSE', '92be62f97824ff7f584f8de9b1ae5f22', 'c6860d63bdcb6eae59a535474fed0185', 2,
     $sec_txt$<p>Une fois le feu avant neuf en main$sec_txt$,
     $sec_txt$<p><strong>Si le phare est au xénon, confiez sa dépose, le changement de l'ampoule, la repose et les contrôles à un professionnel. Les étapes suivantes ne concernent pas le xénon.</strong></p>
<p>Une fois le feu avant neuf en main$sec_txt$),
    ('192', 'S4_REPOSE', '92be62f97824ff7f584f8de9b1ae5f22', 'c6860d63bdcb6eae59a535474fed0185', 3,
     $sec_txt$ Un phare xénon ne s'adapte jamais à un circuit halogène sans kit de conversion.$sec_txt$,
     $sec_txt$ Ne changez pas de type de source lumineuse.$sec_txt$),
    ('conseil-259-S8-1771439249811', 'S8', 'e15a52085568a1413ebc24019e32342a', '330c3b804b1cc0b4b19bcc25537de497', 1,
     $sec_txt$Oui mais parfois complexe.$sec_txt$,
     $sec_txt$Oui pour un phare halogène, mais c'est parfois complexe. Non pour un phare au xénon : la haute tension peut tuer, confiez-le à un professionnel.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_feu_avant_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '259' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_feu_avant_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_feu_avant_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_feu_avant_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '259' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_feu_avant_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_feu_avant_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '259';
  END LOOP;
END
$sec_feu_avant_lecture_entiere$;
