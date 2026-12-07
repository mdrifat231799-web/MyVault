# MyVault — Personal Digital Vault

A bilingual, responsive personal document vault built with HTML, CSS and JavaScript, using Supabase Auth, Postgres and **private** Supabase Storage.

## Included features

- Email/password registration and sign-in
- Per-user database access protected by Row Level Security (RLS)
- Private file bucket with owner-folder Storage policies
- Upload multiple images, PDFs and common Office/text documents (25 MB per file)
- Mobile camera capture
- Default document categories plus custom categories
- Search, category filtering, sorting, favorites and metadata editing
- Image/PDF preview and short-lived signed download links
- Recycle bin, restore and permanent deletion
- English/Bangla interface, light/dark/system themes
- Installable PWA shell

## Important: this ZIP is deploy-ready source, not a live service

A live MyVault requires a Supabase project and a hosting destination. Those account-specific resources cannot be created or configured from this source package alone. Do not upload real identity or financial documents until you have completed setup and tested account isolation.

## Step 1 — Create the Supabase backend

1. Create a project at <https://supabase.com/>.
2. Open **SQL Editor** and run the complete `supabase.sql` file.
3. In **Project Settings → API**, copy the Project URL and the anon/publishable key.
4. Open `config.js` and replace the two placeholder values:

   ```js
   window.MYVAULT_CONFIG = {
     supabaseUrl: "https://YOUR-PROJECT.supabase.co",
     supabaseAnonKey: "YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY"
   };
   ```

5. In **Authentication → URL Configuration**, add the final website URL to the Site URL and Redirect URLs.
6. Choose the sign-up policy you want. For a single-person vault, create your account first, then disable public sign-ups in Supabase Auth settings. Existing users can continue signing in. If you need a second account later, create it through the Supabase dashboard/admin workflow.

The anon/publishable key is intended for browser use when RLS is correctly configured. **Never place a `service_role` or secret key in `config.js`, HTML, JavaScript, GitHub, or any public repository.**

## Step 2 — Test locally

Use a local web server (not `file://`):

```bash
python -m http.server 8080
```

Then open <http://localhost:8080>.

Test sign-up, email confirmation (if enabled), sign-in, upload, preview, download, edit, favorite, restore and permanent delete.

## Step 3 — Publish with GitHub Pages

1. Create a **private GitHub repository** if you do not want the frontend configuration file indexed in a public repo. (The anon key is public by design, but a private repository reduces unnecessary exposure of project metadata.)
2. Upload the project files and folders to the repository root. Keep `index.html` at the root.
3. In repository **Settings → Pages**, choose **Deploy from a branch**, select `main` and `/ (root)`, then save.
4. Wait for GitHub Pages to publish the site and copy the exact HTTPS URL.
5. Add that exact URL to Supabase **Authentication → URL Configuration**.
6. Open the live URL and repeat the full test checklist before storing real files.

You can also deploy the folder to Netlify or Cloudflare Pages. Keep the site on HTTPS.

## Security and data protection

- The SQL enables RLS on both tables and scopes records to `auth.uid()`.
- Storage is a private bucket. Storage policies restrict reads/writes/deletes to the signed-in user's UUID folder.
- File previews and downloads use short-lived signed URLs.
- Do not share passwords, email verification codes or signed URLs.
- Enable MFA on the Supabase account where available; use a unique strong password.
- Test with two separate accounts: each account must be unable to list, read, update or delete the other account's records/files.
- This project has not undergone an independent penetration test or formal security audit. Do not treat it as certified storage for highly sensitive records until professionally reviewed.

## Backup and reminders — current limitations

- Cloud Storage means files are stored online; it does **not** by itself guarantee an independent backup. Configure Supabase backups/PITR according to your plan and keep a separate encrypted backup. Available retention and backup features depend on the Supabase plan.
- Expiry dates appear in the dashboard's upcoming-expiry section (next 60 days). Automated email, SMS, browser push or scheduled reminders are **not** included.
- The recycle bin is a soft delete. Permanent deletion removes the Storage object and database row.
- Images and PDFs can be previewed in the app; other supported file types can be downloaded.
- Maximum file size is 25 MB per file.

## Project files

- `index.html` — application interface
- `styles.css` — responsive styling
- `app.js` — application logic
- `config.js` — Supabase URL and anon/publishable key placeholders
- `supabase.sql` — database, RLS, private bucket and default categories
- `manifest.webmanifest`, `sw.js`, `assets/icon.svg` — installable app shell
