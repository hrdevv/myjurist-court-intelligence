REVOKE SELECT ON TABLE public.claims FROM PUBLIC, anon, authenticated;
GRANT SELECT (id, session_id, type, text, confidence, support, review_status, warning, source_model, created_by, reviewed_by, reviewed_at, created_at, updated_at) ON TABLE public.claims TO authenticated;

CREATE OR REPLACE FUNCTION public.get_claim_review_notes(_claim_ids uuid[])
RETURNS TABLE (claim_id uuid, reviewer_note text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $function$
BEGIN
  IF auth.uid() IS NULL OR NOT public.has_review_role(auth.uid()) THEN
    RAISE EXCEPTION 'forbidden' USING ERRCODE = '42501';
  END IF;

  RETURN QUERY
  SELECT c.id, c.reviewer_note
  FROM public.claims AS c
  WHERE c.id = ANY(_claim_ids)
    AND private.can_access_session(c.session_id);
END;
$function$;

REVOKE ALL ON FUNCTION public.get_claim_review_notes(uuid[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_claim_review_notes(uuid[]) TO authenticated;

DROP POLICY IF EXISTS "Users can view audit logs for their cases" ON public.audit_logs;
CREATE POLICY "Users can view audit logs for their cases"
ON public.audit_logs FOR SELECT TO authenticated
USING (
  (actor_id = auth.uid() OR (case_id IS NOT NULL AND private.is_case_member(case_id)))
  AND (action <> 'claim.reviewed' OR public.has_review_role(auth.uid()))
);