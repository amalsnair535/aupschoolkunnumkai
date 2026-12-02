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
