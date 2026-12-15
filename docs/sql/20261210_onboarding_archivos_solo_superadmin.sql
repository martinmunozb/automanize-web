-- Los archivos de las fichas de alta (logos, CIF, DNI, plantilla SEPA) solo los
-- lee el superadmin (panel-interno y SuperadminPanel del CRM). Antes cualquier
-- usuario autenticado de Nize/Seendy podía leer el bucket.

drop policy if exists authenticated_select_onboarding_archivos on storage.objects;

create policy authenticated_select_onboarding_archivos on storage.objects
  for select to authenticated
  using (bucket_id = 'onboarding-archivos' and public.is_superadmin());
