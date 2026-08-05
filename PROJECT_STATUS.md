# S.E.R Games website — project status

A handoff doc: what this project is, where everything lives, what's done, and
what's still open. Read this first if picking the project back up cold.

## What this is

The studio website for **S.E.R Games**, an independent studio based in
Bangladesh making apps and games. Static site + a small backend — email
signups and a devlog stored in a real database, no framework, no build step.

## Where everything lives

- **Code:** GitHub repo `sergamesbd/sergamesbd.github.io`
- **Working branch:** `claude/website-backend-setup-dz3fyk` — all changes
  happen here first, then get merged into `main` via a pull request
- **Live site:** deployed on **Vercel**, project `sergamesbd-github-io`
  (account `ser18`). Auto-deploys from `main` on every push — no manual
  deploy step needed once a change is merged
- **Second repo:** `sergamesbd/app-ads.txt` — currently just a README, not
  actively used for anything

## Architecture, in one paragraph

**Vercel** hosts the static pages and runs `api/subscribe.js` as a
serverless function — it's where your code executes. **Supabase** is the
database only — it stores signup emails (`subscribers` table) and devlog
posts (`posts` table); it doesn't serve any pages. The signup form talks to
`api/subscribe.js` (on Vercel), which writes to Supabase using a secret
service-role key that lives only in Vercel's environment variables, never
in the code. The devlog page talks to Supabase directly from the browser
using a public anon key, which is safe to expose because Supabase's
row-level security only lets it read posts marked `published = true`.

## What's built

| File | What it does |
|---|---|
| `index.html` | Homepage — hero, portfolio grouped into Apps (AgeCalc, WhenLast, Numboid) / Games (MPSC Warriors, Sphere Flyer) / Earlier titles (Ultimate Street Football 2023, SkyCraft), "in development" email signup, studio section |
| `about/index.html` | Full studio narrative — what's shipped, how the studio works, what's next |
| `admin/index.html` | Password-protected panel — create/edit/publish/delete devlog posts, view subscribers, no code needed. Locked to one Supabase Auth account |
| `devlog/index.html` | Devlog list, reads published posts live from Supabase |
| `api/subscribe.js` | Serverless function: validates + stores signup emails |
| `supabase/schema.sql` | Table definitions + row-level security policies |
| `supabase/admin_policies.sql` | Grants the one admin account access — already has the real admin email filled in |
| `supabase/seed_posts.sql` | Three real starter devlog posts (optional) |
| `404.html` | Custom not-found page |
| `robots.txt` | Allows all crawlers |
| `assets/logo.png`, `assets/styles.css` | Logo + shared stylesheet |
| `README.md` | Step-by-step Supabase + Vercel setup instructions, including admin panel setup |

## Status checklist

- [x] Site built, styled, QA'd (desktop + mobile, no console errors)
- [x] Deployed to Vercel — required setting **Framework Preset to "Other"**
      (Vercel misdetected it as Next.js from `package.json` alone and the
      build failed; see README for the fix)
- [x] PR #1 merged — initial site + backend
- [x] PR #2 merged — SEO meta tags, 404 page, robots.txt, seed devlog posts
- [x] PR #3 merged — real app portfolio (AgeCalc, WhenLast, Numboid),
      About page, admin panel, location + contact info in the footer
- [x] Real portfolio and location/contact facts verified against a
      compiled company profile (Aug 2026) — replaced earlier guesses
- [x] Admin panel built (`/admin`) — RLS policy already has the real
      admin email (`eahsanurrahman07@gmail.com`) filled in
- [ ] Supabase project created (user doing this manually)
- [ ] Real Supabase keys wired in: anon key into `devlog/index.html` AND
      `admin/index.html`, service-role key + URL into Vercel's
      Environment Variables
- [ ] `supabase/schema.sql`, then `supabase/admin_policies.sql`, then
      (optionally) `supabase/seed_posts.sql` — run in that order
- [ ] One Supabase Auth user created by hand for the admin account, and
      public signup turned off (README step 5)
- [ ] Custom domain (currently running on the default `*.vercel.app` address)
- [ ] GitHub repos made private (pending — see gotcha below before doing this)

Note: as of this update, changes get merged automatically once pushed —
no more waiting for a manual "Merge pull request" click.

## Known gotchas — don't relearn these the hard way

- **Vercel Framework Preset must stay "Other."** If it ever gets reset to
  Next.js, the build fails with "No Next.js version detected."
- **Making the GitHub repo private stops GitHub Pages.** This project no
  longer depends on GitHub Pages for the main site (Vercel handles that),
  but `app-ads.txt` at the repo root used to be served via Pages at
  `sergamesbd.github.io/app-ads.txt` for ad-network verification. It's now
  served via Vercel instead (same file, same root position) — but if any ad
  network or Play Console "Developer website" field still points at the old
  `sergamesbd.github.io` URL specifically, that needs updating to the new
  domain, or verification silently breaks.
- **No real secrets are committed anywhere in this repo.** The service-role
  key only ever goes into Vercel's environment variables. `.env.example`
  and the placeholder strings in `devlog/index.html` are not real keys.

## How to keep working on this

**Talk to Claude** (in a session with this repo attached) — describe what
you want changed, and it'll edit the code, commit, push to the working
branch, and (only when asked) open a pull request for you to merge.

**Or work on the files directly:**
1. Clone `sergamesbd/sergamesbd.github.io`
2. Edit files, commit, push to `claude/website-backend-setup-dz3fyk`
3. Open a pull request into `main` on GitHub — merging it triggers a Vercel
   deploy automatically

**To add a devlog post without touching any code:** Supabase dashboard →
**Table Editor** → `posts` table → insert a row with `title`, `body`,
`published = true`, `published_at` set to now. No SQL, no deploy needed —
it appears on `/devlog` immediately since that page reads live.

## Open questions / not yet decided

- Real screenshots/media for the games and apps (currently no visuals
  beyond the logo) — needs actual image files from the studio
