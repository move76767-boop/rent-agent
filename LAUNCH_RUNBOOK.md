# Launch Runbook — Real-User Testing

This is the end-to-end checklist to take the-rent-agent from "audited" to "live
for your first real testers." Work top to bottom.

---

## A. What changed in this round

New/updated files in this bundle:

| File | Purpose |
|---|---|
| `.gitignore` | Now ignores `.env` (keeps `.env.example`) |
| `.env.example` | Committable env template; real secrets stay out of the repo |
| `supabase/migrations/20260625120000_consume_daily_chat.sql` | Restores the missing atomic chat-quota function |
| `supabase/migrations/20260625120100_billing_stripe.sql` | Adds Stripe columns to `profiles` |
| `supabase/migrations/20260625120200_seed_agents.sql` | Seeds all 12 agents (idempotent — won't overwrite your own rows) |
| `supabase/functions/create-checkout/` | Starts Stripe Checkout for a signed-in user |
| `supabase/functions/stripe-webhook/` | Activates/downgrades tier on Stripe events (only place tier changes) |
| `supabase/functions/customer-portal/` | Lets subscribers manage/cancel their plan |
| `supabase/config.toml` | Registers the three new functions |
| `src/routes/pricing.tsx` | "Go Pro/Premium" now starts real checkout |
| `src/routes/_authenticated.dashboard.tsx` | "Manage billing" / "Upgrade" button + post-checkout toast |

---

## B. One-time deploy

1. **Secrets** — set these in the right places (NOT in the repo):
   - Supabase function secrets: `ANTHROPIC_API_KEY` (or rely on `LOVABLE_API_KEY`), `RENTCAST_API_KEY`, `SYNC_SECRET`, and all the Stripe vars (see `STRIPE_SETUP.md`).
   - Cloudflare env vars: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` (+ `VITE_` copies for the build).
2. **Database**:
   ```
   supabase db push
   ```
   Confirm: `select count(*) from public.agents;` returns 12.
3. **Functions**:
   ```
   supabase functions deploy agent-chat
   supabase functions deploy create-checkout
   supabase functions deploy stripe-webhook
   supabase functions deploy customer-portal
   ```
4. **Stripe** — follow `STRIPE_SETUP.md` (products, price IDs, webhook endpoint).
5. **App** — deploy the frontend to Cloudflare (`bun run build` + `wrangler deploy`, or your existing Lovable/CF pipeline).

---

## C. Must-do BEFORE exposing to real users

These are the gaps the audit flagged that real users make non-optional:

- [ ] **AI keys verified.** Send one chat end-to-end and confirm a streamed
      reply. If you set `ANTHROPIC_API_KEY`, confirm the model id `claude-haiku-4-5`
      is valid for your account; otherwise it falls back to the Lovable gateway
      (which ties spend to Lovable). Decide which you want as primary.
- [ ] **Legal pages.** Add a Terms of Service, Privacy Policy, and an AI
      disclaimer ("RentAgent provides general information, not professional or
      legal housing advice"). For a US rental product this also means a short
      **Fair Housing** note — the AI must not steer by protected class. Link
      them in the footer and at signup.
- [ ] **RentCast terms.** Confirm your plan covers ~300 listings/sync and that
      redistributing their data to end users is permitted.
- [ ] **Support email** reachable from the app (even a simple mailto).

## D. Strongly recommended for a 100-user test

- [ ] **Error monitoring** (Sentry free tier) on the frontend + edge functions,
      so you see failures your testers hit.
- [ ] **Reminders actually send.** The `reminders` table exists but nothing
      delivers them yet — either wire an email job or hide the feature for now
      so testers don't expect alerts that never arrive.
- [ ] **Tighten CORS** from `*.lovable.app` to your real domain once you have it.
- [ ] **A way to comp a tester to Pro** without paying: in Stripe, create a
      100%-off coupon, or manually set `tier='pro'` for a test account via the
      Supabase dashboard (service role).

---

## E. Smoke test (run this exact path before inviting anyone)

1. Sign up with a fresh email → land on dashboard, tier shows FREE.
2. Open `/map` → all 12 agents render with avatars and sit on the map.
3. Open an agent → send a message → streamed reply arrives.
4. Send 6 messages on free tier → the 6th is blocked with the upgrade prompt
   (daily limit = 5).
5. Go to `/pricing` → "Go Pro" → Stripe test card `4242 4242 4242 4242` →
   redirected back to dashboard with the success toast.
6. Within a few seconds, dashboard tier flips to PRO (webhook fired).
7. Chat again → no daily limit. Dashboard shows "Manage billing" → opens the
   Stripe portal → cancel → tier returns to FREE.

If all 7 pass, you're ready for real testers.

---

## F. Deployment platform — verdict

Keep **Cloudflare Workers + Supabase**. It fits this app, scales past 100 users
cheaply, and there's no reason to switch. Remember it's a two-target deploy:
the app to Cloudflare, the edge functions to Supabase.
