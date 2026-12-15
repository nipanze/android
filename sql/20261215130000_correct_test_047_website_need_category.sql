-- Correct seeded sample requests whose subject belongs to another category.
update public.needs_requests
set category = (select name from public.need_categories where slug = 'technology_digital'),
    category_slug = 'technology_digital',
    capability_slug = 'website_development',
    details = jsonb_build_object('system_type', 'Website development')
where title = '[TEST 047] Website setup for local cafe'
  and category_slug = 'business_professional_services'
  and specification like 'Need a simple mobile-friendly website with menu and contact details.%';

update public.needs_requests
set category = (select name from public.need_categories where slug = 'construction_building'),
    category_slug = 'construction_building',
    capability_slug = 'electrical_works',
    details = jsonb_build_object('project_type', 'Electrical inspection', 'project_size', 'Rental units')
where title like '[TEST %] Electrical inspection for rental units'
  and category_slug = 'business_professional_services'
  and specification like 'Need an electrician to inspect wiring and provide a safety report.%';

update public.needs_requests
set category = (select name from public.need_categories where slug = 'construction_building'),
    category_slug = 'construction_building',
    capability_slug = 'surveying_services',
    details = jsonb_build_object('project_type', 'Land survey', 'project_size', 'Family plot')
where title like '[TEST %] Land survey for family plot'
  and category_slug = 'business_professional_services'
  and specification like 'Looking for a licensed surveyor to mark plot boundaries.%';
