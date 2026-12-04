# Setup and deployment

## Supabase
1. Create a Supabase project.
2. Set the project URL and publishable key in `config.js` (the current project values are already configured in this copy).
3. Run `schema.sql` once in the Supabase SQL Editor.
4. Create the `school-gallery` Storage bucket and set it to public for public image viewing.
5. Create an administrator in Authentication > Users. Copy that user's UUID and run:
   `insert into public.site_admins (user_id) values ('YOUR-UUID');`
   Replace the placeholder with the real UUID.

## Hosting
Deploy the entire folder to a static host such as GitHub Pages, Netlify, or Cloudflare Pages. HTTPS is required for PWA/service-worker installation support. Keep every file in the same directory/root deployment.

## Install
- Android / Chrome: use the browser's Install app or Add to Home Screen option. The site may also show an Install App button when the browser supports its install prompt.
- iOS/iPadOS: open the site in Safari, tap Share, then Add to Home Screen.
- Windows/macOS desktop: in supported browsers, use the browser install icon/menu.

The service worker caches the core shell for basic offline access. Supabase-hosted dynamic content (new notices, resources, photos) still requires a connection to load/update.

## Notes
- The Supabase publishable/anon key is intended to be exposed in a browser; database policies/RLS must protect data.
- Never place a service-role key in `config.js`.
- The website does not include push notifications yet.


## Optional web push notifications
The website includes an opt-in notification control and an Edge Function source file at `supabase/functions/school-push/index.ts`. Push delivery requires one-time setup; GitHub Pages cannot send push notifications by itself.

1. Generate a VAPID key pair on your computer:
   `npx web-push generate-vapid-keys`
2. In `config.js`, set `VAPID_PUBLIC_KEY` to the generated **Public Key** (this public key is safe to publish).
3. In Supabase Dashboard → Project Settings → Edge Functions → Secrets, add:
   - `VAPID_PUBLIC_KEY` = generated public key
   - `VAPID_PRIVATE_KEY` = generated private key (**keep this secret; never commit it**)
   - `VAPID_SUBJECT` = `mailto:your-school-contact@example.com` (replace with a monitored school email)
4. Deploy the function from the repository root with the Supabase CLI:
   `supabase functions deploy school-push`
   Ensure the project's normal `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` secrets are available to Edge Functions (Supabase provides the first two; set the service-role key as a function secret if it is not already available).
5. Run `supabase/push-notifications.sql` in Supabase SQL Editor.
6. Publish a test notice from the staff dashboard. Users must tap **Enable notifications** on the website and grant browser permission first.

The Edge Function verifies the signed-in administrator before sending. Subscriptions are stored server-side; the private VAPID key and service-role key are never placed in the website. Push is supported only by browsers/platforms that implement Web Push (including installed iOS Home Screen web apps on supported iOS versions).


## Golden Jubilee campaign analytics
1. Run the file supabase/campaign-analytics.sql in the Supabase SQL Editor.
2. The campaign page records anonymous visits, photo downloads and share actions. A random browser identifier is stored locally to estimate unique browsers; it is not a name, email address or phone number.
3. Sign in to the website staff dashboard and open Campaign Stats. Use Refresh statistics to update the totals.
4. Photos are processed on the visitor's device and are not uploaded by campaign analytics.
