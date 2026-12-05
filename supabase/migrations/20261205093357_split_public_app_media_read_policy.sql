DROP POLICY IF EXISTS "app media read" ON storage.objects;

CREATE POLICY "published app media public read"
ON storage.objects FOR SELECT TO anon
USING (
  bucket_id = 'app-media'
  AND public.is_published_app_media(storage.objects.name)
);

CREATE POLICY "app media authenticated read"
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'app-media'
  AND (
    owner_id = (SELECT auth.uid()::text)
    OR public.is_admin((SELECT auth.uid()))
    OR public.is_published_app_media(storage.objects.name)
  )
);
