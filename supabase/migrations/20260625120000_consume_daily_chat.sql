-- ===========================================================================
-- consume_daily_chat: atomic per-user daily chat quota for the free tier.
--
-- This function is CALLED and GRANTed elsewhere (see edge function agent-chat
-- and migration 20260506175624) but was never actually created in a migration,
-- so a fresh `supabase db push` lacked it and the edge function silently fell
-- back to a slower optimistic-concurrency path. This restores the atomic RPC.
--
-- Returns one row: (allowed, tier, remaining).
--   - free tier: increments daily_chat_count, allowed=false once limit hit.
--   - pro/premium: always allowed, never increments.
--   - resets the 24h window when stale.
-- Mirrors the shape/semantics of public.consume_daily_draft.
-- ===========================================================================
CREATE OR REPLACE FUNCTION public.consume_daily_chat(_user_id uuid, _limit integer DEFAULT 5)
RETURNS TABLE(allowed boolean, tier text, remaining integer)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  p public.profiles%ROWTYPE;
  new_count integer;
  reset_at timestamptz;
BEGIN
  -- Row lock guarantees atomicity under concurrent requests.
  SELECT * INTO p FROM public.profiles WHERE id = _user_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN QUERY SELECT false, NULL::text, 0;
    RETURN;
  END IF;

  reset_at := p.daily_chat_reset_at;
  IF now() - reset_at > interval '24 hours' THEN
    p.daily_chat_count := 0;
    reset_at := now();
  END IF;

  -- Paid tiers: unlimited, no counting.
  IF p.tier <> 'free' THEN
    UPDATE public.profiles
      SET daily_chat_count = p.daily_chat_count, daily_chat_reset_at = reset_at
      WHERE id = _user_id;
    RETURN QUERY SELECT true, p.tier, _limit;
    RETURN;
  END IF;

  -- Free tier at/over limit: deny without incrementing.
  IF p.daily_chat_count >= _limit THEN
    UPDATE public.profiles SET daily_chat_reset_at = reset_at WHERE id = _user_id;
    RETURN QUERY SELECT false, p.tier, 0;
    RETURN;
  END IF;

  -- Free tier with budget: consume one.
  new_count := p.daily_chat_count + 1;
  UPDATE public.profiles
    SET daily_chat_count = new_count, daily_chat_reset_at = reset_at
    WHERE id = _user_id;

  RETURN QUERY SELECT true, p.tier, GREATEST(_limit - new_count, 0);
END;
$function$;

-- Only the service role (used by the edge function) may execute this.
REVOKE EXECUTE ON FUNCTION public.consume_daily_chat(uuid, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.consume_daily_chat(uuid, integer) TO service_role;
