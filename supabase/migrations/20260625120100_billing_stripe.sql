-- ===========================================================================
-- Stripe billing: track each user's Stripe customer + subscription so the
-- webhook can map Stripe events back to a profile and flip `tier`.
--
-- Note: UPDATE on profiles.tier is already revoked from anon/authenticated
-- (migration 20260506182141), so only the service role (used by the
-- stripe-webhook function) can change a user's tier. That is exactly what we
-- want — tier is server-controlled, never client-settable.
-- ===========================================================================
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS stripe_customer_id     text,
  ADD COLUMN IF NOT EXISTS stripe_subscription_id text,
  ADD COLUMN IF NOT EXISTS subscription_status    text;

-- Fast lookup from a Stripe customer id (used by the webhook).
CREATE UNIQUE INDEX IF NOT EXISTS profiles_stripe_customer_idx
  ON public.profiles(stripe_customer_id)
  WHERE stripe_customer_id IS NOT NULL;

-- Keep the Stripe identifiers out of reach of the browser. Users still see
-- their own `tier` and `subscription_status`, but not the raw Stripe ids.
REVOKE SELECT (stripe_customer_id, stripe_subscription_id) ON public.profiles
  FROM anon, authenticated;
