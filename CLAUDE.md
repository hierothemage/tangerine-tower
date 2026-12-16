# Tangerine Tower — project notes for Claude Code

## What this is
A small browser game (Doodle Jump–style tower climb). Players pick **Brei** (a cream puppy with round glasses and a blue collar) or **Princess Gehl** (brown hair, pastel blue gown, tangerine sash) and climb to a castle balcony to find the other one. Motifs: tangerines (collectibles), spiders (hazards), white tissue flowers (springs and lives). Levels: level 1 is 100 m, each level after is 50 m taller. Art style: cute sticker style (dark outlines, flat colours, simple shading). Palette: pastel orange, pastel blue, cocoa brown. Music and sound effects are generated in the browser (Web Audio), no audio files.

The owner (Eumar) is learning to build, deploy, maintain and secure websites. Explain what each step does in plain words, go one step at a time, and wait for an OK before moving to the next phase. The owner uses **Windows** — give PowerShell commands.

## Files
| File | Purpose |
|---|---|
| `index.html` | The whole game: HTML, CSS, JavaScript and SVG art in one file. |
| `config.js` | Supabase Project URL + **publishable** key for the shared leaderboard. Empty values = leaderboard stays in each player's browser. |
| `supabase/schema.sql` | Creates the `public.scores` table and its Row Level Security rules. Run in the Supabase SQL Editor. |
| `README.md` | Short public description. |

## Rules
- **No build step, no frameworks, no npm packages.** It is a static site served by GitHub Pages. Keep it that way unless the owner asks otherwise.
- **Never overwrite `config.js`** when updating the game. The owner may drop in a new `index.html` from Claude chat; replace only that file.
- **Keys:** only the Supabase *publishable* key (`sb_publishable_...`) may go in `config.js`. It is public by design and protected by Row Level Security. If the owner ever pastes a **secret key** or **service_role** key, do not write it to any file or commit, and tell them to rotate it in Supabase.
- **Database security:** keep RLS enabled on `public.scores`. The `anon` role must only have SELECT and INSERT. Never grant UPDATE or DELETE to `anon`, never disable RLS. Any schema change goes into `supabase/schema.sql`, and the owner runs it in the SQL Editor.
- **Untrusted data:** names and numbers from the database are shown with `textContent` only, never as HTML. Keep it that way.
- The leaderboard must keep working offline: if Supabase can't be reached, it falls back to scores saved in the browser (`localStorage`).
- Ask before anything destructive or hard to undo: force-pushing, deleting branches or the repo, deleting database rows, changing GitHub Pages settings.

## Run locally
```powershell
python -m http.server 8000
```
Then open http://localhost:8000 . (Opening `index.html` directly also works, but a local server matches the live site better.)

## Deploy
- Hosting: **GitHub Pages**, from the `main` branch, root folder.
- Every push to `main` redeploys the site automatically (usually 1–2 minutes).
- Update flow: make the change → test locally → commit with a clear message → `git push` → check the live site.
