-- MyVault database + private storage setup
-- Run this entire script in Supabase Dashboard > SQL Editor.
-- Important: never expose your service_role key in the website.

create extension if not exists pgcrypto;

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  created_at timestamptz not null default now(),
  unique(user_id, name),
  unique(id, user_id)
);

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category_id uuid,
  title text not null check (char_length(title) between 1 and 180),
  file_name text not null,
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0 and size_bytes <= 26214400),
  storage_path text not null unique,
  notes text not null default '',
  expiry_date date,
  is_favorite boolean not null default false,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint documents_category_owner_fk foreign key(category_id,user_id)
    references public.categories(id,user_id)
);

create index if not exists categories_user_idx on public.categories(user_id);
create index if not exists documents_user_created_idx on public.documents(user_id,created_at desc);
create index if not exists documents_user_category_idx on public.documents(user_id,category_id);
create index if not exists documents_expiry_idx on public.documents(user_id,expiry_date) where expiry_date is not null;

alter table public.categories enable row level security;
alter table public.documents enable row level security;

drop policy if exists "Users manage own categories" on public.categories;
create policy "Users manage own categories" on public.categories
for all to authenticated using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

drop policy if exists "Users manage own documents" on public.documents;
create policy "Users manage own documents" on public.documents
for all to authenticated using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

-- Private bucket. 25 MB maximum; allow common document formats only.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('vault-files','vault-files',false,26214400,
  array['image/jpeg','image/png','image/webp','image/heic','application/pdf',
        'text/plain','application/msword',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.ms-excel',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'])
on conflict (id) do update set public=false,file_size_limit=26214400;

drop policy if exists "Users upload to own folder" on storage.objects;
create policy "Users upload to own folder" on storage.objects
for insert to authenticated with check (
  bucket_id='vault-files' and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "Users read own files" on storage.objects;
create policy "Users read own files" on storage.objects
for select to authenticated using (
  bucket_id='vault-files' and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "Users update own files" on storage.objects;
create policy "Users update own files" on storage.objects
for update to authenticated using (
  bucket_id='vault-files' and (storage.foldername(name))[1] = (select auth.uid())::text
) with check (
  bucket_id='vault-files' and (storage.foldername(name))[1] = (select auth.uid())::text
);

drop policy if exists "Users delete own files" on storage.objects;
create policy "Users delete own files" on storage.objects
for delete to authenticated using (
  bucket_id='vault-files' and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Optional: seed default categories for each existing/new user.
-- This function runs only when called; signup trigger below seeds categories.
create or replace function public.seed_myvault_categories()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.categories(user_id,name) values
    (new.id,'NID Card'),(new.id,'Birth Certificate'),(new.id,'Educational Certificates'),
    (new.id,'Passport'),(new.id,'Personal Documents'),(new.id,'Photos & Images'),
    (new.id,'Other Documents'),(new.id,'Driving License'),(new.id,'Bank Documents'),
    (new.id,'Family Documents'),(new.id,'Medical Documents'),(new.id,'PDF Files'),
    (new.id,'Important Notes')
  on conflict (user_id,name) do nothing;
  return new;
end;
$$;

drop trigger if exists myvault_seed_categories on auth.users;
create trigger myvault_seed_categories after insert on auth.users
for each row execute procedure public.seed_myvault_categories();

-- Backfill defaults for accounts created before installing this script.
insert into public.categories(user_id,name)
select u.id,n.name from auth.users u
cross join (values
 ('NID Card'),('Birth Certificate'),('Educational Certificates'),('Passport'),
 ('Personal Documents'),('Photos & Images'),('Other Documents'),('Driving License'),
 ('Bank Documents'),('Family Documents'),('Medical Documents'),('PDF Files'),('Important Notes')
) as n(name)
on conflict (user_id,name) do nothing;
