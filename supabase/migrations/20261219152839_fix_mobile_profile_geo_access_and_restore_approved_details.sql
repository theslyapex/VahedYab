create policy "vahedyab_geo_provinces_public_read" on public.vahedyab_geo_provinces for select to anon, authenticated using (true);
create policy "vahedyab_geo_counties_public_read" on public.vahedyab_geo_counties for select to anon, authenticated using (true);
create policy "vahedyab_geo_cities_public_read" on public.vahedyab_geo_cities for select to anon, authenticated using (true);
