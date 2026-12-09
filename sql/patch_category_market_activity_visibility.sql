-- Hide loan activity from market-facing activity surfaces when Loans & Financing
-- is disabled for that listing's country. Apply after
-- patch_category_market_control.sql and patch_per_country_loan_forex_controls.sql.

BEGIN;

DO $$
BEGIN
  IF to_regprocedure('private.category_is_enabled_for_country(text,text)') IS NULL
     OR to_regclass('public.loan_requests') IS NULL
     OR to_regclass('public.loan_offers') IS NULL
     OR to_regclass('public.v_lender_offers') IS NULL
     OR to_regclass('public.v_user_marketplace_activity') IS NULL THEN
    RAISE EXCEPTION 'Apply the category market control and core loan activity schemas first.';
  END IF;
END;
$$;

-- Keep the established projection and grants while adding the market guard.
DO $$
DECLARE
  v_def TEXT;
BEGIN
  v_def := pg_get_viewdef('public.v_lender_offers'::regclass, true);
  IF v_def NOT ILIKE '%category_is_enabled_for_country%' THEN
    v_def := regexp_replace(v_def, ';\s*$', '');
    EXECUTE 'CREATE OR REPLACE VIEW public.v_lender_offers '
      || 'WITH (security_invoker = true) AS '
      || v_def
      || $filter$ WHERE EXISTS (
           SELECT 1 FROM public.need_categories category
           WHERE category.slug = 'financial_services'
             AND category.is_active
         )
         AND private.category_is_enabled_for_country(
           'financial_services', lr.country
         )$filter$;
  END IF;
END;
$$;

-- The dashboard still returns the user's row, but category activity counters
-- become zero when Loans & Financing is unavailable in that user's market.
CREATE OR REPLACE VIEW public.v_user_marketplace_activity
  WITH (security_invoker = true) AS
SELECT
  p.id AS user_id,
  p.full_name,
  p.country,
  p.account_status,
  COUNT(DISTINCT lr.id) FILTER (
    WHERE lr.borrower_id = p.id AND lr.status = 'active'
      AND EXISTS (SELECT 1 FROM public.need_categories c
                  WHERE c.slug = 'financial_services' AND c.is_active)
      AND private.category_is_enabled_for_country('financial_services', lr.country)
  ) AS active_requests,
  COUNT(DISTINCT lr.id) FILTER (
    WHERE lr.borrower_id = p.id AND lr.status = 'contracted'
      AND EXISTS (SELECT 1 FROM public.need_categories c
                  WHERE c.slug = 'financial_services' AND c.is_active)
      AND private.category_is_enabled_for_country('financial_services', lr.country)
  ) AS contracted_as_borrower,
  COUNT(DISTINCT lr.id) FILTER (
    WHERE lr.borrower_id = p.id AND lr.status = 'expired'
      AND EXISTS (SELECT 1 FROM public.need_categories c
                  WHERE c.slug = 'financial_services' AND c.is_active)
      AND private.category_is_enabled_for_country('financial_services', lr.country)
  ) AS expired_requests,
  COUNT(DISTINCT lo.id) FILTER (
    WHERE lo.lender_id = p.id AND lo.status = 'pending'
      AND EXISTS (SELECT 1 FROM public.need_categories c
                  WHERE c.slug = 'financial_services' AND c.is_active)
      AND private.category_is_enabled_for_country('financial_services', lr.country)
  ) AS pending_offers,
  COUNT(DISTINCT lo.id) FILTER (
    WHERE lo.lender_id = p.id AND lo.status = 'accepted'
      AND EXISTS (SELECT 1 FROM public.need_categories c
                  WHERE c.slug = 'financial_services' AND c.is_active)
      AND private.category_is_enabled_for_country('financial_services', lr.country)
  ) AS accepted_offers,
  s.plan AS subscription_plan,
  s.status AS subscription_status,
  s.expires_at AS subscription_expires_at,
  k.status AS kyc_status
FROM public.profiles p
LEFT JOIN public.subscriptions s ON s.user_id = p.id AND s.status = 'active'
LEFT JOIN public.kyc_verifications k ON k.user_id = p.id
LEFT JOIN public.loan_requests lr ON lr.borrower_id = p.id
LEFT JOIN public.loan_offers lo ON lo.lender_id = p.id
GROUP BY p.id, s.plan, s.status, s.expires_at, k.status;

COMMIT;
