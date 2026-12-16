# Paste this into Claude Code (in VS Code, with this folder open)

```
Read CLAUDE.md first. Then help me deploy Tangerine Tower step by step.
After each phase, stop, tell me what you did in plain words, and wait for my OK.

Phase 1 – Tools
Check that git and the GitHub CLI (gh) are installed and that I'm logged in (gh auth status).
If something is missing, give me the PowerShell command to install it and let me run
"gh auth login" myself. Also make sure my git name and email are set.

Phase 2 – GitHub repository
Initialise git in this folder, make the first commit, then create a PUBLIC GitHub
repository called "tangerine-tower" under my account and push to main.

Phase 3 – GitHub Pages
Turn on GitHub Pages for the repo (main branch, root folder). Wait until the first
deploy finishes, give me the live URL, and check that the page loads.
Put the live URL into README.md.

Phase 4 – Supabase
Walk me through creating a free Supabase project (I'll do the clicking in the browser).
Have me run supabase/schema.sql in the SQL Editor.
Then ask me for the Project URL and the PUBLISHABLE key (starts with sb_publishable_).
Refuse any secret or service_role key. Put the two values in config.js only.

Phase 5 – Test locally
Start a local server, have me open the game, and confirm the leaderboard note says
"Shared leaderboard". I'll play once and save a score; help me check the row appears in
Supabase (Table Editor → scores).

Phase 6 – Ship it
Commit and push, wait for GitHub Pages to redeploy, and check the live site shows the
shared leaderboard.

Phase 7 – Teach me the update routine
Explain, in a few short steps, how I update the game from now on (including when I bring
a new index.html from Claude chat), and how to remove a bad score from the leaderboard.
```

## How updates work later
- Ask Claude Code for a change, or bring a new `index.html` from Claude chat and replace the old one. **Keep your `config.js`.**
- Claude Code tests it, commits and pushes. GitHub Pages updates the live site in a minute or two, for everyone.
