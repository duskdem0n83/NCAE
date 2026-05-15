# You see nothing on GitHub? Do this first

`git push` **cannot** create the repository for you. It must exist on GitHub **before** the first push.

## Option A â€” Website (fastest)

1. Open [New repository](https://github.com/new) while logged in as **duskdemon83**.
2. Repository name: **`NCAE`** (exact spelling, capital letters optional on GitHub but use this name).
3. Choose **Public**. Do **not** add README, .gitignore, or license (keep it **empty**).
4. Click **Create repository**.

Then in PowerShell:

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
git remote set-url origin https://github.com/duskdemon83/NCAE.git
git push -u origin main
```

When asked for a password, use a **[Personal Access Token](https://github.com/settings/tokens)** (not your GitHub password).

## Option B â€” Create via API (PowerShell)

Needs a token with permission to **create repositories**:

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
$env:GITHUB_TOKEN = "ghp_paste_your_token_here"
.\NCAE\trainer\scripts\create-github-ncae-repo.ps1
git push -u origin main
```

## After a successful push

Open: https://github.com/duskdemon83/NCAE â€” you should see the `NCAE/` folder (web-server, dns, mail, database, mikrotik-router, trainer) and `docs/`.

## Still "Repository not found"?

- Confirm the account in the URL matches your login (no typo in **duskdemon83**).
- Confirm the repository name is **`NCAE`** on GitHub.
- If the repo is under an **organization**, change `git remote set-url` to that org.
