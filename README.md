# For the Love: mood wall

A drifting, zoomable mood wall for the For the Love documentary series.
Static site, no build step: `index.html` + `config.js`. Frames and quotes are stored in Supabase.

## Use
- View: https://wall.forthelove.film
- Edit: https://wall.forthelove.film/#edit, then sign in with a @thebearwalk.com team account
- Presenting: F = full screen, P = play the 2-minute loop, Space = pause,
  Z / X (or - / +) = step back / in, scroll or pinch to zoom

## Setup
1. Supabase (tracker project): run `setup.sql` in the SQL editor.
2. Put the Project URL and anon key into `config.js`.
3. Push this folder to GitHub; import the repo in Vercel (Framework preset: Other, no build command).
4. In Vercel, add the domain wall.forthelove.film, then add the DNS record Vercel shows at Bluehost.

Team access is limited to emails ending in @thebearwalk.com (change it in `setup.sql`).
