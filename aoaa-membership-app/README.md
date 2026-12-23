# AOAA Membership App — membership application step

This source is an update to the account-foundation PWA. It adds the member-facing coarse membership application and application-status screen.

## What this version adds
- A Membership page for signed-in users.
- Application fields for first name, last name and optional phone number; email comes from the signed-in account.
- Coarse membership categories and the agreed prices: Adult £45, Senior £25, Junior £5.
- New applications are saved as `submitted` in `public.membership_applications` with `requested_permits = ['coarse']`.
- Members can see whether their application is submitted, under review, approved or not approved.
- The member app reads the signed-in user's own row from `public.member_profiles` and their own application from `public.membership_applications`.
- Committee and administrator users get a link to the existing separate application-review portal.
- The app now reads staff role from the trusted Supabase `app_metadata.role` claim and uses `member_profiles`, matching the AOAA database rather than the older sample `profiles` table.

## Existing AOAA backend expected
This client update expects the AOAA Supabase database already to contain:
- `public.membership_applications`
- `public.member_profiles`
- the existing `public.review_membership_application(...)` RPC
- Row Level Security policies that allow applicants to insert and read only their own applications, and allow committee/administrators to review applications.

The live AOAA database was inspected before this client update. It already contains these objects and an application-review function. The separate review portal remains at `https://aoaa-admin-review.vercel.app`.

**Do not run `supabase/schema.sql` against the live AOAA project.** That file is an older, minimal account-foundation example and is not the complete AOAA production schema. Do not apply database changes or deploy this client to production without an authorised adult AOAA administrator reviewing the changes and the database access rules.

## Application behaviour
- Submitting an application does not take payment and does not activate a permit.
- Coarse membership is the only permit request included in this first application step.
- Trout, night and winter permits remain separate follow-on work because their sales windows and eligibility rules need to be applied at the time of sale.
- Life and committee memberships are not public application choices; complimentary membership requires club authorisation.
- The committee/administrator review process remains in the separate review portal. Approval creates a pending member record; it does not by itself activate a paid permit.

## Local development
1. Copy `.env.example` to `.env.local` and enter the AOAA Supabase project URL and public anon key.
2. Install dependencies with `npm install`.
3. Run `npm run dev`.
4. Test with a separate test member account, not a real member's account.

Only the public Supabase anon/publishable key belongs in the browser. Never put a service-role key, Stripe secret key or webhook signing secret in this project.

## Verification status
The TSX source passed a syntax-transpile check. A full Vite/TypeScript build could not be completed in this environment because the npm registry could not be reached to install dependencies. This source has not been deployed to production.
