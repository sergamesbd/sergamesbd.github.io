-- Run this once in the Supabase SQL editor for your project.

-- Email signups from the "notify me" form on the homepage.
create table if not exists subscribers (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  source text default 'homepage',
  created_at timestamptz not null default now()
);

alter table subscribers enable row level security;
-- No policies are defined on purpose: the anon/public key gets zero access.
-- Only the /api/subscribe serverless function (using the service role key,
-- which bypasses RLS) can write to this table.

-- Devlog posts, written from the Supabase dashboard for now.
create table if not exists posts (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  body text not null,
  published boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now()
);

alter table posts enable row level security;

-- Public (anon key) may read only published posts. Writing still requires
-- the service role key (e.g. from the Supabase dashboard's table editor).
create policy "Published posts are public"
  on posts for select
  using (published = true);
