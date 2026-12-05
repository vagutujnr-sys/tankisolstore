CREATE FUNCTION public.get_public_app_metrics(_application_id uuid)
RETURNS TABLE (view_count bigint, install_click_count bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public
AS $$
  SELECT
    (SELECT count(*) FROM public.application_views WHERE application_id = _application_id),
    (SELECT count(*) FROM public.installation_events WHERE application_id = _application_id AND event_type = 'install_click')
  WHERE EXISTS (
    SELECT 1 FROM public.applications
    WHERE id = _application_id AND status = 'published'::public.app_status
  );
$$;

REVOKE ALL ON FUNCTION public.get_public_app_metrics(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_public_app_metrics(uuid) TO anon, authenticated;
COMMENT ON FUNCTION public.get_public_app_metrics(uuid) IS 'Returns only aggregate page views and install button clicks for a published app.';
