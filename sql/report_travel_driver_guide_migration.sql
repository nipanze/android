-- Read-only dry run for the later Driver-Guide to Tour Guide migration.
-- Run after the catalog patch on a development/staging project. Do not run the
-- migration UPDATE until the row-level report has been reviewed and approved.

-- Summary counts, including legacy assignments that have no tour evidence.
with legacy as (
  select pc.id as provider_capability_id,
         pc.user_id,
         pc.verification_level,
         coalesce(pc.metadata->'kind_ids', '[]'::jsonb) as kind_ids,
         coalesce(pc.metadata->'qualification_ids', '[]'::jsonb) as qualification_ids
  from public.provider_capabilities pc
  where pc.capability_slug = 'work_driver_guide'
     or pc.metadata->>'role_id' = 'driver_guide'
), classified as (
  select l.*,
         exists (
           select 1 from jsonb_array_elements_text(l.kind_ids) k(value)
           where k.value in ('wildlife_safari', 'cultural', 'city_tours', 'adventure')
         ) as has_explicit_tour_kind,
         exists (
           select 1 from jsonb_array_elements_text(l.kind_ids) k(value)
           where k.value in ('safari_vehicle', 'minibus')
         ) as has_vehicle_kind,
         exists (
           select 1 from jsonb_array_elements_text(l.kind_ids) k(value)
           where k.value = 'airport_transfers'
         ) as has_airport_transfers
  from legacy l
)
select count(*) as legacy_driver_guide_assignments,
       count(*) filter (where has_explicit_tour_kind) as with_explicit_tour_kind,
       count(*) filter (where has_vehicle_kind and not has_explicit_tour_kind)
         as vehicle_only_no_tour_evidence,
       count(*) filter (where has_airport_transfers) as with_airport_transfers,
       count(*) filter (where verification_level = 'provider_verified')
         as provider_verified_assignments
from classified;

-- Row-level review: no user profile/contact fields are selected. Qualification
-- claim states and evidence counts are needed to preserve verification.
with legacy as (
  select pc.id as provider_capability_id,
         pc.user_id,
         pc.verification_level,
         pc.verified_at,
         coalesce(pc.metadata->'kind_ids', '[]'::jsonb) as kind_ids,
         coalesce(pc.metadata->'qualification_ids', '[]'::jsonb) as qualification_ids
  from public.provider_capabilities pc
  where pc.capability_slug = 'work_driver_guide'
     or pc.metadata->>'role_id' = 'driver_guide'
)
select l.provider_capability_id,
       l.user_id,
       l.verification_level,
       l.verified_at,
       l.kind_ids as existing_vehicle_choices,
       l.qualification_ids as existing_qualification_choices,
       coalesce(claims.claims, '[]'::jsonb) as qualification_claims
from legacy l
left join lateral (
  select jsonb_agg(jsonb_build_object(
    'qualification_slug', c.qualification_slug,
    'status', c.status,
    'has_evidence', c.evidence_object_path is not null,
    'is_claimed', c.is_claimed
  ) order by c.qualification_slug) as claims
  from public.provider_role_qualification_claims c
  where c.provider_capability_id = l.provider_capability_id
    and c.role_slug = 'driver_guide'
) claims on true
order by l.provider_capability_id;

-- The current Driver-Guide catalog stores vehicle kinds only; it has no field
-- that proves whether the provider actually guides. Treat the vehicle-only
-- count as a review bucket, not as permission to claim a guide profile.
