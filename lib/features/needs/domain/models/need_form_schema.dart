enum NeedFieldType { text, number, date, boolean }

class NeedFormField {
  const NeedFormField({
    required this.key,
    required this.label,
    required this.hint,
    this.helperText,
    this.type = NeedFieldType.text,
    this.isRequired = true,
    this.options,
  });

  const NeedFormField.text(
    this.key, {
    required this.label,
    required this.hint,
    this.helperText,
    this.isRequired = true,
    this.options,
  }) : type = NeedFieldType.text;

  const NeedFormField.number(
    this.key, {
    required this.label,
    required this.hint,
    this.helperText,
    this.isRequired = true,
    this.options,
  }) : type = NeedFieldType.number;

  const NeedFormField.date(
    this.key, {
    required this.label,
    required this.hint,
    this.helperText,
    this.isRequired = true,
    this.options,
  }) : type = NeedFieldType.date;

  const NeedFormField.boolean(
    this.key, {
    required this.label,
    this.hint = '',
    this.helperText,
    this.isRequired = false,
    this.options,
  }) : type = NeedFieldType.boolean;

  final String key;
  final String label;
  final String hint;
  final String? helperText;
  final NeedFieldType type;
  final bool isRequired;
  final List<String>? options;

  String get guidance {
    final helper = helperText?.trim();
    if (helper != null && helper.isNotEmpty) return helper;
    final fieldHint = hint.trim();
    if (fieldHint.isNotEmpty) {
      final examplePrefix = RegExp(r'^e\.g\.\s*', caseSensitive: false);
      if (examplePrefix.hasMatch(fieldHint)) {
        return 'For example, ${fieldHint.replaceFirst(examplePrefix, '')}';
      }
      return fieldHint;
    }
    return 'Select this if it applies to your request.';
  }
}

class NeedFormGuidance {
  const NeedFormGuidance({
    required this.titleHint,
    required this.specificationHint,
    required this.specificationHelper,
  });

  final String titleHint;
  final String specificationHint;
  final String specificationHelper;
}

class NeedFormPreset {
  const NeedFormPreset({
    required this.label,
    required this.title,
    required this.specification,
    this.specificationVariants = const [],
    this.details = const {},
    this.providerCapabilitySlug,
    this.budget,
    this.urgency,
  });

  final String label;
  final String title;
  final String specification;
  final List<String> specificationVariants;
  final Map<String, String> details;
  final String? providerCapabilitySlug;
  final int? budget;
  final String? urgency;
}

class NeedFormSchema {
  static String _canonicalCategorySlug(String slug) => switch (slug) {
        'photo_video_music_talent' => 'photo_video_talent',
        _ => slug,
      };

  static const Map<String, NeedFormGuidance> categoryGuidance = {
    'machinery_equipment': NeedFormGuidance(
      titleHint: 'Looking for [equipment needed]',
      specificationHint: 'Add machine or rental requirements not covered above',
      specificationHelper:
          'Mention required capacity, attachments, condition, or site constraints.',
    ),
    'business_professional_services': NeedFormGuidance(
      titleHint: 'e.g. I need an accountant for my small business',
      specificationHint:
          'Add any extra requirements not covered by the fields above',
      specificationHelper:
          'Mention required qualifications, relevant experience, or special constraints.',
    ),
    'transport_logistics': NeedFormGuidance(
      titleHint: 'I need transport for [cargo needed]',
      specificationHint: 'Add cargo or handling requirements not covered above',
      specificationHelper:
          'Mention fragile items, loading support, or special handling needs.',
    ),
    'procurement_sourcing': NeedFormGuidance(
      titleHint: 'Looking for [product or part needed]',
      specificationHint:
          'Add any other requirements not covered by the fields above',
      specificationHelper:
          'Include compatibility, quality standards, packaging, or acceptable alternatives.',
    ),
    'education_training': NeedFormGuidance(
      titleHint: 'e.g. I need help reaching a learning goal',
      specificationHint: 'Add learning requirements not covered above',
      specificationHelper:
          'Include learning goals, preferred teaching approach, or any constraints.',
    ),
    'travel_international': NeedFormGuidance(
      titleHint: 'e.g. I want help planning a December trip to Sweden',
      specificationHint: 'Add preferences or constraints not covered above',
      specificationHelper:
          'Mention travel preferences not covered above. Do not share passport numbers or private document details.',
    ),
    'construction_building': NeedFormGuidance(
      titleHint: 'e.g. Need a contractor to replace my house roof',
      specificationHint:
          'Add any extra requirements not covered by the fields above',
      specificationHelper:
          'Mention access constraints, finish preferences, or special site conditions.',
    ),
    'agriculture_agribusiness': NeedFormGuidance(
      titleHint: 'e.g. I need a maize harvester for my farm',
      specificationHint: 'Add farm, supply, or service requirements',
      specificationHelper:
          'Mention quality, delivery, production volume, or timing preferences.',
    ),
    'pets_animal_services': NeedFormGuidance(
      titleHint: 'e.g. I need a veterinarian for my dog',
      specificationHint: 'Add animal care requirements',
      specificationHelper:
          'Describe the animal, care needed, and any timing or handling requirements.',
    ),
    'technology_digital': NeedFormGuidance(
      titleHint: 'e.g. I want an online shop for my business',
      specificationHint: 'Add other requirements not covered above',
      specificationHelper:
          'Include important features, users or devices, and any constraints.',
    ),
    'marketing_promotion': NeedFormGuidance(
      titleHint: 'e.g. I need to promote my new product',
      specificationHint: 'Add campaign requirements not covered above',
      specificationHelper:
          'Include brand guidelines, campaign constraints, or success measures.',
    ),
    'events_production': NeedFormGuidance(
      titleHint: 'e.g. Looking for catering for a 200-guest gala',
      specificationHint: 'Add requirements not covered by the event fields',
      specificationHelper:
          'Include service details, setup, or special requests.',
    ),
    'music_video': NeedFormGuidance(
      titleHint: 'e.g. I need a videographer for a music video',
      specificationHint: 'Add creative or production requirements',
      specificationHelper:
          'Describe the concept, style, crew, equipment, or delivery needs.',
    ),
    'weddings_celebrations': NeedFormGuidance(
      titleHint: 'e.g. Looking to book a wedding photographer in Kampala',
      specificationHint: 'Add style or service requirements not covered above',
      specificationHelper:
          'Mention package preferences, setup needs, or special requests.',
    ),
    'energy_utilities': NeedFormGuidance(
      titleHint: 'e.g. I need a reliable power system for my site',
      specificationHint: 'Add power or water requirements not covered above',
      specificationHelper:
          'Include expected demand, usage patterns, or special site constraints.',
    ),
    'events_celebrations': NeedFormGuidance(
      titleHint: 'e.g. I need catering for a family celebration',
      specificationHint:
          'Add event requirements not covered by the fields above',
      specificationHelper:
          'Mention service details, setup, or special requests.',
    ),
    'photo_video_talent': NeedFormGuidance(
      titleHint: 'e.g. I need a photographer for a product launch',
      specificationHint:
          'Add style, skills, schedule, or usage rights not in your title',
      specificationHelper:
          'For talent bookings, include role-related skills, style, language, availability, and usage rights.',
    ),
    'beauty_fashion_styling': NeedFormGuidance(
      titleHint: 'e.g. I need a massage therapist for a wellness day',
      specificationHint: 'Add wellness or preparation preferences',
      specificationHelper:
          'Mention service style, duration, products, accessibility, or preferred setting.',
    ),
    'domestic_household': NeedFormGuidance(
      titleHint: 'e.g. I need help cleaning my home each week',
      specificationHint: 'Add household requirements not covered above',
      specificationHelper:
          'Mention routines, access needs, or household preferences.',
    ),
    'health_medical': NeedFormGuidance(
      titleHint: 'e.g. I need help arranging a dental appointment',
      specificationHint: 'Add care or access requirements not covered above',
      specificationHelper:
          'Share scheduling or accessibility needs. Avoid posting private medical records.',
    ),
    'traditional_cultural': NeedFormGuidance(
      titleHint: 'e.g. I need performers for a cultural celebration',
      specificationHint: 'Add cultural or event requirements',
      specificationHelper:
          'Mention traditions, program details, or participant needs.',
    ),
    'financial_services': NeedFormGuidance(
      titleHint: 'e.g. I want to compare business financing options',
      specificationHint: 'Add financial requirements not covered above',
      specificationHelper:
          'Mention timing, repayment preferences, or eligibility questions. Do not share account numbers.',
    ),
    'property_real_estate': NeedFormGuidance(
      titleHint: 'e.g. I am looking for a house to rent in [area]',
      specificationHint: 'Add property preferences not covered above',
      specificationHelper:
          'Mention property features, viewing preferences, or timing.',
    ),
  };

  static NeedFormGuidance guidanceForCategory(String slug) {
    return categoryGuidance[_canonicalCategorySlug(slug)] ??
        const NeedFormGuidance(
          titleHint: 'e.g. Briefly describe what you need',
          specificationHint: 'Add requirements not covered by the fields above',
          specificationHelper:
              'Mention special constraints, preferences, or expected outcomes.',
        );
  }

