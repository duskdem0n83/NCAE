# GitHub: new repository, push, and issues

Use this after your project works locally (Windows or Linux).

## 1. Create an empty repository on GitHub

1. Log in at [github.com](https://github.com).
2. **New repository** (green button or plus menu).
3. Choose the name **`NCAE`** (must match `https://github.com/duskdem0n83/NCAE`).
4. Leave **Add a README** unchecked if you already have a local repo to push.
5. Create the repository. GitHub will show you “push an existing repository” commands; you can follow those or the steps below.

## 2. Push your local project (first time)

On **Windows PowerShell** in your project folder (with or without `.venv`; `git` must be installed):

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
git status
```

This repository is published as **https://github.com/duskdem0n83/NCAE** with service subfolders under **`NCAE/`**.

If you have not set `user.name` / `user.email` globally:

```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

Add the remote (first time only):

```powershell
git remote add origin https://github.com/duskdem0n83/NCAE.git
```

Rename the default branch to `main` if you want to match GitHub’s default:

```powershell
git branch -M main
git push -u origin main
```

If GitHub created a README and `git push` is rejected, follow GitHub’s instructions to **pull with rebase** first, or use a fresh empty repo.

## 3. Personal access token (HTTPS push)

GitHub may require a **token** instead of a password for HTTPS.

1. GitHub → **Settings → Developer settings → Personal access tokens**.
2. Create a token with at least **repo** scope (classic) or fine-grained access to this repository with **Contents: Read/Write**.

When `git push` asks for a password, paste the **token**.

## 4. Bulk-create labels, milestones, and issues

On **Windows**, with a token that can create **issues** and **milestones** on that repo:

```powershell
cd 'C:\Users\duskd\Cursor-Projects\NCAE environment'
$env:GITHUB_TOKEN = "ghp_xxxxxxxx"   # or fine-grained PAT
.\NCAE\trainer\scripts\import-github-issues.ps1 -Owner "duskdem0n83" -Repo "NCAE"
```

Dry run (no token required):

```powershell
.\NCAE\trainer\scripts\import-github-issues.ps1 -Owner "duskdem0n83" -Repo "NCAE" -DryRun
```

Details and label names: **GitHub import** section in `docs/backlog.md`.

## 5. CI

This repo includes `.github/workflows/ci.yml`. After the first push to `main`, open the **Actions** tab on GitHub to confirm the workflow runs green.
