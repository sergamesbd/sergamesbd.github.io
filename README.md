# S.E.R Games website

Static site + a small backend: a Vercel serverless function for email
signups, backed by a Supabase database. No build step — plain HTML/CSS/JS.

```
index.html            Homepage (hero, portfolio, "in development" signup, studio)
devlog/index.html     Devlog list, reads published posts from Supabase
devlog/post.html      Full devlog post page (linked from the list)
about/index.html      About page
admin/index.html      Password-protected panel: manage devlog posts + view signups
404.html              Custom not-found page
robots.txt            Allows all crawlers
assets/               Logo + shared stylesheet
api/subscribe.js      Serverless function: validates + stores signup emails
supabase/schema.sql        Table definitions + row-level security policies
supabase/seed_posts.sql    Optional starting devlog posts
supabase/admin_policies.sql  Grants the admin panel access (see step 5)
```

## 1. Create the Supabase project

1. Go to [supabase.com](https://supabase.com) and create a free account, then
   "New project". Pick any name/region and set a database password (save it
   somewhere safe — you won't need it day-to-day, Supabase manages the
   connection for you).
2. Once the project is ready, open **SQL Editor** in the left sidebar, paste
   in the contents of `supabase/schema.sql`, and run it. This creates:
   - `subscribers` — emails from the homepage signup form. Locked down: only
     the service role key can write to it, the public key has zero access.
   - `posts` — devlog entries. Public (anon) key can only read rows where
     `published = true`; writing still requires the service role key.
3. Open **Project Settings → API**. You'll need three values from here:
   - **Project URL**
   - **anon / public key**
   - **service_role key** (click "reveal" — keep this one secret, never put
     it in a file that gets committed or shipped to the browser)
4. Optional: also paste in `supabase/seed_posts.sql` and run it to start the
   devlog with three real posts instead of launching empty. Edit or delete
   any of them afterward from **Table Editor → posts**.

## 2. Wire the anon key into the devlog pages

Open **both** `devlog/index.html` and `devlog/post.html`, find these two
lines near the bottom of each, and replace them with your real Project URL
and anon key (same two values in both files):

```js
const SUPABASE_URL = 'REPLACE_WITH_YOUR_SUPABASE_URL';
const SUPABASE_ANON_KEY = 'REPLACE_WITH_YOUR_SUPABASE_ANON_KEY';
```

This is safe to commit — the anon key can only read posts you've marked
`published = true` in the database (enforced by the RLS policy in
`schema.sql`, not by this being secret). `admin/index.html` needs the same
two values too, if you've set up the admin panel (step 5).

To publish a devlog post later: Supabase dashboard → **Table Editor** →
`posts` → insert a row with `title`, `body`, `published = true`, and
`published_at` set to now.

## 3. Deploy to Vercel

1. Go to [vercel.com](https://vercel.com), sign up (GitHub login is easiest),
   and click **Add New → Project**.
2. Import the `sergamesbd/sergamesbd.github.io` GitHub repo. **Framework
   Preset must be set to "Other"** — Vercel sometimes guesses "Next.js" from
   `package.json` alone, which fails the build with "No Next.js version
   detected." This is a plain static site with a serverless function in
   `api/` — no build command needed either way.
3. Before deploying, open **Environment Variables** and add:
   | Name | Value |
   |---|---|
   | `SUPABASE_URL` | your Project URL |
   | `SUPABASE_SERVICE_ROLE_KEY` | your service_role key |

   These two power `/api/subscribe` server-side only — they're never sent to
   the browser, unlike the anon key above.
4. Click **Deploy**. Vercel gives you a `*.vercel.app` URL immediately; add
   your own domain later under **Project Settings → Domains** if you have
   one.

## 4. Test it

- Visit the deployed URL, submit the "Notify me" form, then check
  **Supabase → Table Editor → subscribers** — your email should be there.
- Visit `/devlog` — it should show "No posts yet" until you publish one.

## 5. Set up the admin panel (optional)

Lets you manage devlog posts and see signups from `/admin` — a real login,
not just a hidden URL — without writing SQL or touching the Supabase
dashboard day-to-day. One admin account only, created by hand; there's no
public signup form anywhere on the site.

1. In Supabase: **Authentication → Providers → Email** → turn **off** "Allow
   new users to sign up." This closes off the only other way an account
   could get created.
2. **Authentication → Users → Add user** → create the one account you'll
   log in with (your own email + a password you choose).
3. Open `supabase/admin_policies.sql`, replace both instances of
   `REPLACE_WITH_ADMIN_EMAIL` with that same email, then run it in the
   **SQL Editor**. This is what actually grants that one account access —
   step 2 alone doesn't give it any special permissions.
4. Open `admin/index.html`, and fill in the same two lines used in step 2
   above (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) — same values, same key.
   Same reasoning as the devlog page: safe to commit, because access is
   enforced by the RLS policies from step 3, not by this key being secret.
5. Visit `/admin`, log in with the account from step 2. From there: create,
   edit, publish/unpublish, and delete devlog posts, and see the full
   subscriber list — no code required for any of it going forward.

## Local development

There's no build step, so any static file server works, e.g.:

```
npx serve .
```

The `/api/subscribe` function only runs on Vercel (or via `vercel dev` if
you install the [Vercel CLI](https://vercel.com/docs/cli)) — a plain static
server won't execute it.
