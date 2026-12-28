# Deploy Hum — free, start to finish

## 0. Accounts you need (all free)
GitHub · Supabase (supabase.com) · Vercel (vercel.com) · Google Cloud (console.cloud.google.com)

## 1. Supabase
1. New project (note the **Project URL** and the **anon public key**: Settings → API).
2. SQL Editor → paste all of `supabase.sql` → Run (safe to run again after updates).
3. Authentication → Providers → enable **Anonymous sign-ins** (for guests).
4. Keep this tab open: you'll enable Google in step 3 and set URLs in step 5.

## 2. YouTube API key
Google Cloud → create a project → APIs & Services → Library → enable **YouTube Data API v3** → Credentials → Create credentials → API key. Restrict it to YouTube Data API v3. (Free quota ≈ 100 searches/day.)

## 3. Google sign-in (OAuth)
1. Same Google Cloud project → APIs & Services → OAuth consent screen → External → fill app name + your email.
2. Scopes → add `…/auth/youtube.readonly` (needed only for "My playlists").
3. Test users → add the Google accounts that will use playlists (unverified apps are limited to 100 test users; public launch needs Google verification).
4. Credentials → Create credentials → OAuth client ID → Web application. Authorized redirect URI: `https://YOUR-PROJECT.supabase.co/auth/v1/callback` (shown in Supabase → Providers → Google).
5. Copy Client ID + Secret into Supabase → Providers → Google → Save.

## 4. Put the code on Vercel
1. Edit `public/index.html`: set `SUPABASE_URL` and `SUPABASE_ANON` near the top of the script.
2. Push the folder to a new GitHub repo.
3. Vercel → Add New → Project → import the repo → Framework preset **Other**, output directory `public` → Deploy.
4. Settings → Environment Variables: add `YOUTUBE_API_KEY`. Optional TURN relay (better voice on strict networks): sign up free at metered.ca and add `TURN_USERNAME` and `TURN_PASSWORD` (the username/password it gives you). If its dashboard shows a server address other than `standard.relay.metered.ca`, also add `TURN_HOST` with that address. Redeploy, then open `/api/ice` on your site and confirm you see `turn:` entries.

## 5. Connect the URLs
Supabase → Authentication → URL Configuration: Site URL = your Vercel URL; add it (and `https://YOUR-APP.vercel.app/**`) to Redirect URLs.

## 6. Test checklist
- Open on two devices: guest on one, Google on the other.
- Create a room with a password; join with a wrong password (should fail), then the right one.
- Hold the orb: the other device hears you and your tile grows.
- Search a song, queue it, reorder, remove; check lyrics and Karaoke.
- Host → Manage → switch off a guest's controls.
- Game tab: start a random round; try "Connect my YouTube playlists".
- Phone: Share → Add to Home Screen.

## Troubleshooting
- *No sound from others*: tap once anywhere (browser autoplay rule); add TURN keys.
- *Search error*: `YOUTUBE_API_KEY` missing or daily quota used.
- *Google login loops*: redirect URLs in step 5 don't match your deployed URL.
- *Mic prompt missing*: site must be https (Vercel is) and mic allowed in site settings.
