-- Fiche de référence « Plaquette de frein » : la règle du rodage dit aussi de freiner à fond en cas d'urgence.
-- Date   : 2027-01-02. PRÉPARÉE, NON LANCÉE.
-- Retour : 20270102_seo_reference_plaquette_de_frein_rodage_urgence.down.sql, à la main.
-- Portée : public.__seo_reference, ligne 145 (gamme 402), colonne regles_metier, septième règle seule. Aucun DDL, aucun DELETE.
-- Garde  : empreinte de toute la colonne avant et après, sinon erreur et rien n'est écrit. Relance sans effet.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $ref145$
DECLARE
  v_md5 text;
BEGIN
  SELECT md5(regles_metier::text) INTO v_md5 FROM public.__seo_reference
   WHERE id = 145 AND pg_id = 402 AND slug = 'plaquette-de-frein' FOR UPDATE;
  IF v_md5 IS NOT DISTINCT FROM '6f3af2ad3510c4aaace0ebacc047cf35' THEN
    RAISE NOTICE 'ref145_rodage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_md5 IS DISTINCT FROM 'ef8ff2fa2c406b160a4e6dae87a2e165' THEN
    RAISE EXCEPTION 'ref145_rodage : état de départ différent ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_reference
     SET regles_metier = array_replace(regles_metier, 'Ne jamais freiner brutalement dans les 200 premiers km après montage : la phase de rodage est indispensable pour transfert thermique homogène garniture-disque.', 'Premières centaines de kilomètres après montage : suivez les consignes de rodage du constructeur et du fabricant des plaquettes, gardez plus de distance et évitez les freinages brusques inutiles. En cas d''urgence, freinez aussi fort que nécessaire.')
   WHERE id = 145 AND pg_id = 402 AND slug = 'plaquette-de-frein'
  RETURNING md5(regles_metier::text) INTO v_md5;
  IF v_md5 IS DISTINCT FROM '6f3af2ad3510c4aaace0ebacc047cf35' THEN
    RAISE EXCEPTION 'ref145_rodage : texte relu différent ; rien n''est écrit';
  END IF;
END
$ref145$;
