-- Run this once in the Supabase SQL editor, any time after schema.sql.
-- Adds two more admin-editable content types, same pattern as posts:
-- anyone can read, only the admin account can write.
--
-- site_links -> shown in the footer on every page (YouTube, Discord,
--   Bluesky, anything else — add as many as you want from /admin, no
--   code changes needed).
-- faqs -> shown on /faq.

create table if not exists site_links (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  url text not null,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table site_links enable row level security;

-- Links are meant to be public, so anyone can read the full list —
-- there's no draft/published distinction here, unlike posts and faqs.
create policy "Site links are public"
  on site_links for select
  using (true);

create policy "Admin can manage site links"
  on site_links for all
  using (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com')
  with check (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com');

create table if not exists faqs (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer text not null,
  published boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

alter table faqs enable row level security;

create policy "Published FAQs are public"
  on faqs for select
  using (published = true);

create policy "Admin can manage faqs"
  on faqs for all
  using (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com')
  with check (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com');
