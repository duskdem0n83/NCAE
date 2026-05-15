# GitHub: new repository, push, and issues

Use this after your project works locally (Windows or Linux).

## 1. Create the repository on GitHub (once)

If **https://github.com/duskdemon83/NCAE** does not exist yet, either:

- Create it in the browser (**New repository** â†’ name `NCAE`, empty), or  
- From PowerShell (PAT with **`repo`** scope or permission to create repositories):

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
$env:GITHUB_TOKEN = "ghp_xxxxxxxx"
.\NCAE\trainer\scripts\create-github-ncae-repo.ps1
```

Then continue with **Â§2 Push**.

## 2. Push your local project (first time)

On **Windows PowerShell**:

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
git status
```

If you have not set `user.name` / `user.email` globally:

```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Add the remote (first time only):

```powershell
git remote add origin https://github.com/duskdemon83/NCAE.git
```

Rename the default branch to `main` if you want to match GitHubâ€™s default:

```powershell
git branch -M main
git push -u origin main
```

If GitHub created a README and `git push` is rejected, follow GitHubâ€™s instructions to **pull with rebase** first, or use a fresh empty repo.

## 3. Personal access token (HTTPS push)

GitHub may require a **token** instead of a password for HTTPS.

1. GitHub â†’ **Settings â†’ Developer settings â†’ Personal access tokens**.
2. Create a token with at least **repo** scope (classic) or fine-grained access to this repository with **Contents: Read/Write**.

When `git push` asks for a password, paste the **token**.

## 4. Bulk-create labels, milestones, and issues

On **Windows**, with a token that can create **issues** and **milestones** on that repo:

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
$env:GITHUB_TOKEN = "ghp_xxxxxxxx"   # or fine-grained PAT
.\NCAE\trainer\scripts\import-github-issues.ps1 -Owner "duskdemon83" -Repo "NCAE"
```

Dry run (no token required):

```powershell
.\NCAE\trainer\scripts\import-github-issues.ps1 -Owner "duskdemon83" -Repo "NCAE" -DryRun
```

Details and label names: **GitHub import** section in `docs/backlog.md`.

## 5. CI

This repo includes `.github/workflows/ci.yml`. After the first push to `main`, open the **Actions** tab on GitHub to confirm the workflow runs green.
