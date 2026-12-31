-- Fiche de référence « Plaquette de frein » : la limite d'usure passe de 2 à 3 mm.
-- Date   : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée : public.__seo_reference, ligne 145 (gamme 402), quatre colonnes. Aucun DDL, aucun DELETE.
-- Raison : la fiche contredit la page conseils ; textes relus le 31 déc. 2026.
-- La page gamme lit la même colonne definition : aucune autre écriture n'est nécessaire.
-- Retour : 20261231_seo_reference_plaquette_de_frein_limite_3mm.down.sql, à la main.
-- Garde  : texte attendu exact, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref402_3mm$
DECLARE
  v_rows integer;
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.__seo_reference
     WHERE id = 145 AND pg_id = 402 AND slug = 'plaquette-de-frein'
       AND (length(definition)-length(replace(definition,'Changez les plaquettes dès qu''il reste moins de 3 mm de garniture. Si le constructeur demande de les changer plus tôt, suivez sa limite.','')))=136
       AND (length(takeaways[1])-length(replace(takeaways[1],'Changez-les dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande.','')))=98
       AND (length(common_questions->0->>'a')-length(replace(common_questions->0->>'a','Le kilométrage ne suffit pas. Faites contrôler l''état et l''épaisseur des garnitures. Changez les plaquettes dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande. En cas d''anomalie, faites vérifier les freins sans attendre.','')))=255
       AND position('Le critère de remplacement absolu est une épaisseur de garniture < 2 mm (support métallique bientôt en contact avec le disque).' in definition)=0
       AND position('Le seuil critique de remplacement est une épaisseur de garniture < 2 mm.' in takeaways[1])=0
       AND position('Le critère absolu reste l épaisseur résiduelle (< 2 mm = remplacement immédiat), pas le kilométrage.' in common_questions->0->>'a')=0
       AND key_specs->2->>'label' = 'Quand changer'
       AND key_specs->2->>'value' = 'moins de 3 mm de garniture'
       AND key_specs->2->>'note' = 'plus tôt si le constructeur le demande'
  ) THEN
    RAISE NOTICE 'ref402_3mm : déjà fait, rien à écrire';
    RETURN;
  END IF;

  UPDATE public.__seo_reference SET
    definition = replace(definition,'Le critère de remplacement absolu est une épaisseur de garniture < 2 mm (support métallique bientôt en contact avec le disque).','Changez les plaquettes dès qu''il reste moins de 3 mm de garniture. Si le constructeur demande de les changer plus tôt, suivez sa limite.'),
    takeaways[1] = replace(takeaways[1],'Le seuil critique de remplacement est une épaisseur de garniture < 2 mm.','Changez-les dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande.'),
    common_questions = jsonb_set(common_questions, '{0,a}', to_jsonb(replace(common_questions->0->>'a','Le critère absolu reste l épaisseur résiduelle (< 2 mm = remplacement immédiat), pas le kilométrage.','Le kilométrage ne suffit pas. Faites contrôler l''état et l''épaisseur des garnitures. Changez les plaquettes dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande. En cas d''anomalie, faites vérifier les freins sans attendre.'))),
    key_specs = jsonb_set(key_specs, '{2}', (key_specs->2) || jsonb_build_object(
      'label', 'Quand changer', 'value', 'moins de 3 mm de garniture', 'note', 'plus tôt si le constructeur le demande'))
   WHERE id = 145 AND pg_id = 402 AND slug = 'plaquette-de-frein'
     AND (length(definition)-length(replace(definition,'Le critère de remplacement absolu est une épaisseur de garniture < 2 mm (support métallique bientôt en contact avec le disque).','')))=127
       AND (length(takeaways[1])-length(replace(takeaways[1],'Le seuil critique de remplacement est une épaisseur de garniture < 2 mm.','')))=72
       AND (length(common_questions->0->>'a')-length(replace(common_questions->0->>'a','Le critère absolu reste l épaisseur résiduelle (< 2 mm = remplacement immédiat), pas le kilométrage.','')))=100
       AND position('Changez les plaquettes dès qu''il reste moins de 3 mm de garniture. Si le constructeur demande de les changer plus tôt, suivez sa limite.' in definition)=0
       AND position('Changez-les dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande.' in takeaways[1])=0
       AND position('Le kilométrage ne suffit pas. Faites contrôler l''état et l''épaisseur des garnitures. Changez les plaquettes dès qu''il reste moins de 3 mm de garniture, ou plus tôt si le constructeur le demande. En cas d''anomalie, faites vérifier les freins sans attendre.' in common_questions->0->>'a')=0
       AND key_specs->2->>'label' = 'Seuil de remplacement absolu'
       AND key_specs->2->>'value' = '< 2 mm de garniture restante'
       AND key_specs->2->>'note' = 'support bientôt en contact avec le disque';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'ref402_3mm : texte attendu absent ; rien n''est écrit';
  END IF;
END
$ref402_3mm$;
