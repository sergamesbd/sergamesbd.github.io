-- Run this after schema.sql to enable the admin panel (admin/index.html).
-- Replace REPLACE_WITH_ADMIN_EMAIL below with the one email address that
-- should be allowed to manage the site — then create exactly that user
-- under Authentication -> Users -> Add user in the Supabase dashboard.
--
-- Also do this once, in the dashboard (not SQL): Authentication -> Providers
-- -> Email -> turn OFF "Allow new users to sign up". The admin panel only
-- has a login form, not a signup form, on purpose — this closes the door
-- on anyone else creating an account, so the only way in is the one user
-- you create by hand.

-- Lets the matching authenticated user read, create, edit and delete any
-- post (drafts included) — separate from, and in addition to, the existing
-- "Published posts are public" policy that anonymous visitors use.
create policy "Admin can manage posts"
  on posts for all
  using (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com')
  with check (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com');

-- Lets the matching authenticated user view the subscribers list. Nobody
-- else can — the anon key still has zero access to this table, as before.
create policy "Admin can view subscribers"
  on subscribers for select
  using (auth.jwt() ->> 'email' = 'eahsanurrahman07@gmail.com');
