# MAKNAI Beat Store — setup

The new store is prepared on the `feature/beat-store` branch. The existing live site on `main` has not been changed.

## 1. Create the backend
1. Create a Supabase project on the free plan.
2. In Supabase, open **SQL Editor** and run the contents of `supabase-setup.sql` after replacing every `YOUR_ADMIN_EMAIL` with the exact email you will use for the admin login.
3. In **Authentication → Users**, create the admin user with that email and a strong password. Keep the password private.
4. In **Project Settings → API**, copy the Project URL and the publishable/anon key.

## 2. Connect the website
In both `index.html` and `admin.html`, replace:
- `YOUR_SUPABASE_PROJECT_URL` with the Project URL
- `YOUR_SUPABASE_ANON_KEY` with the publishable/anon key

The publishable/anon key is intended for browser use; database and storage access is restricted by the SQL row/storage policies. **Never put a service-role/secret key in either HTML file.**

## 3. Publish
After the backend is connected and tested, merge this branch into `main`. GitHub Pages will then publish the beat store. Admin page: `/admin.html`.

## Current first-version limits
- Uploads are limited to 50 MB per file.
- Audio and cover files are stored in a public bucket so the public store can play them.
- This version supports publishing and deleting beats. Payment checkout, license delivery, editing existing beat metadata, and deleting the associated storage files are not implemented yet.
- Do not merge/publish until the Supabase project is configured and tested.
