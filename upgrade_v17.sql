alter table public.mathlab_items add column if not exists extra jsonb not null default '{}'::jsonb;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('mathlab-media','mathlab-media',true,10485760,array['image/png','image/jpeg','image/webp','image/gif','application/pdf']) on conflict(id) do nothing;
drop policy if exists "mathlab media read" on storage.objects;
create policy "mathlab media read" on storage.objects for select to anon,authenticated using(bucket_id='mathlab-media');
drop policy if exists "mathlab media upload" on storage.objects;
create policy "mathlab media upload" on storage.objects for insert to authenticated with check(bucket_id='mathlab-media' and public.is_teacher());
drop policy if exists "read mathlab items" on public.mathlab_items;
create policy "read mathlab items" on public.mathlab_items for select to anon,authenticated using(coalesce(extra->>'published','true')='true');