  static const Map<String, List<NeedFormPreset>> categoryPresets = {
    'education_training': [
      NeedFormPreset(
        label: 'Private tutor',
        providerCapabilitySlug: 'private_tutoring',
        title: 'I need a private tutor for [learner or learning goal]',
        specification:
            'My child is in Primary 5 and needs help with fractions and reading comprehension. I would like clear explanations, short practice exercises, and a progress update after each week.',
      ),
      NeedFormPreset(
        label: 'Tutor for a child',
        providerCapabilitySlug: 'private_tutoring',
        title: 'I need a tutor for my child',
        specification:
            'My child is 9 years old and needs patient support with reading and basic mathematics. Please use age-appropriate activities and share a short progress update after each lesson.',
      ),
      NeedFormPreset(
        label: 'School teacher',
        title: 'Our school needs a teacher for [class or learner group]',
        specification:
            'Our school needs a teacher for a class of 35 learners. The teacher should prepare weekly lesson plans, teach the national curriculum, and give a short learner progress report each month.',
      ),
      NeedFormPreset(
        label: 'School tutor',
        providerCapabilitySlug: 'private_tutoring',
        title: 'Our school needs a tutor for [class or learner group]',
        specification:
            'Our school needs extra mathematics support for 20 learners preparing for their end-of-term exams. Please include weekly practice and a simple way to track improvement.',
      ),
      NeedFormPreset(
        label: 'Lecturer',
        title: 'Our institution needs a lecturer for [learner group or level]',
        specification:
            'Our institution needs a lecturer to teach an introductory business course to diploma students. The work includes lesson preparation, assignments, marking, and learner feedback.',
      ),
      NeedFormPreset(
        label: 'Internship',
        providerCapabilitySlug: 'internship_placement',
        title: 'Looking for an internship in [field]',
        specification:
            'I am seeking an eight-week business administration internship with supervised office tasks, practical record-keeping experience, and feedback from a mentor.',
        details: {
          'preferred_format': 'In-person',
          'duration': '8 weeks',
          'schedule': 'Full-time',
        },
      ),
      NeedFormPreset(
        label: 'Online course',
        providerCapabilitySlug: 'online_classes',
        title: 'I want an online course for [learner or learning goal]',
        specification:
            'I want an online digital marketing course with short guided lessons, practical assignments, and a certificate when I complete the work.',
        details: {
          'preferred_format': 'Online',
          'schedule': 'Flexible',
        },
      ),
      NeedFormPreset(
        label: 'Exam preparation',
        providerCapabilitySlug: 'exam_preparation',
        title: 'I want to prepare for [exam or qualification]',
        specification:
            'I am preparing for my nursing entrance exam and want a weekly study plan, practice questions, and feedback on the topics I find difficult.',
        details: {
          'preferred_format': 'Either',
          'schedule': 'Weekends',
        },
      ),
      NeedFormPreset(
        label: 'Language lessons',
        providerCapabilitySlug: 'language_training',
        title: 'I want language lessons for [learner or learning goal]',
        specification:
            'I can hold a basic conversation and want to improve my listening and speaking for work. Please include conversation practice and simple exercises between lessons.',
        details: {
          'preferred_format': 'Online',
          'schedule': 'Flexible',
        },
      ),
      NeedFormPreset(
        label: 'Vocational training',
        providerCapabilitySlug: 'vocational_training',
        title: 'I need vocational training for [learner or team]',
        specification:
            'I want hands-on tailoring training, including supervised practice with sewing equipment and a final project that shows the skills I have learned.',
        details: {
          'preferred_format': 'In-person',
        },
      ),
      NeedFormPreset(
        label: 'Career mentorship',
        title: 'I want guidance to grow in [career or field]',
        specification:
            'I am early in my career and want monthly guidance on building experience, improving my CV, and preparing for interviews.',
        details: {
          'preferred_format': 'Online',
          'schedule': 'Flexible',
        },
      ),
      NeedFormPreset(
        label: 'Skills instructor',
        providerCapabilitySlug: 'professional_training',
        title: 'I need an instructor for [learner or team]',
        specification:
            'I want learners to complete practical exercises and demonstrate each skill in a final hands-on assessment.',
      ),
    ],
    'travel_international': [
      NeedFormPreset(
        label: 'Guided tour',
        providerCapabilitySlug: 'tour_packages',
        title: 'I want a guided tour of [destination]',
        specification:
            'I would like a relaxed half-day tour with time for photos and short walks. Please include a knowledgeable guide and tell me what activities are included.',
        details: {
          'travel_scope': 'Local tour',
          'purpose': 'Tourism',
        },
      ),
      NeedFormPreset(
        label: 'School trip van',
        title: 'I need a van for a school trip to [destination]',
        specification:
            'Our school is taking 35 students and 3 staff members from Kampala to Murchison Falls National Park for an educational day trip. We need passenger transport with seat belts and enough room for the group. Please confirm vehicle capacity, driver availability, pickup and return times, and space for bags.',
        specificationVariants: [
          'I am arranging a school visit for 28 students and 2 teachers from [pickup area] to [destination]. Please tell me how many passengers your van can carry, whether a driver is included, and what pickup and return times you can offer.',
          'Our class needs transport for a day trip to [destination] on [date]. We expect 32 students and 3 adults. Please share the available van capacity, safety features such as seat belts, and whether you can make the return trip.',
        ],
        details: {
          'travel_scope': 'Local tour',
          'destination_city': 'Murchison Falls National Park',
          'travellers': '38',
          'purpose': 'Tourism',
          'departure_city': 'Kampala',
          'tour_activities': 'Educational visit and nature walk',
        },
      ),
      NeedFormPreset(
        label: 'Visa help',
        providerCapabilitySlug: 'visa_assistance',
        title: 'Need help with a visa application',
        specification:
            'I am applying for a visitor visa and need help understanding the required documents, completing the application, and preparing for the appointment. Please explain each step clearly.',
        details: {
          'purpose': 'Tourism',
          'visa_type': 'Tourist visa',
        },
        urgency: 'Within 30 days',
      ),
      NeedFormPreset(
        label: 'Hajj package',
        providerCapabilitySlug: 'hajj_umrah',
        title: 'Looking for a Hajj package',
        specification:
            'I am travelling for Hajj and need help with visa guidance, flights, accommodation, transport between sites, and support with the pilgrimage schedule.',
        details: {
          'destination_country': 'Saudi Arabia',
          'destination_city': 'Makkah and Madinah',
          'travellers': '1',
          'purpose': 'Hajj',
          'visa_type': 'Hajj visa',
          'flexible_dates': 'true',
        },
        urgency: 'Within 30 days',
      ),
      NeedFormPreset(
        label: 'Umrah package',
        providerCapabilitySlug: 'hajj_umrah',
        title: 'I need an Umrah package',
        specification:
            'I am planning an Umrah trip and need visa guidance, flights, accommodation near the holy sites, local transport, and help understanding the trip schedule.',
        details: {
          'destination_country': 'Saudi Arabia',
          'destination_city': 'Makkah and Madinah',
          'travellers': '1',
          'purpose': 'Umrah',
          'visa_type': 'Umrah visa',
          'flexible_dates': 'true',
        },
        urgency: 'Within 30 days',
      ),
      NeedFormPreset(
        label: 'Flight package',
        providerCapabilitySlug: 'flight_tickets',
        title: 'I want to arrange flights and accommodation',
        specification:
            'I need help comparing flight times and accommodation options, then putting together a simple itinerary with time for sightseeing and rest.',
        details: {
          'travellers': '1',
          'purpose': 'Tourism',
          'flexible_dates': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Study abroad',
        providerCapabilitySlug: 'travel_documentation',
        title: 'Planning a study abroad trip',
        specification:
            'I have been accepted to study abroad and need help organizing travel documents, arrival-day instructions, and temporary accommodation for my first week.',
        details: {
          'purpose': 'Study',
          'visa_type': 'Student visa',
        },
      ),
      NeedFormPreset(
        label: 'Family visit',
        providerCapabilitySlug: 'travel_consultation',
        title: 'I need help planning an international family visit',
        specification:
            'I am arranging an international visit with my family and need help coordinating travel dates, accommodation, entry requirements, and transport after arrival.',
        details: {
          'purpose': 'Family visit',
          'flexible_dates': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Business trip',
        providerCapabilitySlug: 'travel_consultation',
        title: 'Looking for a business trip itinerary',
        specification:
            'I need a business trip plan that fits two meetings and one free afternoon. Please coordinate flight options, accommodation, and transport between appointments.',
        details: {
          'purpose': 'Business',
          'flexible_dates': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Medical travel',
        providerCapabilitySlug: 'travel_consultation',
        title: 'I want to travel abroad for medical care',
        specification:
            'I am travelling for scheduled medical appointments and need help coordinating travel dates, nearby accommodation, and transport that allows time to rest between visits.',
        details: {
          'purpose': 'Medical',
        },
      ),
      NeedFormPreset(
        label: 'Holiday trip',
        providerCapabilitySlug: 'travel_consultation',
        title: 'Planning a holiday abroad',
        specification:
            'I am planning a one-week holiday with a mix of sightseeing and rest days. Please suggest a practical itinerary and suitable travel and accommodation options.',
        details: {
          'purpose': 'Tourism',
          'flexible_dates': 'true',
        },
      ),
    ],
    'machinery_equipment': [
      NeedFormPreset(
        label: 'Equipment rental',
        title: 'I need [equipment needed] for a job site',
        specification:
            'I need reliable equipment for a two-week construction job. Please confirm the machine condition, included attachments, operator arrangements, and what happens if it needs repairs.',
        details: {
          'duration_days': '14',
          'operator_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Generator',
        providerCapabilitySlug: 'generator_hire',
        title: 'I want a [generator type and capacity]',
        specification:
            'I need a generator to keep our shop refrigerators, lights, and point-of-sale system running during outages. Please recommend a suitable capacity and explain setup and fuel use.',
        details: {
          'duration_days': '7',
          'operator_needed': 'false',
        },
      ),
      NeedFormPreset(
        label: 'Excavator',
        providerCapabilitySlug: 'excavator_hire',
        title: 'Looking for an excavator for [project or site]',
        specification:
            'I need an excavator for foundation digging and soil removal. Please confirm bucket options, operator availability, daily working hours, and maintenance support.',
        details: {
          'duration_days': '7',
          'operator_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Farm machinery',
        providerCapabilitySlug: 'tractor_hire',
        title: 'I want farm machinery for [field work or acreage]',
        specification:
            'I need a tractor and plough for preparing five acres before planting. Please confirm the implement options, operator availability, and working hours per day.',
        details: {
          'duration_days': '3',
          'operator_needed': 'true',
        },
      ),
    ],
    'business_professional_services': [
      NeedFormPreset(
        label: 'Accounting',
        providerCapabilitySlug: 'accounting_tax',
        title: 'I need an accountant for [bookkeeping, tax, or audit]',
        specification:
            'I need monthly bookkeeping for a small shop, including sales, expenses, bank reconciliation, and a simple report I can review each month.',
        details: {
          'service_type': 'Accounting / tax support',
          'deadline': 'End of this month',
          'deliverable': 'Completed filing and summary report',
        },
      ),
      NeedFormPreset(
        label: 'Legal docs',
        providerCapabilitySlug: 'legal_services',
        title: 'Looking for legal document support for [document type]',
        specification:
            'I need a service agreement reviewed for payment terms, cancellation conditions, responsibilities, and any unclear clauses. Please provide a plain-language summary of suggested changes.',
        details: {
          'service_type': 'Legal document review',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Reviewed documents and advice note',
        },
      ),
      NeedFormPreset(
        label: 'Tax filing',
        providerCapabilitySlug: 'accounting_tax',
        title: 'Need help with tax filing',
        specification:
            'I need help preparing and submitting this year’s business tax return. Please review my sales records, expense receipts, and prior filing before submission.',
        details: {
          'service_type': 'Tax filing',
          'deadline': 'End of this month',
          'deliverable': 'Completed tax return and filing confirmation',
        },
      ),
      NeedFormPreset(
        label: 'Business registration',
        providerCapabilitySlug: 'company_registration',
        title: 'I want help registering a [business type]',
        specification:
            'I am registering a small catering business. Please help prepare the registration forms, confirm the required supporting documents, and provide copies of the completed filings.',
        details: {
          'service_type': 'Business registration',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Completed registration and required documents',
        },
      ),
      NeedFormPreset(
        label: 'Contract review',
        providerCapabilitySlug: 'legal_services',
        title: 'Looking for legal support to review a [contract type]',
        specification:
            'I need a supplier contract checked for delivery obligations, payment terms, renewal conditions, and termination clauses. Please explain any risks in straightforward language.',
        details: {
          'service_type': 'Legal support',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Reviewed contract and summary of key risks',
        },
      ),
      NeedFormPreset(
        label: 'Business consulting',
        providerCapabilitySlug: 'business_consulting',
        title: 'I need a business consultant for [business challenge]',
        specification:
            'My small shop has many customers but few repeat purchases. I need practical recommendations for improving customer retention and a simple action plan my team can follow.',
        details: {
          'service_type': 'Business consulting',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Recommendations and an actionable plan',
        },
      ),
      NeedFormPreset(
        label: 'HR support',
        providerCapabilitySlug: 'hr_services',
        title: 'Looking for support with [hiring or HR need]',
        specification:
            'I need help writing a clear job description, screening applications, and preparing interview questions for a sales assistant role.',
        details: {
          'service_type': 'HR services',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Hiring plan or improved HR process',
        },
      ),
      NeedFormPreset(
        label: 'Engineering advice',
        title: 'Need an engineer for [discipline or project]',
        specification:
            'I need a structural engineer to review a proposed two-storey extension, check the drawings and load assumptions, and provide written recommendations before construction.',
        details: {
          'service_type': 'Engineering consulting',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Technical assessment and recommendations',
        },
      ),
      NeedFormPreset(
        label: 'Architectural design',
        title: 'I want an architect for [building or interior project]',
        specification:
            'I need concept drawings for a three-bedroom family home with good natural light, cross-ventilation, and an open kitchen and living area.',
        details: {
          'service_type': 'Architecture',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Concept design and drawing package',
        },
      ),
      NeedFormPreset(
        label: 'Business administration',
        title: 'Looking for help with [business administration task]',
        specification:
            'I need help organizing invoices, updating customer records, and preparing a weekly task list so our small office can find documents quickly.',
        details: {
          'service_type': 'Business administration',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Organized records and documented admin process',
        },
      ),
      NeedFormPreset(
        label: 'Project management',
        title: 'I need a project manager for [project type]',
        specification:
            'I need a project manager to coordinate a website launch across design, development, content, and review. Please maintain a task schedule and send a short progress update each week.',
        details: {
          'service_type': 'Project management',
          'deadline': 'Within 2 weeks',
          'deliverable': 'Project plan, schedule, and progress reporting',
        },
      ),
      NeedFormPreset(
        label: 'Driving school',
        providerCapabilitySlug: 'driving_school',
        title: 'I need driving lessons for [learner or licence class]',
        specification:
            'I want structured driving lessons with safe road practice, clear progress feedback, and preparation for the relevant driving test.',
        details: {
          'service_type': 'Driving School & Driver Training',
        },
      ),
    ],
    'transport_logistics': [
      NeedFormPreset(
        label: 'Cargo move',
        providerCapabilitySlug: 'cargo_transport',
        title: 'Looking for transport for [cargo needed]',
        specification:
            'I need a covered truck to move boxed household goods and two fragile appliances. Please secure the load and confirm when it has been collected and delivered.',
        details: const {},
      ),
      NeedFormPreset(
        label: 'Delivery run',
        providerCapabilitySlug: 'courier_delivery',
        title: 'I need delivery for [items needed]',
        specification:
            'I need three cartons and a small package collected, delivered without damage, and handed to the recipient with confirmation.',
        details: const {},
      ),
      NeedFormPreset(
        label: 'House move',
        providerCapabilitySlug: 'moving_services',
        title: 'Looking for help moving [household or office items]',
        specification:
            'I am moving a two-bedroom home with a sofa, beds, and fragile kitchen items. I need help loading, protecting the fragile items, and unloading everything carefully.',
      ),
      NeedFormPreset(
        label: 'Building materials',
        providerCapabilitySlug: 'bulk_delivery',
        title: 'I need transport for [building materials]',
        specification:
            'I need cement bags and steel bars delivered for a building project. Please keep the materials dry, secure the load, and unload them safely.',
      ),
      NeedFormPreset(
        label: 'Farm produce',
        providerCapabilitySlug: 'agricultural_transport',
        title: 'Looking for transport for [produce or livestock]',
        specification:
            'I need fresh tomatoes and leafy vegetables transported in ventilated crates to reduce bruising and heat damage. Please handle the produce carefully and deliver it promptly.',
      ),
      NeedFormPreset(
        label: 'Business deliveries',
        providerCapabilitySlug: 'courier_delivery',
        title: 'I need regular deliveries for [business or route]',
        specification:
            'Our shop needs weekday deliveries of packaged orders, with each parcel checked against a collection list and handed to the named recipient.',
      ),
    ],
    'procurement_sourcing': [
      NeedFormPreset(
        label: 'Bulk purchase',
        providerCapabilitySlug: 'bulk_procurement',
        title: 'Need [product] in bulk',
        specification:
            'I need 50 stainless-steel water bottles for staff use. Please confirm the material grade, leak-proof lids, and whether the bottles can be supplied in mixed colors.',
        details: {
          'quantity': '50 units',
        },
      ),
      NeedFormPreset(
        label: 'Hard-to-find part',
        providerCapabilitySlug: 'spare_parts',
        title: 'Looking for [part needed]',
        specification:
            'I need a replacement alternator for a Toyota Hilux. Please confirm the part number and compatibility with the vehicle model before supply.',
        details: {
          'quantity': '1 unit',
        },
      ),
      NeedFormPreset(
        label: 'Office equipment',
        providerCapabilitySlug: 'equipment_sourcing',
        title: 'I need [office equipment needed]',
        specification:
            'I need a heavy-duty office printer that supports network printing and duplex pages. Please include the condition, included accessories, and warranty details.',
        details: {
          'quantity': '1 unit',
        },
      ),
      NeedFormPreset(
        label: 'Building supplies',
        providerCapabilitySlug: 'bulk_procurement',
        title: 'Looking for [building supplies needed]',
        specification:
            'I need roofing sheets and timber for a small house. Please confirm the sheet gauge, timber dimensions, treatment, and whether equivalent grades are available.',
        details: {
          'quantity': '50 units',
        },
      ),
      NeedFormPreset(
        label: 'Safety supplies',
        providerCapabilitySlug: 'bulk_procurement',
        title: 'Need [safety supplies needed]',
        specification:
            'I need construction safety helmets, reflective vests, and gloves for a work crew. Please confirm available sizes and the safety standards each item meets.',
        details: {
          'quantity': '10 units',
        },
      ),
    ],
    'construction_building': [
      NeedFormPreset(
        label: 'Replace a roof',
        providerCapabilitySlug: 'roofing_services',
        title: 'I need a contractor for a roof replacement',
        specification:
            'The existing iron-sheet roof leaks in several places. I need the damaged sheets removed, a durable replacement installed, and the occupied rooms protected from dust and rain during the work.',
        details: {
          'project_type': 'Roofing',
          'project_scope':
              'Remove the old roof and install new roofing materials',
        },
      ),
      NeedFormPreset(
        label: 'Repair water pipes',
        providerCapabilitySlug: 'plumbing_services',
        title: 'Looking for a plumber to repair water pipes',
        specification:
            'A water pipe under the kitchen sink is leaking. I need the source identified, the damaged section replaced, and the area checked for leaks before the work is finished.',
        details: {
          'project_type': 'Plumbing',
          'project_scope': 'Find and repair leaks in the water supply pipes',
        },
      ),
      NeedFormPreset(
        label: 'Install electrical wiring',
        providerCapabilitySlug: 'electrical_works',
        title: 'Need an electrician for new wiring',
        specification:
            'I need new wiring, outlets, and light switches installed in two rooms. Please test each circuit and clearly label the breaker connections when finished.',
        details: {
          'project_type': 'Electrical',
          'project_scope':
              'Install wiring, outlets, and switches in the property',
        },
      ),
      NeedFormPreset(
        label: 'Paint a property',
        title: 'I want a painter for my property',
        specification:
            'I need the interior walls and ceilings repainted with a smooth, washable finish. Please prepare small cracks first and protect the floors and furniture while working.',
        details: {
          'project_type': 'Painting',
          'project_scope': 'Prepare and paint interior and exterior surfaces',
        },
      ),
    ],
    'agriculture_agribusiness': [
      NeedFormPreset(
        label: 'Veterinary care',
        title: 'I need a veterinary doctor for [animal or concern]',
        specification:
            'I have 12 goats with reduced appetite and coughing. I need an examination, treatment advice, and a vaccination plan for the rest of the herd.',
        details: {'agri_item': 'Veterinary care'},
      ),
      NeedFormPreset(
        label: 'Produce wholesaler',
        providerCapabilitySlug: 'produce_buyers',
        title: 'Looking for a wholesale buyer for [produce]',
        specification:
            'I have 800 kg of dried coffee beans ready for sale. I am looking for a wholesale buyer and can provide samples to confirm the quality grade.',
        details: {'agri_item': 'Wholesale produce buyer'},
      ),
      NeedFormPreset(
        label: 'Supply food produce',
        title: 'I need [produce] supplied to my school or hospital',
        specification:
            'Our school kitchen needs fresh beans, tomatoes, onions, and greens delivered twice each week. Produce should be clean, fresh, and packed in food-safe crates.',
        details: {'agri_item': 'Institutional produce supply'},
      ),
      NeedFormPreset(
        label: 'Lease farmland',
        title: 'Looking to lease land for [crop or farming activity]',
        specification:
            'I am looking for farmland to grow maize for two seasons. I need cultivable soil, access to water, and permission to build a temporary storage shed.',
        details: {'agri_item': 'Farmland lease'},
      ),
      NeedFormPreset(
        label: 'Farm tour or expo',
        providerCapabilitySlug: 'farm_services',
        title: 'I want to arrange an agriculture tour or expo for [group]',
        specification:
            'Our school agriculture club is planning a one-day farm learning visit for 30 students. We would like a crop-growing demonstration, livestock-care session, and time for questions.',
        details: {'agri_item': 'Agriculture tours and expos'},
      ),
      NeedFormPreset(
        label: 'Farm inputs',
        providerCapabilitySlug: 'seeds_inputs',
        title: 'I need [farm input] for my farm',
        specification:
            'I need certified maize seed, bean seed, and suitable fertilizer for the next planting season. Please include application instructions and product labels.',
        details: {
          'agri_item': 'Seeds / fertilizer / chemicals',
          'volume_or_acres': 'For 5 acres',
        },
      ),
      NeedFormPreset(
        label: 'Harvester',
        providerCapabilitySlug: 'farm_services',
        title: 'Looking for farm machinery to hire',
        specification:
            'I need a combine harvester for maize harvesting. Please confirm the machine capacity, operator experience, daily working hours, and crop-loss prevention measures.',
        details: {
          'agri_item': 'Combine harvester hire',
          'volume_or_acres': '10 acres',
        },
      ),
      NeedFormPreset(
        label: 'Irrigation',
        providerCapabilitySlug: 'irrigation_services',
        title: 'I want irrigation equipment for [crop or acreage]',
        specification:
            'I want drip irrigation for a five-acre vegetable plot. The system should include filters, main lines, drip lines, and a simple guide for daily operation.',
        details: {
          'agri_item': 'Irrigation equipment',
          'volume_or_acres': 'For 5 acres',
        },
      ),
      NeedFormPreset(
        label: 'Livestock feed',
        title: 'Looking for feed for [animal type]',
        specification:
            'I need dairy feed for 50 cattle, including a balanced ration for lactating cows. Please list ingredients, feeding guidance, and storage instructions.',
        details: {
          'agri_item': 'Livestock feed',
          'volume_or_acres': 'For 50 animals',
        },
      ),
      NeedFormPreset(
        label: 'Pest control',
        title: 'Need crop spraying for [crop or acreage]',
        specification:
            'I need safe treatment for fall armyworm in my maize crop. Please identify the recommended product, protective equipment, re-entry time, and application steps.',
        details: {
          'agri_item': 'Crop spraying / pest control',
          'volume_or_acres': 'For 5 acres',
        },
      ),
      NeedFormPreset(
        label: 'Tractor hire',
        providerCapabilitySlug: 'farm_services',
        title: 'I need a tractor for [farm task]',
        specification:
            'I need a tractor with a plough to prepare five acres before planting. Please confirm the implement type, operator availability, and expected work time.',
        details: {
          'agri_item': 'Tractor / farm implement hire',
          'volume_or_acres': '10 acres',
        },
      ),
      NeedFormPreset(
        label: 'Find a produce buyer',
        providerCapabilitySlug: 'produce_buyers',
        title: 'I need a buyer for [crop or produce]',
        specification:
            'I have 50 bags of dry beans ready for sale. Please share the quality and moisture standards you accept, how grading works, and whether you collect from farms.',
        details: {
          'agri_item': 'Buyer for farm produce',
          'volume_or_acres': '50 bags',
        },
      ),
    ],
    'pets_animal_services': [
      NeedFormPreset(
        label: 'Veterinary care',
        title: 'I need veterinary care for my [animal]',
        specification:
            'Please examine my animal and explain the recommended treatment, costs, and any follow-up care. I can share more details about the symptoms and arrange a suitable visit.',
        details: {
          'animal_type': 'Dogs',
        },
      ),
      NeedFormPreset(
        label: 'Pet grooming',
        title: 'I need grooming for my [animal]',
        specification:
            'I am looking for gentle grooming for my pet. Please let me know what is included, how long it takes, what I should bring, and your available times.',
        details: {
          'animal_type': 'Dogs',
        },
      ),
      NeedFormPreset(
        label: 'Pet boarding',
        title: 'I need boarding for my [animal]',
        specification:
            'I need safe boarding for my pet from [dates]. Please describe sleeping arrangements, feeding and exercise routines, supervision, and any vaccination requirements.',
        details: {
          'animal_type': 'Dogs',
        },
      ),
      NeedFormPreset(
        label: 'Pet training',
        title: 'I need training for my [animal]',
        specification:
            'I am looking for patient, humane training for my pet. Please describe your approach, session length, experience, and how I can reinforce the training at home.',
        details: {
          'animal_type': 'Dogs',
        },
      ),
    ],
    'technology_digital': [
      NeedFormPreset(
        label: 'Website',
        providerCapabilitySlug: 'website_development',
        title: 'I want a [type of website] for my business',
        specification:
            'I need a mobile-friendly website for my bakery with a menu, photo gallery, opening hours, and a WhatsApp order button. Please show me how to update the menu after launch.',
        details: {
          'deliverables': 'Website, domain setup, contact form',
          'timeline': '4 weeks',
        },
      ),
      NeedFormPreset(
        label: 'Mobile app',
        providerCapabilitySlug: 'mobile_app_development',
        title: 'Need a mobile app for [purpose]',
        specification:
            'I need an Android app where customers can create accounts, browse products, place orders, and receive updates. I also need an admin view to manage products and orders.',
        details: {
          'deliverables': 'Android app, admin portal, launch support',
          'timeline': '8 weeks',
        },
      ),
      NeedFormPreset(
        label: 'IT support',
        providerCapabilitySlug: 'it_support',
        title: 'I need help with [computer or network issue]',
        specification:
            'Our office computers keep disconnecting from the shared printer and internet. Please check the router and five computers, restore reliable connections, and explain what caused the problem.',
        details: {
          'deliverables': 'Diagnosis, repair, and recommended next steps',
        },
      ),
      NeedFormPreset(
        label: 'Device repair',
        title: 'I need phone, laptop, or tablet repair for [device and issue]',
        specification:
            'My [phone, laptop, or tablet] has [screen, battery, charging, or software issue]. Please diagnose the problem, explain the repair and parts needed, and let me know the expected turnaround. I will back up my data and discuss device access directly with the repairer.',
        specificationVariants: [
          'I need help repairing a [device model] with [fault or symptoms]. Please explain the diagnostic process, whether parts are available, and how long the repair may take.',
          'My [device] needs repair because [what happened and what no longer works]. I would like a diagnosis, repair options, and an estimate of the turnaround before proceeding.',
        ],
      ),
      NeedFormPreset(
        label: 'Software setup',
        title: 'I want to set up [software or system]',
        specification:
            'I need our team set up on a shared customer-management system with staff accounts, a customer import, and a short training session on tracking follow-ups.',
        details: {
          'deliverables': 'Installation, configuration, and user training',
        },
      ),
      NeedFormPreset(
        label: 'Data & cloud',
        title: 'I need help with [data or cloud task]',
        specification:
            'I need our files moved from several staff laptops into shared cloud folders. Please organize folders by department, set staff access, and show us how to restore deleted files.',
        details: {
          'deliverables':
              'Setup or migration, access configuration, and handover',
        },
      ),
    ],
    'marketing_promotion': [
      NeedFormPreset(
        label: 'Social media',
        providerCapabilitySlug: 'social_media_marketing',
        title: 'I need help promoting [brand or offer] on social media',
        specification:
            'I need a four-week social media plan for my new clothing collection, with three posts each week, product photos, captions, and a summary of engagement at the end.',
        details: {
          'deliverables':
              'Content plan, creative assets, and performance summary',
          'timeline': '4 weeks',
        },
      ),
      NeedFormPreset(
        label: 'Digital marketing',
        providerCapabilitySlug: 'digital_marketing',
        title: 'Looking for help to [marketing goal]',
        specification:
            'I want to reach local small-business owners through Instagram and Facebook. Please create a four-week campaign and report on enquiries, reach, and engagement.',
        details: {
          'deliverables': 'Campaign plan, content, and performance report',
        },
      ),
      NeedFormPreset(
        label: 'Paid advertising',
        providerCapabilitySlug: 'advertising_campaigns',
        title: 'I want to reach [target audience] with paid advertising',
        specification:
            'I want to run Facebook and Instagram ads for a new lunch menu. Please create two ad versions, target people interested in local dining, and report clicks and enquiries.',
        details: {
          'deliverables':
              'Ad setup, creative, optimization, and results report',
          'timeline': '4 weeks',
        },
      ),
      NeedFormPreset(
        label: 'Influencer campaign',
        providerCapabilitySlug: 'influencer_marketing',
        title: 'I need one creator to promote [product or service]',
        specification:
            'I run a local restaurant and need one food creator to make two short videos featuring our new menu and post them on [platform]. Please share your audience location, engagement on food posts, rate, and availability, then provide reach and engagement results after the campaign.',
        specificationVariants: [
          'I am looking for one local food creator to visit our restaurant, film a short tasting video about [menu item], and post it to [platform]. Please share your audience location, availability, and a sample of similar work.',
          'I need one creator to introduce [product or service] to their audience through [video, post, or story]. Please describe the content you would make, when you are available, and how you can share its reach and engagement afterward.',
        ],
        details: {
          'deliverables': 'Two short videos and campaign performance results',
        },
      ),
      NeedFormPreset(
        label: 'Brand identity',
        title: 'I need a brand identity for [business or product]',
        specification:
            'I need a fresh identity for my natural skincare line, including a logo, colors, fonts, product label style, and social profile graphics that feel clean and botanical.',
        details: {
          'deliverables':
              'Logo, color and type guide, and reusable brand files',
        },
      ),
      NeedFormPreset(
        label: 'Content creation',
        providerCapabilitySlug: 'content_creation',
        title: 'I want content for [campaign or platform]',
        specification:
            'I need four short product videos and eight matching social graphics for an upcoming launch. Keep the style bright and friendly, with clear product benefits in each piece.',
        details: {
          'deliverables': 'Campaign-ready copy, graphics, or video content',
        },
      ),
      NeedFormPreset(
        label: 'Public relations',
        title: 'I need help sharing news about [brand or announcement]',
        specification:
            'Our organization is opening a new youth learning center. I need a clear press release, a short media fact sheet, and help sharing the announcement with community news outlets.',
        details: {
          'deliverables':
              'Press materials, media outreach, and coverage summary',
        },
      ),
    ],
    'events_production': [
      NeedFormPreset(
        label: 'Catering',
        providerCapabilitySlug: 'celebration_catering',
        title: 'Looking for catering for [event type]',
        specification:
            'I need a buffet with chicken, rice, vegetables, and a vegetarian option. Please provide serving staff, plates, and a clear plan for keeping food warm.',
      ),
      NeedFormPreset(
        label: 'Recruit a chef / food maker',
        title: 'I need to recruit a chef or food maker for [business]',
        specification:
            'I am hiring one chef or food maker for a small café serving about 40 people each day. They should be able to prepare East African meals, grilled meats, pastries, and vegetarian dishes. Please tell me which foods you can prepare confidently, your available work schedule, and what kitchen setup you need.',
        specificationVariants: [
          'I want to hire one cook for our café, which serves around 40 customers a day. We need East African dishes, grilled meats, and vegetarian meals. Please list the dishes you can make, your availability, and the kitchen equipment you need.',
          'We are looking for a chef or food maker for [restaurant, café, school kitchen, or home]. The menu includes [dishes or cuisines], and we serve about [number] people. Please share the foods you prepare well and the schedule you can work.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a barista',
        title: 'I need to hire a barista for [café]',
        specification:
            'I am hiring one barista for a café serving about 60 customers each morning. They should prepare espresso, cappuccino, tea, and iced drinks, keep the counter clean, and track milk and coffee supplies. Please share which drinks you can make and the shifts you can work.',
        specificationVariants: [
          'Our café needs one barista for the morning shift. We serve about 60 customers and offer espresso, cappuccino, tea, and iced drinks. Please tell me which drinks you make and what hours you are available.',
          'I want to hire a barista for [café or restaurant]. The role includes preparing [coffee, tea, or cold drinks], serving customers, and keeping the station tidy. Please share your drink specialties and work schedule.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a baker / pastry chef',
        title: 'I need a baker or pastry chef for [business]',
        specification:
            'Our café needs one baker to prepare fresh bread, muffins, and pastries each morning, about 50 items a day. Please tell me which baked goods you make, your available schedule, and what oven or equipment you need.',
        specificationVariants: [
          'I am hiring a baker for a café that needs about 50 fresh items each day, including bread and pastries. Please list the products you make and the hours you can work.',
          'We need a pastry chef for [bakery, café, or restaurant]. The regular menu includes [cakes, bread, or pastries]. Please share your specialties, daily capacity, and equipment needs.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a kitchen assistant',
        title: 'I need a kitchen assistant for [business]',
        specification:
            'I am hiring one kitchen assistant for a small restaurant. The work includes washing and preparing vegetables, portioning ingredients, keeping the work area clean, and helping the chef during lunch service. Please share the shifts you can work and the kitchen tasks you know.',
        specificationVariants: [
          'Our restaurant needs a kitchen assistant for lunch service. Tasks include preparing ingredients, washing utensils, keeping surfaces clean, and helping the chef. Please share your availability.',
          'I want to hire a kitchen assistant for [restaurant, café, or school kitchen]. The role involves [ingredient preparation, food packing, or cleaning] for a team serving about [number] people.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a food server',
        title: 'I need a food server for [business or event]',
        specification:
            'I need one food server for a café lunch shift serving about 40 customers. The work includes taking orders, delivering meals, answering basic menu questions, and clearing tables. Please share your available days and hours.',
        specificationVariants: [
          'Our café needs a server for the lunch shift. They should take orders, serve meals, keep tables tidy, and be available from 11 a.m. to 3 p.m. Please share your schedule.',
          'I am looking for a food server for [café, restaurant, or event]. We expect about [number] customers and need help with [table service, counter service, or meal delivery].',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a chef',
        title: 'I need a chef to prepare [meal or menu] for [occasion]',
        specification:
            'I need a chef to prepare a meal for 30 guests at home in [area] on [date]. Please plan a menu with grilled chicken, rice, vegetables, and one vegetarian option, and prepare it at the venue.',
        specificationVariants: [
          'I am looking for a chef to cook for 30 guests at [venue] on [date]. Please prepare grilled chicken, rice, vegetables, and a vegetarian option, and confirm what kitchen equipment you need.',
          'I need an on-site chef for a family celebration in [area]. The meal is for about 30 people and should include [dishes]. Please share your menu plan and preparation time.',
        ],
        details: {'guest_count': '30'},
      ),
      NeedFormPreset(
        label: 'Order a cake',
        providerCapabilitySlug: 'celebration_cakes',
        title: 'I want to order a cake for [occasion]',
        specification:
            'I need a vanilla cake for about 30 people for a birthday on [date]. Please use a blue and white design with the name “Amina” on top, and confirm whether delivery to [area] is available.',
        specificationVariants: [
          'Please make a vanilla cake for around 30 servings for [occasion] on [date]. I would like a blue and white design with “Amina” written on it. Please confirm pickup or delivery to [area].',
          'I want a birthday cake for [number] people on [date]. The flavour should be [flavour] and the design should include [colours, theme, or message]. Please confirm when it will be ready.',
        ],
        details: {'guest_count': '30'},
      ),
      NeedFormPreset(
        label: 'Sound & stage',
        providerCapabilitySlug: 'sound_systems',
        title: 'I need sound and stage equipment for [event type]',
        specification:
            'I need microphones for the host and speakers, clear sound for a crowd of 200, stage lighting, and a technician to run a sound check before the program.',
      ),
      NeedFormPreset(
        label: 'Event decor',
        providerCapabilitySlug: 'event_decoration',
        title: 'I want decor for [event type]',
        specification:
            'I want a modern green-and-gold theme with a decorated entrance, stage backdrop, table centerpieces, and setup completed before guests arrive.',
      ),
      NeedFormPreset(
        label: 'Event photography',
        title: 'Looking for a photographer for [event type]',
        specification:
            'I need candid photos of the ceremony, group portraits, and edited digital images delivered in a shareable online gallery after the event.',
      ),
      NeedFormPreset(
        label: 'DJ & entertainment',
        providerCapabilitySlug: 'celebration_mc_dj',
        title: 'I need entertainment for [event type]',
        specification:
            'I need a DJ to play a mix of Afrobeats, classics, and family-friendly dance music, make announcements, and coordinate key moments in the program.',
      ),
      NeedFormPreset(
        label: 'Event planning',
        providerCapabilitySlug: 'event_planning',
        title: 'I want help planning [event type]',
        specification:
            'I need help building the event schedule, coordinating suppliers, managing setup, and keeping the program on time from guest arrival through closing.',
      ),
      NeedFormPreset(
        label: 'Venue hire',
        title: 'Looking for a venue for [event type]',
        specification:
            'I need a covered space with seating, accessible restrooms, reliable power, and room for a stage and dining tables.',
      ),
      NeedFormPreset(
        label: 'Event equipment',
        providerCapabilitySlug: 'event_equipment',
        title: 'I need equipment for [event type]',
        specification:
            'I need 20 tables, 200 chairs, a portable stage, and a PA system. Please set everything up before the event and collect it afterward.',
      ),
      NeedFormPreset(
        label: 'Tent hire',
        providerCapabilitySlug: 'tent_hire',
        title: 'I need tents for [event type]',
        specification:
            'I need weatherproof tents with seating space for about 100 guests. Please include setup before the event and collection afterward.',
      ),
      NeedFormPreset(
        label: 'Lighting hire',
        providerCapabilitySlug: 'lighting_hire',
        title: 'I need lighting for [event type]',
        specification:
            'I need safe, reliable lighting for the stage and guest area, installed before the event and tested by a technician.',
      ),
      NeedFormPreset(
        label: 'Event transport',
        providerCapabilitySlug: 'event_transport',
        title: 'I need transport for [event type]',
        specification:
            'I need reliable transport for guests between [pickup area] and [venue] on [date]. Please share vehicle capacity, schedule, and pricing.',
      ),
    ],
    'music_video': [
      NeedFormPreset(
        label: 'Music video',
        title: 'Looking for a music video team for [artist or track]',
        specification:
            'I want a story-led music video with performance shots, warm cinematic lighting, and a few outdoor scenes. Please handle filming, editing, color grading, and a final version for YouTube.',
      ),
      NeedFormPreset(
        label: 'Live session',
        title: 'I want to record a live session for [artist or group]',
        specification:
            'I need a live session recorded with three camera angles, clean vocal and instrument audio, a full edited performance, and short clips for social media.',
      ),
      NeedFormPreset(
        label: 'Short film',
        title: 'I need a production team for [short film project]',
        specification:
            'I need a small crew to film a 10-minute drama with natural performances, clear dialogue recording, and a polished final edit with opening and closing credits.',
      ),
      NeedFormPreset(
        label: 'Event coverage',
        title: 'Looking for video coverage of [event]',
        specification:
            'I need video coverage of the speeches, performances, and key audience moments, edited into a full event film and a one-minute highlight reel.',
      ),
      NeedFormPreset(
        label: 'Product video',
        title: 'I want a video to showcase [product or service]',
        specification:
            'I need a 30-second product video showing how the item works, three key benefits on screen, subtitles, and square and vertical versions for social platforms.',
      ),
      NeedFormPreset(
        label: 'Interview or podcast',
        title: 'I need recording and editing for [interview or podcast]',
        specification:
            'I need a two-person podcast recorded with clear separate microphone tracks, a lightly edited full episode, and three short clips with captions.',
      ),
    ],
    'events_celebrations': [
      NeedFormPreset(
        label: 'Catering',
        providerCapabilitySlug: 'celebration_catering',
        title: 'I need catering for [celebration]',
        specification:
            'I need a family-style meal with rice, chicken, vegetables, and a vegetarian option. Please include serving utensils and a simple way to label dishes with common allergens.',
      ),
      NeedFormPreset(
        label: 'Recruit a chef / food maker',
        title: 'I need to recruit a chef or food maker for [business]',
        specification:
            'I am hiring one chef or food maker for a small café serving about 40 people each day. They should be able to prepare East African meals, grilled meats, pastries, and vegetarian dishes. Please tell me which foods you can prepare confidently, your available work schedule, and what kitchen setup you need.',
        specificationVariants: [
          'I want to hire one cook for our café, which serves around 40 customers a day. We need East African dishes, grilled meats, and vegetarian meals. Please list the dishes you can make, your availability, and the kitchen equipment you need.',
          'We are looking for a chef or food maker for [restaurant, café, school kitchen, or home]. The menu includes [dishes or cuisines], and we serve about [number] people. Please share the foods you prepare well and the schedule you can work.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a barista',
        title: 'I need to hire a barista for [café]',
        specification:
            'I am hiring one barista for a café serving about 60 customers each morning. They should prepare espresso, cappuccino, tea, and iced drinks, keep the counter clean, and track milk and coffee supplies. Please share which drinks you can make and the shifts you can work.',
        specificationVariants: [
          'Our café needs one barista for the morning shift. We serve about 60 customers and offer espresso, cappuccino, tea, and iced drinks. Please tell me which drinks you make and what hours you are available.',
          'I want to hire a barista for [café or restaurant]. The role includes preparing [coffee, tea, or cold drinks], serving customers, and keeping the station tidy. Please share your drink specialties and work schedule.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a baker / pastry chef',
        title: 'I need a baker or pastry chef for [business]',
        specification:
            'Our café needs one baker to prepare fresh bread, muffins, and pastries each morning, about 50 items a day. Please tell me which baked goods you make, your available schedule, and what oven or equipment you need.',
        specificationVariants: [
          'I am hiring a baker for a café that needs about 50 fresh items each day, including bread and pastries. Please list the products you make and the hours you can work.',
          'We need a pastry chef for [bakery, café, or restaurant]. The regular menu includes [cakes, bread, or pastries]. Please share your specialties, daily capacity, and equipment needs.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a kitchen assistant',
        title: 'I need a kitchen assistant for [business]',
        specification:
            'I am hiring one kitchen assistant for a small restaurant. The work includes washing and preparing vegetables, portioning ingredients, keeping the work area clean, and helping the chef during lunch service. Please share the shifts you can work and the kitchen tasks you know.',
        specificationVariants: [
          'Our restaurant needs a kitchen assistant for lunch service. Tasks include preparing ingredients, washing utensils, keeping surfaces clean, and helping the chef. Please share your availability.',
          'I want to hire a kitchen assistant for [restaurant, café, or school kitchen]. The role involves [ingredient preparation, food packing, or cleaning] for a team serving about [number] people.',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a food server',
        title: 'I need a food server for [business or event]',
        specification:
            'I need one food server for a café lunch shift serving about 40 customers. The work includes taking orders, delivering meals, answering basic menu questions, and clearing tables. Please share your available days and hours.',
        specificationVariants: [
          'Our café needs a server for the lunch shift. They should take orders, serve meals, keep tables tidy, and be available from 11 a.m. to 3 p.m. Please share your schedule.',
          'I am looking for a food server for [café, restaurant, or event]. We expect about [number] customers and need help with [table service, counter service, or meal delivery].',
        ],
      ),
      NeedFormPreset(
        label: 'Hire a chef',
        title: 'I need a chef to prepare [meal or menu] for [occasion]',
        specification:
            'I need a chef to prepare a meal for 30 guests at home in [area] on [date]. Please plan a menu with grilled chicken, rice, vegetables, and one vegetarian option, and prepare it at the venue.',
        specificationVariants: [
          'I am looking for a chef to cook for 30 guests at [venue] on [date]. Please prepare grilled chicken, rice, vegetables, and a vegetarian option, and confirm what kitchen equipment you need.',
          'I need an on-site chef for a family celebration in [area]. The meal is for about 30 people and should include [dishes]. Please share your menu plan and preparation time.',
        ],
        details: {'guest_count': '30'},
      ),
      NeedFormPreset(
        label: 'Order a cake',
        providerCapabilitySlug: 'celebration_cakes',
        title: 'I want to order a cake for [occasion]',
        specification:
            'I need a vanilla cake for about 30 people for a birthday on [date]. Please use a blue and white design with the name “Amina” on top, and confirm whether delivery to [area] is available.',
        specificationVariants: [
          'Please make a vanilla cake for around 30 servings for [occasion] on [date]. I would like a blue and white design with “Amina” written on it. Please confirm pickup or delivery to [area].',
          'I want a birthday cake for [number] people on [date]. The flavour should be [flavour] and the design should include [colours, theme, or message]. Please confirm when it will be ready.',
        ],
        details: {'guest_count': '30'},
      ),
      NeedFormPreset(
        label: 'Decor',
        providerCapabilitySlug: 'event_decoration',
        title: 'Looking for decor for [celebration]',
        specification:
            'I want a blue-and-white celebration theme with a photo backdrop, table flowers, and simple matching centerpieces. Please complete setup before guests arrive and clear decorations afterward.',
      ),
      NeedFormPreset(
        label: 'Photography',
        title: 'I need a photographer for [celebration]',
        specification:
            'I need candid ceremony photos, family portraits, and edited digital pictures organized in an online gallery that relatives can share.',
      ),
      NeedFormPreset(
        label: 'Sound & music',
        providerCapabilitySlug: 'celebration_mc_dj',
        title: 'Looking for sound and music for [celebration]',
        specification:
            'I need upbeat music for the entrance and dancing, with a short live performance during the evening. Please coordinate sound levels with the program host.',
      ),
      NeedFormPreset(
        label: 'Event planning',
        providerCapabilitySlug: 'event_planning',
        title: 'I want help planning [celebration]',
        specification:
            'I need help creating the event schedule, confirming suppliers, organizing setup, and coordinating the program so the day runs smoothly.',
      ),
      NeedFormPreset(
        label: 'Venue setup',
        title: 'I need a venue for [celebration]',
        specification:
            'I need an event space with seating, accessible restrooms, reliable power, and room for dining and a small performance area.',
      ),
    ],
    'photo_video_talent': [
      NeedFormPreset(
        label: 'Photography',
        providerCapabilitySlug: 'photography_services',
        title: 'I need a photographer for [project or event]',
        specification:
            'Describe the style, coverage, editing, and delivery format you need.',
      ),
      NeedFormPreset(
        label: 'Videography',
        providerCapabilitySlug: 'videography_services',
        title: 'Looking for a video team for [project or event]',
        specification:
            'Share the concept, filming needs, editing style, and final formats.',
      ),
      NeedFormPreset(
        label: 'Music video',
        providerCapabilitySlug: 'videography_services',
        title: 'I want a music video for [artist or track]',
        specification:
            'Describe the creative direction, crew, equipment, and deliverables.',
      ),
      NeedFormPreset(
        label: 'Live performance',
        title: 'I need performers for [event or occasion]',
        specification:
            'Share the performance type, duration, technical setup, and audience.',
      ),
      NeedFormPreset(
        label: 'Recording session',
        providerCapabilitySlug: 'recording_studios',
        title: 'Looking for a recording session for [artist or group]',
        specification:
            'Describe the recording setup, number of tracks, mixing, and final files.',
      ),
      NeedFormPreset(
        label: 'Content creator',
        title: 'I need one content creator for [brand or platform]',
        specification:
            'I need one creator to film three 20-second vertical videos showing how customers can use our new product. Please share your filming and editing style, relevant examples, turnaround time, and whether you can provide captions.',
        specificationVariants: [
          'I am looking for one creator to make a short demo of [product] for [platform]. Please share your filming style, an example video, and when you could deliver the edited clip.',
          'I need one person to create [number] short videos about [brand or product], with captions and a clear call to action. Please describe your approach and show a relevant sample.',
        ],
      ),
      NeedFormPreset(
        label: 'Presenter or MC',
        title: 'I need a presenter for [program or event]',
        specification:
            'Describe the audience, language, program length, and hosting style.',
      ),
      NeedFormPreset(
        label: 'Backup dancers',
        providerCapabilitySlug: 'dancers',
        title: 'I need backup dancers for [artist or performance]',
        specification:
            'Share the number of dancers, dance style, rehearsal schedule, and performance date.',
      ),
      NeedFormPreset(
        label: 'Video vixen / music video model',
        providerCapabilitySlug: 'music_video_models',
        title: 'Looking for a video model for [music video or campaign]',
        specification:
            'Describe the concept, role, shoot schedule, wardrobe, and usage requirements.',
      ),
      NeedFormPreset(
        label: 'Skaters',
        title: 'I need skaters for [event, shoot, or performance]',
        specification:
            'Share the skating style, number of performers, surface requirements, safety setup, and timing.',
      ),
      NeedFormPreset(
        label: 'Stunt performers',
        title: 'Looking for stunt performers for [production]',
        specification:
            'Describe the planned stunts, performer experience, safety coordination, and shoot schedule.',
      ),
      NeedFormPreset(
        label: 'Actors and extras',
        providerCapabilitySlug: 'actors_actresses',
        title: 'I need actors or extras for [production]',
        specification:
            'Share the number of roles, age range, scripts or call times, and experience needed.',
      ),
      NeedFormPreset(
        label: 'Songwriter or composer',
        providerCapabilitySlug: 'songwriters',
        title: 'I need a songwriter for [artist, project, or occasion]',
        specification:
            'Describe the genre, theme, writing or composition support, ownership terms, and deadline.',
      ),
      NeedFormPreset(
        label: 'Music and performance trainer',
        title: 'Looking for a trainer in [music or performance skill]',
        specification:
            'Share the learner age group, skill level, class size, training goals, and schedule.',
      ),
      NeedFormPreset(
        label: 'School arts workshop',
        title: 'I want an arts workshop for [school or student group]',
        specification:
            'Describe the activity, student age range, group size, materials, and session length.',
      ),
      NeedFormPreset(
        label: 'Influencer campaign',
        title: 'I need one creator to promote [brand, product, or event]',
        specification:
            'I am looking for one creator whose audience is interested in [topic or customer group] to publish [number and type of posts] on [platform] during [campaign period]. Please share your audience location, engagement on related posts, availability, and content usage terms.',
        specificationVariants: [
          'I need one creator to make [content format] about [product or event] for [platform]. Please share who your content reaches, examples of related posts, your availability, and whether I may reuse the content.',
          'I am looking for one creator to publish [number] posts for [campaign] during [dates]. Please tell me your usual content style, audience location, and how you report post performance.',
        ],
      ),
      NeedFormPreset(
        label: 'Influencer content collaboration',
        title: 'I want to collaborate with one creator on [content idea]',
        specification:
            'I would like to work with one creator on [specific content idea], such as a short video showing [product or activity]. Please share your approach, audience fit, the content you can deliver, and whether we can both share the finished post.',
        specificationVariants: [
          'I have an idea for a [video, photo, or live session] about [topic] and would like one creator to shape and make it with me. Please share a related example, your creative approach, and the deliverables you can provide.',
          'I am looking for one creator to collaborate on [content idea] for [platform]. Please describe your role, how we can coordinate production, and the final content we would each be able to share.',
        ],
      ),
      NeedFormPreset(
        label: 'UGC creator',
        title: 'I need user-style content for [product or service]',
        specification:
            'I need one creator to make a 30-second vertical video showing [product] in everyday use, with a clear opening, captions, and a short call to action. Please share a relevant sample and confirm whether the delivered video can be used on [platform].',
        specificationVariants: [
          'I am looking for one UGC creator to record a 20–30 second vertical video showing [product] solving [customer need]. Please include clear captions and share a sample in a similar style.',
          'I need a short, natural product video from one creator: show [product feature], explain [key point], and finish with [call to action]. Please confirm your delivery format and content usage terms.',
        ],
      ),
      NeedFormPreset(
        label: 'Influencer event coverage',
        title: 'I need one creator to cover [event or launch]',
        specification:
            'I need one local creator to attend [event] on [date], capture short behind-the-scenes clips, and publish [number] stories or posts on [platform]. Please share your availability, audience location, and how long you would need at the event.',
        specificationVariants: [
          'I am looking for one creator to attend our [launch or event] in [area], capture a few short moments, and post them to [platform]. Please share your availability and the content format you recommend.',
          'I need one local creator to cover [event] on [date] with [number] stories and one recap post. Please describe your approach, expected time on site, and how you share performance insights.',
        ],
      ),
      NeedFormPreset(
        label: 'Voice-over artist',
        title: 'I need a voice-over artist for [project]',
        specification:
            'Share the script length, language, voice style, recording format, and usage rights.',
      ),
      NeedFormPreset(
        label: 'Choreographer',
        providerCapabilitySlug: 'dancers',
        title: 'Looking for a choreographer for [performance or production]',
        specification:
            'Describe the dance style, performer count, rehearsal time, and stage or filming setup.',
      ),
      NeedFormPreset(
        label: 'Session musicians',
        title: 'I need musicians for [recording or live performance]',
        specification:
            'List instruments, genre, set or session length, rehearsal needs, and equipment.',
      ),
      NeedFormPreset(
        label: 'Sound engineer',
        title: 'Looking for a sound engineer for [event or recording]',
        specification:
            'Share equipment, schedule, and live or post-production needs.',
      ),
      NeedFormPreset(
        label: 'Commercial models',
        title: 'I need models for [brand, product, or campaign]',
        specification:
            'Describe the role, styling, skills, shoot dates, and where the images or video will be used.',
      ),
      NeedFormPreset(
        label: 'Influencer product review',
        title: 'I want one creator to review [product or service]',
        specification:
            'I would like one creator to try [product or service] and share an honest [video, photo, or written] review with an audience interested in [topic]. Please share your review format, relevant audience insights, availability, and content usage terms.',
        specificationVariants: [
          'I am looking for one reviewer to try [product] and create an honest [short video or photo] review for [platform]. Please share an example review and tell me how you disclose gifted or sponsored products.',
          'I need one creator to test [service or product] and explain their experience to an audience interested in [topic]. Please suggest a format, share a related sample, and confirm your availability and usage terms.',
        ],
      ),
    ],
    'beauty_fashion_styling': [
      NeedFormPreset(
        label: 'Makeup artist',
        providerCapabilitySlug: 'celebration_makeup',
        title: 'I need makeup for [occasion or look]',
        specification:
            'Describe the desired look, number of people, products, and preparation time.',
      ),
      NeedFormPreset(
        label: 'Lashes and brows',
        providerCapabilitySlug: 'nails_skincare_services',
        title: 'I am looking for [lash or brow service]',
        specification:
            'I would like [lash extensions, a lash lift, brow shaping, or tinting] for [occasion or everyday wear]. Please share the style options, appointment length, and any preparation or aftercare instructions.',
      ),
      NeedFormPreset(
        label: 'Facial or skincare',
        providerCapabilitySlug: 'nails_skincare_services',
        title: 'I want a facial or skincare service for [goal]',
        specification:
            'I am looking for a gentle facial focused on [hydration, cleansing, or a refreshed look]. Please describe the products and steps used, and let me know whether I should mention sensitivities before the appointment.',
      ),
      NeedFormPreset(
        label: 'Skin tone care',
        providerCapabilitySlug: 'nails_skincare_services',
        title: 'I am looking for care for [uneven tone or dark spots]',
        specification:
            'I would like advice about uneven skin tone and dark spots on [area]. Please explain your approach, the products or ingredients you use, and whether you recommend a clinician assessment before treatment. I have [sensitive skin or no known sensitivities].',
        specificationVariants: [
          'I am looking for a skincare consultation about [dark spots or uneven tone] and would like to understand the available options, ingredients, and expected care routine before choosing a service.',
          'I would like help with [post-acne marks or uneven tone] on [area]. Please describe the service, products used, and any suitability questions you would discuss with me first.',
        ],
      ),
      NeedFormPreset(
        label: 'Hair styling',
        providerCapabilitySlug: 'hair_styling',
        title: 'Looking for a hairstylist for [occasion or style]',
        specification:
            'Share the style, hair length, products, and appointment needs.',
      ),
      NeedFormPreset(
        label: 'Tailoring',
        providerCapabilitySlug: 'dresses_bridesmaid_outfits',
        title: 'I need tailoring for [garment or outfit]',
        specification:
            'Describe the garment, fit changes, fabric, and completion timing.',
      ),
      NeedFormPreset(
        label: 'Personal styling',
        title: 'I want help styling outfits for [occasion or need]',
        specification:
            'Share the occasion, preferred styles, and sizing needs.',
      ),
      NeedFormPreset(
        label: 'Nails',
        providerCapabilitySlug: 'nails_skincare_services',
        title: 'Looking for nail services for [occasion or style]',
        specification:
            'I need French-tip gel manicures for 20 people before our event. Please include nail prep, polish, and a neat, long-lasting finish.',
      ),
      NeedFormPreset(
        label: 'Tattoo artist',
        title: 'I am looking for a tattoo artist for [design or idea]',
        specification:
            'I would like a [small black-ink floral design] on my [upper arm], about [5 cm] wide. Please share similar work, how you plan the design, and what to expect at the appointment.',
        specificationVariants: [
          'I want a [fine-line name or symbol] tattoo on my [wrist or forearm], around [size]. Please discuss the design options, placement, and appointment process with me.',
          'I am looking for an artist to create a [style and subject] tattoo in [black and grey or color] for my [body area]. I can share a reference image and would like to discuss sizing and placement.',
        ],
      ),
      NeedFormPreset(
        label: 'Fashion design',
        providerCapabilitySlug: 'dresses_bridesmaid_outfits',
        title: 'I need an outfit designed for [occasion]',
        specification:
            'Share the design direction, fabric preferences, fitting needs, and deadline.',
      ),
      NeedFormPreset(
        label: 'Massage therapy',
        providerCapabilitySlug: 'massage_therapy',
        title: 'I’m looking for a massage therapist for [wellness need]',
        specification:
            'I would like a relaxing 60-minute massage at home or in a quiet studio. Please share your available massage styles, what is included, and your earliest appointment times.',
      ),
      NeedFormPreset(
        label: 'Spa or wellness day',
        providerCapabilitySlug: 'spa_services',
        title: 'I want to arrange a wellness day for [group or occasion]',
        specification:
            'I am planning a wellness day for a small group and would like treatment options and a schedule. Please let me know what services can be provided at our event.',
      ),
      NeedFormPreset(
        label: 'Personal trainer',
        title: 'I need a personal trainer for [fitness goal]',
        specification:
            'I am looking for a trainer to help me build strength and improve my fitness. I am available for two sessions each week and would like to discuss a suitable training plan.',
      ),
      NeedFormPreset(
        label: 'Yoga or meditation',
        title:
            'Looking for a yoga or meditation instructor for [group or goal]',
        specification:
            'We are looking for a beginner-friendly instructor for a 45-minute group session. Please share your teaching style, what participants should bring, and your availability.',
      ),
      NeedFormPreset(
        label: 'Nutrition coaching',
        title: 'I want nutrition coaching for [wellness goal]',
        specification:
            'I would like practical nutrition coaching to support my wellness goals and everyday meals. Please share how your sessions work and whether they are online or in person. I will discuss any private health information directly with the coach.',
      ),
      NeedFormPreset(
        label: 'Cosmetic body contouring',
        providerCapabilitySlug: 'spa_services',
        title: 'I am looking for [non-surgical body contouring service]',
        specification:
            'I would like information about [service] for [area of interest]. Please explain what the appointment involves, expected recovery or aftercare, and who provides the service. I am looking for a consultation before deciding.',
      ),
    ],
    'domestic_household': [
      NeedFormPreset(
        label: 'Home cleaning',
        providerCapabilitySlug: 'housekeeping_services',
        title: 'I need help cleaning [home or rooms]',
        specification:
            'I need a weekly clean of the kitchen, bathroom, and living room, including sweeping, mopping, and wiping surfaces. Please bring basic cleaning supplies.',
      ),
      NeedFormPreset(
        label: 'Childcare',
        providerCapabilitySlug: 'childcare_nanny_services',
        title: 'Looking for childcare for [child or schedule]',
        specification:
            'I need a patient caregiver to supervise my 4-year-old after school, prepare a simple snack, and follow the child’s usual reading and play routine.',
      ),
      NeedFormPreset(
        label: 'Home cooking',
        providerCapabilitySlug: 'home_cooking_services',
        title: 'I need a cook for [household or occasion]',
        specification:
            'I need lunch and dinner prepared for a family of five, with vegetables included and mild seasoning. Please help with meal preparation and leave the kitchen tidy.',
      ),
      NeedFormPreset(
        label: 'Laundry',
        providerCapabilitySlug: 'laundry_services',
        title: 'Looking for laundry help for [household or business]',
        specification:
            'I need weekly washing, drying, folding, and ironing for everyday family clothes. Please separate delicate items and return everything neatly folded.',
      ),
      NeedFormPreset(
        label: 'Household support',
        providerCapabilitySlug: 'house_help_services',
        title: 'I need household help with [routine or task]',
        specification:
            'I need help with weekday tidying, dishes, sweeping, and changing bed linens. Please follow a consistent checklist and let me know when each task is complete.',
      ),
      NeedFormPreset(
        label: 'Home organization',
        providerCapabilitySlug: 'housekeeping_services',
        title: 'I want help organizing [room or household area]',
        specification:
            'I want to organize a crowded bedroom wardrobe by sorting clothes, folding items, and arranging shoes and accessories so they are easy to find.',
      ),
    ],
    'health_medical': [
      NeedFormPreset(
        label: 'Consultation',
        providerCapabilitySlug: 'clinic_services',
        title: 'I am looking for a consultation about [health concern]',
        specification:
            'I would like a consultation to discuss my concern, understand possible next steps, and learn whether follow-up care may be needed. I will share private health details directly with the provider.',
        specificationVariants: [
          'I have had [symptom or concern] for [time period] and would like an initial consultation to discuss what care or follow-up may be appropriate. I will share health details privately with the provider.',
          'I would like a consultation about [health concern], including what information to bring and whether another appointment or test may be needed. I will discuss personal details directly with the provider.',
        ],
      ),
      NeedFormPreset(
        label: 'Dental braces',
        providerCapabilitySlug: 'dental_clinic',
        title: 'I am looking for a dentist or orthodontist about braces',
        specification:
            'I would like an assessment to learn whether braces are suitable, compare treatment options, and understand the follow-up care involved. I will share dental records directly with the provider.',
        specificationVariants: [
          'I would like an orthodontic assessment for [teeth or bite concern], with an explanation of suitable braces, expected check-up frequency, and care at home.',
          'I am considering braces for [child or adult] and would like to know what the first assessment involves and which treatment options may fit.',
        ],
      ),
      NeedFormPreset(
        label: 'Circumcision for a child',
        providerCapabilitySlug: 'circumcision_services',
        title: 'I am looking for circumcision care for my child',
        specification:
            'I am looking for a qualified pediatric clinician to assess my child and explain the procedure, guardian consent, pain management, infection prevention, aftercare, and follow-up. Please confirm the child’s age eligibility and what I should prepare as the parent or guardian.',
        specificationVariants: [
          'My child is [age] and I would like a qualified pediatric clinician to explain whether circumcision is appropriate, what the procedure and recovery involve, and what a guardian should prepare.',
          'I am seeking child circumcision care for [child’s age]. Please explain the assessment, guardian consent, pain relief, aftercare, and when follow-up is needed.',
        ],
      ),
      NeedFormPreset(
        label: 'Medical worker recruit',
        providerCapabilitySlug: 'medical_staffing_agency',
        title:
            'Our clinic needs one [clinician, nurse, midwife, or pharmacist]',
        specification:
            'Our clinic needs one qualified [role] to support patient care. Please share relevant experience, usual duties, and availability for the role.',
        specificationVariants: [
          'Our clinic in [area] is looking for one [clinician, nurse, midwife, or pharmacist] for [shift or days per week]. The role will support [main service]. Please share relevant experience and availability.',
          'We need one [medical worker role] at our clinic to help with [patient service]. The expected start is [date] and schedule is [hours or shifts]. Please describe your relevant experience and availability.',
        ],
      ),
      NeedFormPreset(
        label: 'Bone and joint specialist',
        providerCapabilitySlug: 'orthopaedic_care',
        title: 'I am looking for a specialist for [bone or joint concern]',
        specification:
            'I need an assessment for ongoing joint pain and would like to understand what examination or imaging may be recommended and what follow-up care could involve. I will share medical records directly with the specialist.',
        specificationVariants: [
          'I am looking for a specialist about [bone or joint concern] affecting [body area] for [time period]. I would like an assessment and advice on possible next steps.',
          'I need specialist care for [bone, joint, or back concern]. Please let me know what to bring to the first appointment and how follow-up is arranged.',
        ],
      ),
      NeedFormPreset(
        label: 'Cancer specialist',
        title: 'I am seeking a cancer specialist for [care or second opinion]',
        specification:
            'I am looking for a specialist consultation to review my diagnosis or care plan and discuss possible next steps. I will share test results and medical records directly with the provider.',
        specificationVariants: [
          'I am seeking a cancer specialist for [type of cancer or care question] and would like a consultation to review the current care plan and explain possible next steps.',
          'I need a specialist opinion about [diagnosis or treatment decision]. I can share relevant test results and records privately with the provider.',
        ],
      ),
      NeedFormPreset(
        label: 'Stomach and ulcer specialist',
        title: 'I need a specialist for [stomach or ulcer concern]',
        specification:
            'I need an assessment for recurring stomach discomfort or an ulcer concern, with advice on appropriate tests and follow-up. I will discuss symptoms and records privately with the clinician.',
        specificationVariants: [
          'I am looking for specialist advice about [stomach or ulcer concern] that has been happening for [time period]. Please explain what the first assessment may involve.',
          'I need an assessment for recurring [stomach symptom or known ulcer] and guidance on whether tests or a follow-up visit may be appropriate.',
        ],
      ),
      NeedFormPreset(
        label: 'Heart specialist',
        title: 'I am looking for a heart specialist for [concern]',
        specification:
            'I need a specialist consultation about a heart-related concern and guidance on what assessment or follow-up may be appropriate. I will provide relevant medical information directly to the clinician.',
        specificationVariants: [
          'I am looking for a heart specialist about [concern or referral question]. Please explain what information or test results to bring to the consultation.',
          'I need a specialist assessment for [heart-related concern] and would like to understand possible checks and follow-up options.',
        ],
      ),
      NeedFormPreset(
        label: 'Eye care specialist',
        providerCapabilitySlug: 'eye_clinic_optical',
        title: 'I need an eye care specialist for [concern or exam]',
        specification:
            'I would like an eye assessment for [vision change, eye discomfort, or routine check-up]. Please let me know what the appointment includes and what information or glasses prescription I should bring.',
        specificationVariants: [
          'I am looking for an eye care professional for [eye concern] that started [time period]. I would like an assessment and advice on appropriate next steps.',
          'I need an eye examination for [routine check or vision concern] in [area]. Please share appointment availability and what to bring.',
        ],
      ),
      NeedFormPreset(
        label: 'Skin condition specialist',
        title: 'I am looking for a skin specialist for [condition or concern]',
        specification:
            'I would like a clinician to assess [skin concern] that has been present for [time period]. Please explain what the first consultation involves. I will share photos or health details privately with the provider.',
        specificationVariants: [
          'I need an appointment about [rash, acne, eczema, or other skin concern] affecting [area] for [time period]. Please let me know what details to bring to the assessment.',
          'I am looking for a skin specialist to discuss [skin condition or treatment question] and possible care options. I will provide personal health information directly to the clinician.',
        ],
      ),
      NeedFormPreset(
        label: 'Cosmetic surgery consultation',
        title: 'I am seeking a consultation about [cosmetic procedure]',
        specification:
            'I would like a consultation to discuss [procedure, such as a Brazilian butt lift (BBL)], candidacy, potential risks, alternatives, recovery, and follow-up. Please explain the clinician’s qualifications and where the procedure would be performed. I will decide after discussing it with the provider.',
        specificationVariants: [
          'I am considering [cosmetic procedure] and want an in-person consultation to discuss whether it may be suitable, the risks and alternatives, recovery, and follow-up care before making a decision.',
          'I would like to speak with a qualified clinician about [procedure or goal]. Please explain the assessment process, where care is provided, possible risks, and what recovery may involve.',
        ],
      ),
      NeedFormPreset(
        label: 'Lab tests',
        providerCapabilitySlug: 'diagnostic_lab',
        title: 'I need help arranging [medical test]',
        specification:
            'I need to arrange a blood test and have the results shared securely with my clinician. Please explain preparation instructions, sample handling, and how results are delivered.',
        specificationVariants: [
          'I need [test name] and would like to know whether fasting or other preparation is required, when results are ready, and how they can be sent securely to my clinician.',
          'Please help me arrange [medical test] at [preferred area]. Let me know what referral or preparation is needed and how I will receive the results.',
        ],
      ),
      NeedFormPreset(
        label: 'Dental support',
        providerCapabilitySlug: 'dental_clinic',
        title: 'I need a dental professional for [care or procedure]',
        specification:
            'I need a dental check-up and cleaning, and would like advice about a sensitive tooth. Please explain what the visit includes; I will share dental records directly with the provider.',
        specificationVariants: [
          'I need help with [tooth or gum concern] and would like to know what a first dental visit includes and whether follow-up care may be needed.',
          'I am looking for dental care for [check-up, cleaning, or tooth concern]. Please explain the available service and what I should bring.',
        ],
      ),
      NeedFormPreset(
        label: 'Home nursing',
        providerCapabilitySlug: 'home_nursing_agency',
        title: 'I need a home care provider for [support needed]',
        specification:
            'I need a trained caregiver to help my parent with daily mobility, medication reminders, and meal support for a few hours each morning. Please describe your relevant training and care approach.',
        specificationVariants: [
          'I need home nursing support for [person] with [daily care task] on [days and hours]. Please describe your relevant experience and the support you can provide.',
          'I am looking for a home care provider to help with [mobility, wound care, or daily routine] at [area] for [time period]. Please outline your availability and approach.',
        ],
      ),
      NeedFormPreset(
        label: 'Physiotherapy',
        providerCapabilitySlug: 'physiotherapy_clinic',
        title: 'Looking for physiotherapy support for [goal]',
        specification:
            'I need guided physiotherapy exercises to improve knee mobility after an injury. Please explain how you assess progress and adapt exercises during recovery.',
        specificationVariants: [
          'I need physiotherapy for [injury or mobility goal] and can attend [days or times] in [area]. Please explain how an initial assessment and progress reviews work.',
          'I am looking for help improving [movement or strength goal] after [injury or surgery]. Please share your approach to guided exercises and follow-up.',
        ],
      ),
      NeedFormPreset(
        label: 'Medical equipment',
        title: 'Looking for [medical equipment needed]',
        specification:
            'I need a walking aid that adjusts to the user’s height and folds for storage. Please explain how to choose the correct size and demonstrate safe use.',
        specificationVariants: [
          'I am looking for [equipment] for a [adult or child] who needs support with [daily activity]. Please advise on sizing, safe use, and delivery or collection.',
          'I need [medical equipment] with [important feature] for use at [home or clinic]. Please share available options and fitting guidance.',
        ],
      ),
    ],
    'traditional_cultural': [
      NeedFormPreset(
        label: 'Cultural ceremony',
        providerCapabilitySlug: 'traditional_ceremony_services',
        title: 'I need support with [cultural ceremony]',
        specification:
            'I need help coordinating a family introduction ceremony, including the order of greetings, cultural acknowledgements, and coordination with elders during the program.',
      ),
      NeedFormPreset(
        label: 'Traditional attire',
        providerCapabilitySlug: 'traditional_attire_crafts',
        title: 'Looking for traditional attire for [occasion]',
        specification:
            'I need matching traditional outfits for a family celebration, with coordinated fabric, clean finishing, and fittings arranged before the event.',
      ),
      NeedFormPreset(
        label: 'Music and dance',
        providerCapabilitySlug: 'traditional_dance_drumming',
        title: 'I need cultural performers for [occasion]',
        specification:
            'I need a traditional dance group to perform two short sets with live drums. Please include an appropriate program introduction and coordinate the start cues with the host.',
      ),
      NeedFormPreset(
        label: 'Ceremony host',
        providerCapabilitySlug: 'traditional_ceremony_services',
        title: 'Looking for a host for [traditional occasion]',
        specification:
            'I need a host who can guide a traditional ceremony in both English and Luganda, introduce family representatives respectfully, and keep the program moving.',
      ),
      NeedFormPreset(
        label: 'Cultural instruction',
        providerCapabilitySlug: 'traditional_dance_drumming',
        title: 'I want instruction in [cultural skill or practice]',
        specification:
            'I want beginner lessons in traditional drumming, including instrument technique, rhythm practice, and a short performance piece at the end of the course.',
      ),
      NeedFormPreset(
        label: 'Ceremony supplies',
        providerCapabilitySlug: 'traditional_attire_crafts',
        title: 'I need supplies for [cultural occasion]',
        specification:
            'I need woven baskets, serving mats, and locally made decorations for a cultural celebration. Please confirm the materials and finishing details for each item.',
      ),
      NeedFormPreset(
        label: 'Traditional healer',
        providerCapabilitySlug: 'traditional_healing_herbal',
        title:
            'I am seeking a traditional healer for [cultural or wellness guidance]',
        specification:
            'I am looking for a respectful consultation about a traditional practice and its cultural meaning. Please explain the approach, what the session involves, and any preparation expected. I will seek qualified medical care for health concerns.',
      ),
      NeedFormPreset(
        label: 'Religious or spiritual guidance',
        providerCapabilitySlug: 'duwah_services',
        title:
            'I am looking for religious guidance about [personal or community need]',
        specification:
            'I would like a private, respectful conversation with a trusted religious guide, with time to explain my situation and discuss relevant teachings or community support.',
      ),
      NeedFormPreset(
        label: 'Herbal tradition consultation',
        providerCapabilitySlug: 'traditional_healing_herbal',
        title: 'I want to learn about [traditional herbs or practice]',
        specification:
            'I am seeking an educational consultation about the cultural use, preparation, and safety considerations of traditional herbs. Please explain possible risks and interactions, and do not replace medical advice.',
      ),
    ],
    'financial_services': [
      NeedFormPreset(
        label: 'SACCO membership',
        providerCapabilitySlug: 'sacco_services',
        title: 'I want to join a SACCO for [goal]',
        specification:
            'I want to join a savings and credit cooperative to build a regular savings habit and learn how member loans work. Please explain membership steps and meeting expectations.',
      ),
      NeedFormPreset(
        label: 'Savings group',
        providerCapabilitySlug: 'group_savings_chamas',
        title: 'Looking for a savings group for [goal]',
        specification:
            'I am looking for a community savings group that meets monthly, keeps clear contribution records, and agrees together on how members can access their savings.',
      ),
      NeedFormPreset(
        label: 'Financial planning',
        title: 'I want financial planning support for [goal]',
        specification:
            'I want help creating a practical savings plan, organizing monthly expenses, and setting milestones for an emergency fund and future education costs.',
      ),
      NeedFormPreset(
        label: 'Stocks and shares',
        providerCapabilitySlug: 'investment_stocks_shares',
        title: 'I want to learn about investing in [company or market]',
        specification:
            'I am looking for a qualified provider to explain available stocks or shares, the fees involved, how to open an account, and the risks. Please share the provider’s credentials and clear information so I can make my own decision.',
      ),
      NeedFormPreset(
        label: 'Bonds and treasury bills',
        providerCapabilitySlug: 'investment_bonds_treasury_bills',
        title: 'I want information about [government or corporate] bonds',
        specification:
            'Please explain the available bonds or treasury bills, minimum amount, term, fees, how returns are paid, and the risks, including what happens if I need access to the money early. Share your credentials and current product information.',
      ),
      NeedFormPreset(
        label: 'Investment advice',
        providerCapabilitySlug: 'investment_advisory',
        title: 'I want professional advice about investing for [goal]',
        specification:
            'I would like to discuss my goals, time frame, and risk tolerance with a qualified investment adviser. Please explain your credentials, fees, and the risks of any options discussed. I will make my own investment decision.',
      ),
      NeedFormPreset(
        label: 'Gold and precious metals',
        providerCapabilitySlug: 'investment_precious_metals',
        title: 'I want to understand buying [gold or another precious metal]',
        specification:
            'Please share available options, purity and authentication details, pricing, storage or delivery arrangements, fees, and resale terms. I would also like to understand the risks and verify the provider before making a purchase.',
      ),
      NeedFormPreset(
        label: 'Startup investment',
        providerCapabilitySlug: 'angel_investor_network',
        title: 'I am looking for startup investors for [business]',
        specification:
            'I am seeking introductions to suitable investors or an accelerator for my startup. Please explain your screening process, fees, eligibility, expected materials, and any terms before I share confidential business information.',
      ),
    ],
    'investment_services': [
      NeedFormPreset(
        label: 'Investment advice',
        providerCapabilitySlug: 'investment_advisory',
        title: 'I want professional investment advice for [goal]',
        specification: '',
      ),
      NeedFormPreset(
        label: 'Stocks and shares',
        providerCapabilitySlug: 'investment_stocks_shares',
        title: 'I want information about investing in [company or market]',
        specification:
            'Please explain available stocks or shares, fees, how to open an account, and the risks. Share your credentials and clear information so I can make my own decision.',
      ),
      NeedFormPreset(
        label: 'Bonds and treasury bills',
        providerCapabilitySlug: 'investment_bonds_treasury_bills',
        title: 'I want information about [government or corporate] bonds',
        specification:
            'Please explain available bonds or treasury bills, minimum amount, term, fees, how returns are paid, and the risks, including early access. Share your credentials and current product information.',
      ),
    ],
    'investment_opportunities': [
      NeedFormPreset(
        label: 'Startup investors',
        providerCapabilitySlug: 'angel_investor_network',
        title: 'I am looking for startup investors for [business]',
        specification:
            'I am seeking introductions to suitable investors or an accelerator for my startup. Please explain your screening process, fees, eligibility, expected materials, and any terms before I share confidential business information.',
      ),
      NeedFormPreset(
        label: 'Investor introductions',
        providerCapabilitySlug: 'angel_investor_network',
        title: 'I need investor introductions for [business or project]',
        specification:
            'I am looking for relevant investor introductions for my business or project. Please explain your network, eligibility, screening process, fees, and terms before I share confidential information.',
      ),
    ],
    'savings_cooperatives': [
      NeedFormPreset(
        label: 'Join a SACCO',
        providerCapabilitySlug: 'sacco_services',
        title: 'I want to join a SACCO for [goal]',
        specification:
            'I am looking to join a savings and credit cooperative. Please explain membership requirements, regular contributions, meeting expectations, available member services, fees, and how to apply.',
      ),
      NeedFormPreset(
        label: 'Find a savings group',
        providerCapabilitySlug: 'group_savings_chamas',
        title: 'I am looking for a savings group for [goal]',
        specification:
            'I am looking for a community savings group that meets regularly and keeps clear contribution records. Please explain the group rules, contribution amounts, meeting schedule, and how members can access their savings.',
      ),
      NeedFormPreset(
        label: 'Start a savings group',
        providerCapabilitySlug: 'group_savings_chamas',
        title: 'I need help starting a savings group in [area]',
        specification:
            'I want to organize a savings group for people in my community. Please explain how to set fair group rules, record contributions, agree on member access to funds, and manage meetings transparently.',
      ),
    ],
    'property_real_estate': [
      NeedFormPreset(
        label: 'Find land to buy',
        providerCapabilitySlug: 'land_sales_leasing',
        title: 'I am looking for land to buy in [area]',
        specification:
            'I am looking for a residential plot of about 50 by 100 feet in [area], with road access and nearby electricity. I can proceed with a purchase and would like to arrange a viewing and review the ownership documents before making a decision.',
        specificationVariants: [
          'I want to buy a residential plot of about 50 by 100 feet in [area]. Road access and nearby electricity are important. Please share the exact location, arrange a viewing, and let me review the ownership documents before I decide.',
          'I am ready to buy a plot in [area] for a family home. I am looking for around 50 by 100 feet with vehicle access. Please share available plots and let me know when I can view one and verify its ownership documents.',
        ],
        details: {
          'property_type': 'Land',
          'property_intent': 'Buy',
          'property_contact_preference': 'Either',
          'property_size': 'About 50 by 100 feet',
          'move_or_viewing_timing': 'Ready to view this month',
        },
      ),
      NeedFormPreset(
        label: 'Buy directly from an owner',
        providerCapabilitySlug: 'property_sales',
        title: 'I want to buy [land or a home] directly from its owner',
        specification:
            'I am looking for [land or a home] in [area] and prefer to speak directly with the owner rather than use an agent. Please share the location, property details, viewing availability, and ownership documents for me to review before deciding.',
        specificationVariants: [
          'I want to buy [land or a home] in [area] directly from its owner. Please share the location, property details, when I can view it, and the ownership documents I can review before making a decision.',
          'I am ready to discuss buying [land or a home] in [area] with the owner. I prefer a direct conversation and would like to arrange a viewing and check the ownership documents before agreeing to anything.',
        ],
        details: {
          'property_type': 'Land or house',
          'property_intent': 'Buy',
          'property_contact_preference': 'Direct owner / landlord',
        },
      ),
      NeedFormPreset(
        label: 'Find land to lease',
        providerCapabilitySlug: 'land_sales_leasing',
        title: 'I need land to lease in [area]',
        specification:
            'I need about 3 acres of usable land near [area] for crop farming, starting next season. Please share the lease period, water access, road access, and when a viewing can be arranged.',
        specificationVariants: [
          'I am looking to lease about 3 acres near [area] for crop farming from next season. Please share the lease length, water source, road access, and when I can inspect the land.',
          'I need farmland near [area] for the next planting season. Around 3 usable acres with water access would suit me. Please explain the lease terms and arrange a site visit.',
        ],
        details: {
          'property_type': 'Land',
          'property_intent': 'Lease',
          'property_contact_preference': 'Either',
          'property_size': 'About 3 acres',
          'move_or_viewing_timing': 'Before next planting season',
        },
      ),
      NeedFormPreset(
        label: 'Buy a home',
        providerCapabilitySlug: 'property_sales',
        title: 'I am looking for a home to buy in [area]',
        specification:
            'I am looking for a 3-bedroom home in [area] with reliable water, electricity, and vehicle access. I am ready to view suitable properties and discuss the sale process with the owner or agent.',
        specificationVariants: [
          'I want to buy a 3-bedroom home in [area] with reliable water, electricity, and vehicle access. Please share available homes, arrange a viewing, and explain how I can review the ownership documents.',
          'I am ready to buy a family home in [area]. I need 3 bedrooms, reliable water, electricity, and road access. Please send suitable options and let me know when I can view them.',
        ],
        details: {
          'property_type': 'House',
          'property_intent': 'Buy',
          'property_contact_preference': 'Either',
          'property_size': '3 bedrooms',
          'move_or_viewing_timing': 'Ready to view this month',
        },
      ),
      NeedFormPreset(
        label: 'Rent a home',
        providerCapabilitySlug: 'property_rentals',
        title: 'I need a home to rent in [area]',
        specification:
            'I am looking for a 2-bedroom home in [area] with secure entry and water. I hope to move in around [month] and would like to arrange a viewing.',
        specificationVariants: [
          'I need a 2-bedroom home in [area] with secure entry and reliable water. I plan to move around [month]. Please share available homes and arrange a viewing.',
          'I am looking to rent a 2-bedroom home in [area] from [month]. Secure entry and water are important. Please let me know the viewing times and basic tenancy terms.',
        ],
        details: {
          'property_type': 'House',
          'property_intent': 'Rent',
          'property_contact_preference': 'Either',
          'property_size': '2 bedrooms',
          'move_or_viewing_timing': 'Move around next month',
        },
      ),
      NeedFormPreset(
        label: 'Rent directly from a landlord',
        providerCapabilitySlug: 'property_rentals',
        title: 'I want to rent a home directly from its owner in [area]',
        specification:
            'I am looking for a 2-bedroom home in [area] and prefer to deal directly with the landlord. I hope to move around [month]. Please share the viewing times and tenancy terms.',
        specificationVariants: [
          'I need a 2-bedroom rental in [area] from [month] and would like to speak directly with the owner. Please share when I can view it and the main tenancy terms.',
          'I am looking to rent a home directly from its landlord in [area]. I need 2 bedrooms and hope to move in [month]. Please share available homes and arrange a viewing.',
        ],
        details: {
          'property_type': 'House',
          'property_intent': 'Rent',
          'property_contact_preference': 'Direct owner / landlord',
          'property_size': '2 bedrooms',
          'move_or_viewing_timing': 'Move around next month',
        },
      ),
      NeedFormPreset(
        label: 'Find commercial space',
        title: 'I need commercial space for [business] in [area]',
        specification:
            'I am looking for a small shop of about 30 square metres in [area] for a grocery business. I need road access and electricity. Please share viewing times and whether the space is for rent or purchase.',
        specificationVariants: [
          'I need a shop of about 30 square metres in [area] for a grocery business. Road access and electricity are important. Please share available spaces and arrange a viewing.',
          'I am looking for a commercial space in [area] for [business]. Around 30 square metres with electricity and customer access would work. Please include the available lease or sale terms.',
        ],
        details: {
          'property_type': 'Commercial property',
          'property_intent': 'Rent or buy',
          'property_contact_preference': 'Either',
          'property_size': 'About 30 square metres',
          'move_or_viewing_timing': 'Ready to view this month',
        },
      ),
      NeedFormPreset(
        label: 'Find a property agent',
        providerCapabilitySlug: 'property_agent_services',
        title: 'I need a property agent to help me find [property]',
        specification:
            'I am looking for one local property agent to help me find [land or a home] in [area] within my stated budget. Please share properties you currently handle and arrange viewings with the owner or authorized representative.',
        specificationVariants: [
          'I need one local property agent to help me find [land or a home] in [area]. Please share properties you currently handle and arrange viewings with the owner or their authorized representative.',
          'I am looking for an agent who knows [area] and can help me find [land or a home]. Please explain how you arrange viewings and confirm that owners have authorized you to represent their properties.',
        ],
        details: {
          'property_intent': 'Find an agent',
          'property_contact_preference': 'Property agent',
        },
      ),
    ],
    'weddings_celebrations': [
      NeedFormPreset(
        label: 'Hire a wedding chef',
        providerCapabilitySlug: 'celebration_catering',
        title: 'I need a chef to prepare [menu] for our wedding',
        specification:
            'I need a chef to prepare a wedding meal for 150 guests in [area] on [date]. Please plan rice, chicken, vegetables, and a vegetarian option, and coordinate preparation and serving with our venue.',
        specificationVariants: [
          'We need a chef for our wedding reception with about 150 guests. Please prepare [menu], coordinate with the venue kitchen, and confirm how much preparation time and equipment you need.',
          'I am looking for an on-site chef for a 150-guest wedding in [area]. Please help plan the menu, prepare the meal, and coordinate serving on [date].',
        ],
        details: {'guest_count': '150'},
      ),
      NeedFormPreset(
        label: 'Order a wedding cake',
        providerCapabilitySlug: 'celebration_cakes',
        title: 'I want to order a wedding cake for [number] guests',
        specification:
            'I need a two-tier vanilla wedding cake for 150 guests on [date]. Please use a white and gold design with fresh flowers and deliver it to [venue] before the reception.',
        specificationVariants: [
          'Please make a two-tier wedding cake for about 150 guests on [date]. I would like a white and gold finish with fresh flowers. Please confirm delivery to [venue] and setup time.',
          'We need a wedding cake for [number] guests with [flavour] layers and a [colours or theme] design. Please share when it can be delivered to [venue] on [date].',
        ],
        details: {'guest_count': '150'},
      ),
      NeedFormPreset(
        label: 'Photography',
        title: 'I need a photographer for [celebration]',
        specification:
            'Share coverage hours, photo style, editing, and delivery or album preferences.',
      ),
      NeedFormPreset(
        label: 'Decor',
        providerCapabilitySlug: 'event_decoration',
        title: 'Looking for decor for [celebration]',
        specification:
            'Share the theme, colors, decoration style, setup, and teardown needs.',
      ),
      NeedFormPreset(
        label: 'Catering',
        providerCapabilitySlug: 'celebration_catering',
        title: 'I want catering for [celebration]',
        specification:
            'Share menu preferences, dietary needs, service style, and setup requirements.',
      ),
      NeedFormPreset(
        label: 'Makeup & styling',
        providerCapabilitySlug: 'bridal_styling',
        title: 'I need makeup and styling for [celebration]',
        specification:
            'Describe the look, number of people, preparation schedule, and any products or styling needs.',
      ),
      NeedFormPreset(
        label: 'Sound & music',
        providerCapabilitySlug: 'celebration_mc_dj',
        title: 'Looking for sound and music for [celebration]',
        specification:
            'Share music preferences, equipment, performance length, and program details.',
      ),
      NeedFormPreset(
        label: 'Event planning',
        providerCapabilitySlug: 'event_planning',
        title: 'I want help planning [celebration]',
        specification:
            'List the planning, coordination, staffing, and supplier support you need.',
      ),
    ],
    'energy_utilities': [
      NeedFormPreset(
        label: 'Solar install',
        providerCapabilitySlug: 'solar_systems',
        title: 'I need a reliable power system for my site',
        specification:
            'I need solar power for lights, a refrigerator, and phone charging. Please recommend a suitable panel and battery setup, install it, and show me how to monitor the system.',
        details: {
          'system_type': 'Solar system',
          'installation_labor_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Water pump',
        providerCapabilitySlug: 'water_systems',
        title: 'Looking for a reliable water supply for my site',
        specification:
            'I need a water pump that can fill an overhead tank each day. Please recommend a suitable pump, connect the controls, and demonstrate safe operation.',
        details: {
          'system_type': 'Water pump',
          'installation_labor_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Solar maintenance',
        providerCapabilitySlug: 'solar_systems',
        title: 'I need maintenance for [solar system or issue]',
        specification:
            'My solar system switches off at night even when the battery indicator shows a charge. Please test the battery and connections, identify the fault, and explain the repair.',
        details: {'system_type': 'Solar system'},
      ),
      NeedFormPreset(
        label: 'Water treatment',
        providerCapabilitySlug: 'water_systems',
        title: 'I need water treatment for [home or business]',
        specification:
            'I need a filter for drinking and cooking water from a storage tank. Please explain which treatment stages are included and how often the filters need replacing.',
        details: {'system_type': 'Water treatment / filtration system'},
      ),
      NeedFormPreset(
        label: 'Borehole pump',
        providerCapabilitySlug: 'water_systems',
        title: 'Looking for a borehole pump for [site]',
        specification:
            'I need a borehole pump to supply water to a household storage tank. Please confirm the pump size for the borehole depth and include the control box and safety protections.',
        details: {'system_type': 'Borehole pump'},
      ),
      NeedFormPreset(
        label: 'Backup power',
        providerCapabilitySlug: 'backup_power',
        title: 'I need backup power for [property or equipment]',
        specification:
            'I need backup power for a refrigerator, lights, and internet router during outages. Please estimate the battery runtime, install the system, and explain routine maintenance.',
        details: {
          'system_type': 'Backup power',
          'installation_labor_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Borehole pump',
        providerCapabilitySlug: 'water_systems',
        title: 'Looking for a pump for [water source or use]',
        specification:
            'I need a pump for a borehole that will supply a storage tank and small garden. Please confirm the suitable pump capacity, control equipment, and installation steps.',
        details: {
          'system_type': 'Borehole pump',
          'installation_labor_needed': 'true',
        },
      ),
      NeedFormPreset(
        label: 'Solar repair',
        providerCapabilitySlug: 'solar_systems',
        title: 'Need help repairing an existing power system',
        specification:
            'My solar inverter keeps showing an overload warning. Please inspect the inverter and wiring, identify the cause, and test the system after repairs.',
        details: {
          'system_type': 'Solar system inspection / repair',
        },
      ),
      NeedFormPreset(
        label: 'Water filtration',
        providerCapabilitySlug: 'water_systems',
        title: 'I want safer water for [household or business]',
        specification:
            'I need a drinking-water filtration system for a small office. Please include sediment and taste treatment, explain filter replacement, and show staff how to maintain it.',
        details: {
          'system_type': 'Water treatment / filtration system',
          'installation_labor_needed': 'true',
        },
      ),
    ],
  };

  static List<NeedFormPreset> presetsForCategory(String slug) {
    return categoryPresets[_canonicalCategorySlug(slug)] ??
        const [
          NeedFormPreset(
            label: 'Standard request',
            title: 'I need help with a specific request',
            specification:
                'I need a reliable provider who can understand the requirement, share options, and complete the work within the agreed timeline.',
          ),
          NeedFormPreset(
            label: 'Compare quotes',
            title: 'Looking to compare provider quotes',
            specification:
                'I want providers to send clear quotes with timelines, deliverables, and any requirements from my side.',
          ),
        ];
  }

  static NeedFormPreset? presetForCategory(String slug, String presetLabel) {
    final normalizedLabel = presetLabel.trim().toLowerCase();
    final directMatch = categoryPresets[_canonicalCategorySlug(slug)]
        ?.where(
            (preset) => preset.label.trim().toLowerCase() == normalizedLabel)
        .firstOrNull;
    if (directMatch != null) return directMatch;

    if (const {
      'events_production',
      'events_celebrations',
      'weddings_celebrations',
    }.contains(slug)) {
      for (final relatedSlug in const [
        'events_celebrations',
        'events_production',
        'weddings_celebrations',
      ]) {
        if (relatedSlug == slug) continue;
        final relatedMatch = categoryPresets[relatedSlug]
            ?.where((preset) =>
                preset.label.trim().toLowerCase() == normalizedLabel)
            .firstOrNull;
        if (relatedMatch != null) return relatedMatch;
      }
    }
    return null;
  }

  static const Map<String, List<NeedFormField>> categoryFields = {
    'pets_animal_services': [
      NeedFormField.text(
        'animal_type',
        label: 'Animal type',
        hint: 'Choose an animal or enter another animal',
        options: [
          'Dogs',
          'Cats',
          'Cattle',
          'Poultry',
          'Goats',
          'Sheep',
          'Rabbits',
          'Horses',
          'Other animals'
        ],
      ),
      NeedFormField.text(
        'animal_service',
        label: 'Animal service needed',
        hint: 'e.g. Veterinary care, grooming, training, or boarding',
        helperText:
            'Describe the care or service needed and any relevant animal details.',
      ),
    ],
    'education_training': [
      NeedFormField.text(
        'training_type',
        label: 'Type of training',
        hint: 'e.g. Academic tutoring, vocational training, or exam preparation',
      ),
      NeedFormField.text(
        'subject_or_skill',
        label: 'Subject(s) or skill needed',
        hint: 'Choose one or enter one or more subjects or skills',
      ),
      NeedFormField.text(
        'training_level',
        label: "Learner or applicant's current level",
        hint: 'Choose a school stage or enter another level',
      ),
      NeedFormField.text(
        'preferred_format',
        label: 'Lesson format',
        hint: 'Choose online, in-person, or either',
        options: ['Online', 'In-person', 'Either'],
      ),
      NeedFormField.text(
        'max_travel_distance',
        label: 'Maximum travel distance',
        hint: 'Choose a maximum distance',
        options: ['2 km', '5 km', '10 km', '20 km', 'Anywhere'],
      ),
      NeedFormField.text(
        'preferred_location',
        label: 'Preferred learning location',
        hint: 'e.g. Kampala or online',
        isRequired: false,
      ),
      NeedFormField.text(
        'start_date',
        label: 'When do you want to start?',
        hint: 'e.g. Next month or as soon as possible',
      ),
      NeedFormField.text(
        'duration',
        label: 'Course or support duration',
        hint: 'e.g. 8 weeks, 3 months, or flexible',
      ),
      NeedFormField.text(
        'schedule',
        label: 'Preferred schedule',
        hint: 'e.g. Full-time, part-time, weekends, flexible',
      ),
      NeedFormField.text(
        'required_qualifications',
        label: 'Required Qualifications / Experience',
        hint: 'e.g. Current university student, prior experience',
        isRequired: false,
      ),
      NeedFormField.text(
        'specific_skills_topics',
        label: 'Specific skills or topics',
        hint: 'List the skills or topics you want covered',
        isRequired: false,
      ),
      NeedFormField.text(
        'additional_requirements',
        label: 'Additional requirements',
        hint: 'Add any other learning requirements',
        isRequired: false,
      ),
    ],
    'travel_international': [
      NeedFormField.text(
        'travel_scope',
        label: 'Trip type',
        hint: 'Choose local or international travel',
        helperText: 'Select the type of trip you are planning.',
      ),
      NeedFormField.text(
        'destination_country',
        label: 'Destination country',
        hint: 'e.g. UAE, Sweden, Saudi Arabia',
        helperText: 'Enter each country if your trip has multiple stops.',
      ),
      NeedFormField.text(
        'destination_city',
        label: 'Destination',
        hint: 'e.g. Murchison Falls or Dubai',
        helperText: 'Add a city, landmark, or place on your trip.',
      ),
      NeedFormField.text(
        'travel_date',
        label: 'Travel date',
        hint: 'e.g. Dec 2026',
        helperText: 'An approximate date is fine.',
      ),
      NeedFormField.date(
        'return_date',
        label: 'Return date',
        hint: 'e.g. 15 Jan 2027',
        helperText: 'Optional.',
        isRequired: false,
      ),
      NeedFormField.number(
        'travellers',
        label: 'Number of travellers',
        hint: 'e.g. 1',
        helperText: 'Include everyone in your group.',
      ),
      NeedFormField.boolean(
        'children_travelling',
        label: 'Children are travelling',
        helperText: 'Turn on if anyone under 18 is travelling.',
      ),
      NeedFormField.text(
        'purpose',
        label: 'Purpose of travel',
        hint: 'e.g. Tourism, business, study, family visit',
        helperText:
            'This helps providers suggest relevant bookings and requirements.',
      ),
      NeedFormField.text(
        'visa_type',
        label: 'Visa type',
        hint: 'e.g. Tourist visa, business visa, transit visa',
        helperText:
            'If you are unsure, describe your trip purpose instead of guessing.',
      ),
      NeedFormField.text(
        'nationality',
        label: 'Traveller nationality',
        hint: 'e.g. Ugandan, Kenyan',
        helperText:
            'Visa requirements can depend on nationality. Do not enter passport numbers.',
      ),
      NeedFormField.text(
        'departure_city',
        label: 'Departure city or pickup point',
        hint: 'e.g. Kampala',
        helperText: 'Optional for a local tour.',
        isRequired: false,
      ),
      NeedFormField.text(
        'tour_activities',
        label: 'Activities or interests',
        hint: 'e.g. Wildlife, culture, hiking',
        helperText: 'List activities or interests you want included.',
        isRequired: false,
      ),
      NeedFormField.boolean(
        'flexible_dates',
        label: 'Flexible dates are acceptable',
        helperText:
            'Turn this on if you can travel on nearby dates for better options.',
      ),
      NeedFormField.text(
        'additional_requirements',
        label: 'Additional requirements',
        hint: 'Add any other trip requirements',
        helperText:
            'Do not include passport numbers or other private document details.',
        isRequired: false,
      ),
    ],
    'machinery_equipment': [
      NeedFormField.number(
        'duration_days',
        label: 'Duration (days or months)',
        hint: 'e.g. 30',
      ),
      NeedFormField.boolean(
        'operator_needed',
        label: 'Machine operator required',
      ),
    ],
    'business_professional_services': [
      NeedFormField.text(
        'service_type',
        label: 'Specialist service required',
        hint: 'e.g. Company tax audit, Patent filing',
      ),
      NeedFormField.text(
        'deadline',
        label: 'Target deadline or timeline',
        hint: 'e.g. End of next month',
      ),
      NeedFormField.text(
        'deliverable',
        label: 'Expected output / deliverable',
        hint: 'e.g. Signed URA audit report',
      ),
    ],
    'transport_logistics': [
      NeedFormField.text(
        'from_location',
        label: 'Pickup location',
        hint: 'e.g. Town A',
      ),
      NeedFormField.text(
        'to_location',
        label: 'Dropoff destination',
        hint: 'e.g. Town B',
      ),
    ],
    'procurement_sourcing': [
      NeedFormField.text(
        'quantity',
        label: 'Quantity or volume',
        hint: 'e.g. 50 units',
      ),
    ],
    'construction_building': [
      NeedFormField.text(
        'project_type',
        label: 'Construction or work type',
        hint: 'e.g. Residential roofing, Commercial plumbing',
      ),
      NeedFormField.text(
        'project_scope',
        label: 'Scope & materials needed',
        hint: 'e.g. 200 sqm roof replacement, contractor to provide timber',
      ),
    ],
    'agriculture_agribusiness': [
      NeedFormField.text(
        'agri_item',
        label: 'Farm item or service',
        hint: 'e.g. Soil testing, veterinary care, farm labour',
      ),
      NeedFormField.text(
        'volume_or_acres',
        label: 'Quantity, acreage or duration',
        hint: 'e.g. 50 bags / 20 acres',
      ),
    ],
    'technology_digital': [
      NeedFormField.text(
        'deliverables',
        label: 'Key features / deliverables',
        hint: 'e.g. Mobile app on Play Store, Admin portal',
      ),
      NeedFormField.text(
        'timeline',
        label: 'Desired completion timeline',
        hint: 'e.g. 6 weeks',
      ),
    ],
    'marketing_promotion': [
      NeedFormField.text(
        'deliverables',
        label: 'Key deliverables',
        hint: 'e.g. Content, ad creatives, campaign report',
      ),
      NeedFormField.text(
        'timeline',
        label: 'Desired campaign timeline',
        hint: 'e.g. 4 weeks',
      ),
    ],
    'events_production': [
      NeedFormField.number(
        'guest_count',
        label: 'Expected guest count',
        hint: 'e.g. 200',
        isRequired: false,
      ),
      NeedFormField.date(
        'event_date',
        label: 'Event date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'events_celebrations': [
      NeedFormField.number(
        'guest_count',
        label: 'Expected guest count',
        hint: 'e.g. 80',
        isRequired: false,
      ),
      NeedFormField.date(
        'event_date',
        label: 'Event date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'music_video': [
      NeedFormField.text(
        'production_type',
        label: 'Production or performance type',
        hint: 'e.g. Music video, live performance, or film shoot',
        isRequired: false,
      ),
      NeedFormField.text(
        'location',
        label: 'Production location',
        hint: 'e.g. Kampala or a preferred venue',
        isRequired: false,
      ),
      NeedFormField.date(
        'shoot_date',
        label: 'Shoot or performance date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'photo_video_talent': [
      NeedFormField.date(
        'shoot_date',
        label: 'Shoot or performance date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'domestic_household': [],
    'financial_services': [],
    'property_real_estate': [
      NeedFormField.text(
        'property_intent',
        label: 'What do you want to do?',
        hint: 'Buy, rent, lease, or find an agent',
      ),
      NeedFormField.text(
        'property_type',
        label: 'Property type',
        hint: 'Land, house, apartment, or commercial property',
        isRequired: false,
      ),
      NeedFormField.text(
        'property_contact_preference',
        label: 'Who would you prefer to deal with?',
        hint: 'Choose direct owner or landlord, agent, or either',
        isRequired: false,
        options: [
          'Direct owner / landlord',
          'Property agent',
          'Either',
        ],
      ),
      NeedFormField.text(
        'property_size',
        label: 'Size or bedrooms',
        hint: 'e.g. 1 acre or 3 bedrooms',
        isRequired: false,
      ),
      NeedFormField.text(
        'move_or_viewing_timing',
        label: 'When do you want to move or view?',
        hint: 'e.g. View this month, move in January',
        isRequired: false,
      ),
    ],
    'beauty_fashion_styling': [
      NeedFormField.date(
        'appointment_date',
        label: 'Appointment or event date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'health_medical': [
      NeedFormField.date(
        'appointment_date',
        label: 'Preferred appointment date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'traditional_cultural': [
      NeedFormField.date(
        'event_date',
        label: 'Event date',
        hint: 'e.g. 15 November 2026',
        isRequired: false,
      ),
    ],
    'weddings_celebrations': [
      NeedFormField.text(
        'celebration_type',
        label: 'Celebration type',
        hint: 'e.g. Wedding, introduction, or graduation',
      ),
      NeedFormField.number(
        'guest_count',
        label: 'Expected guest count',
        hint: 'e.g. 150',
      ),
      NeedFormField.text(
        'venue_location',
        label: 'Venue or location',
        hint: 'e.g. Kampala or a preferred venue',
        isRequired: false,
      ),
      NeedFormField.date(
        'event_date',
        label: 'Event date',
        hint: 'e.g. 15 November 2026',
      ),
    ],
    'energy_utilities': [
      NeedFormField.text(
        'system_type',
        label: 'Power or utility system',
        hint: 'e.g. 10kW Commercial Solar System, Borehole pump',
      ),
      NeedFormField.boolean(
        'installation_labor_needed',
        label: 'Installation & commissioning labor required',
        helperText: 'Turn on if the provider should handle the setup.',
      ),
    ],
  };

  static List<NeedFormField> fieldsForCategory(String slug) {
    return categoryFields[_canonicalCategorySlug(slug)] ?? const [];
  }
}
