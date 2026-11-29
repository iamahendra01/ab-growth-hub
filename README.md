# AB Social Media Growth Hub
Open `index.html` (or upload the folder to Vercel/Netlify/any static host). No build step.

**Demo logins** — Owner/Super Admin: `owner@abgrowthhub.com` / `Admin@12345` (change before launch). Member: `priya@demo.com` / `Demo@1234`.

## Included
All 22 pages (Home, About, How It Works, Features, Pricing, Sign Up, Login, Forgot Password, Dashboard, Feed, Submit Post, My Posts, Members, Discussions, Leaderboard, Notifications, Membership, Payment History, Help, Contact, Privacy, Terms) + Admin panel (users, suspend, roles, posts, reports, plans/pricing editor, categories, announcements, payments/refunds, analytics). Plans: Free ₹0 / Starter ₹299 / Professional ₹599 / Premium ₹999 (editable in Admin → plans).

## Demo mode vs production
Data currently lives in the browser (localStorage), so it is a working prototype, not shared between users. For production: run `supabase/schema.sql` in your Supabase project (tables + RLS + roles), replace the `D` data layer with `supabase-js` calls + Supabase Auth (email verification, password reset), set the owner's `role='superadmin'`, and add a Supabase Edge Function that creates Razorpay orders and verifies payment signatures (never trust the browser for payment). Set `CFG.razorpayKey` and load `https://checkout.razorpay.com/v1/checkout.js`.

## Files
`index.html` (page shell) · `css/styles.css` · `js/data.js` (config, demo data, helpers) · `js/views.js` (public + member pages) · `js/admin.js` (admin panel) · `js/actions.js` (signup, login, posts, payments…) · `js/app.js` (router) · `images/` (member photos).
