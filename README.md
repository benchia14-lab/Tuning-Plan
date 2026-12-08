# Hydraulic Tuning Plan

A web app for producing hydraulic-services water tuning reports from BMS meter
data. It is deployed on Netlify as static files; projects live in Supabase.

## How it works

1. **Sign in** with your Microsoft work account (same Entra app registration as Axis Variations).
2. **Pick a state** (office) → **pick a project** → work on its tuning plan in the editor.
3. Everything you type is saved to Supabase automatically (every 10 seconds, on
   Ctrl+S, and when you go back to the project list). If two people save over
   each other, the second is told and chooses whose version to keep.
4. **Permissions** (top right on the home screen, administrators only) controls who
   can open the app, which states and projects they see, and whether they can edit
   (Editor) or only look and export (View only).

## Structure

| Path | What it is |
| --- | --- |
| `public/index.html` | **The app.** One self-contained file (Chart.js, jsPDF, SheetJS vendored inline). The home screens, Supabase access and Permissions screen are in the `hub-*` blocks at the bottom; the editor is the original tuning plan. |
| `public/app-config.js` | Sign-in settings (Entra client / tenant id). `signIn: false` turns sign-in off. |
| `public/auth.js`, `login.html/js`, `redirect.html/js`, `msal-browser.min.js` | Microsoft sign-in. |
| `public/sw.js`, `manifest.webmanifest`, icons | PWA ("Open in app"). |
| `supabase/htp_schema.sql` | Tables, policies and storage bucket the app uses (already applied). |
| `.export-version` | Counter for downloaded single-file builds. |

## Supabase

Project `jpodxbzhzgndujdaqldl` (shared with the other Axis apps). Tables:
`htp_projects` (one row per tuning plan, filed under a state, full plan in `snap`),
`htp_users` (permissions), `htp_settings`. Plans with heavy parts (action photos,
daily series) keep a light copy in the row and the full copy in the private
`htp-files` bucket. Deleting a project only marks it deleted; an administrator can
restore it from Permissions → Projects.

**Security note:** like Axis Variations, the app talks to Supabase with the public
(publishable) key, and the permission rules are applied by the app. They keep
people to what they have been given in the app, but they are not a database-level
lock. Do not treat them as protection against someone who deliberately bypasses
the app.

## Setting up permissions

Until somebody is an Administrator everything is open and the home screen says so.
Open **Permissions**, pick yourself and choose **Administrator** — that switches
permissions on. New people who sign in start with *No access* (changeable under
"Someone signing in for the first time") until you set them up.

## Sign-in redirect address

In the Entra app registration, under *Single-page application* redirect URIs, add
`https://<this site's address>/redirect.html`.

## Running locally

Serve `public/` with any static server, e.g. `python3 -m http.server -d public`.
On localhost sign-in is skipped; `?as=name@axis.com` pretends to be that person
(local only, never honoured on the deployed site).
