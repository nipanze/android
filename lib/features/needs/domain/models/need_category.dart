import 'need_catalog_localizations.dart';

class NeedCategory {
  const NeedCategory({
    required this.slug,
    required this.name,
    required this.icon,
    this.description,
    this.countryLabels = const {},
    this.baseName,
    this.baseDescription,
    this.sortOrder = 0,
    this.isActive = true,
    this.providerVerificationRequired = false,
    this.verificationTier = 'B',
    this.allowedPlans = const ['free', 'lender', 'pro'],
  });

  factory NeedCategory.fromMap(
    Map<String, dynamic> map, {
    String? countryCode,
  }) {
    final countryLabels =
        (map['country_labels'] as Map<String, dynamic>?) ?? const {};
    final countryLabel = countryLabels[countryCode?.toUpperCase()];
    final countryName =
        countryLabel is Map ? countryLabel['name'] as String? : null;
    final countryDescription =
        countryLabel is Map ? countryLabel['description'] as String? : null;
    final slug = map['slug'] as String? ?? '';
    final rawPlans = map['allowed_plans'];
    final allowedPlans = rawPlans is List
        ? rawPlans.map((e) => e.toString()).toList()
        : const ['free', 'lender', 'pro'];
    return NeedCategory(
      slug: slug,
      name: countryName ?? map['name'] as String? ?? slug,
      icon: map['icon'] as String? ?? '🔎',
      description: countryDescription ?? map['description'] as String?,
      countryLabels: countryLabels,
      baseName: map['name'] as String?,
      baseDescription: map['description'] as String?,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
      isActive: map['is_active'] as bool? ?? true,
      providerVerificationRequired:
          map['provider_verification_required'] as bool? ?? true,
      verificationTier: map['verification_tier'] as String? ?? 'B',
      allowedPlans: allowedPlans,
    );
  }

  final String slug;
  final String name;
  final String icon;
  final String? description;
  final Map<String, dynamic> countryLabels;
  final String? baseName;
  final String? baseDescription;
  final int sortOrder;
  final bool isActive;
  final bool providerVerificationRequired;
  final String verificationTier;
  final List<String> allowedPlans;

  bool get requiresProviderVerification => providerVerificationRequired;

  String nameForCountry(String? countryCode) {
    final labels = countryLabels[countryCode?.toUpperCase()];
    if (labels is Map) return labels['name'] as String? ?? baseName ?? name;
    return baseName ?? name;
  }

  String? descriptionForCountry(String? countryCode) {
    final labels = countryLabels[countryCode?.toUpperCase()];
    if (labels is Map) {
      return labels['description'] as String? ?? baseDescription ?? description;
    }
    return baseDescription ?? description;
  }

  String localizedName(String? localeCode) {
    final code = localeCode?.toLowerCase();
    if (slug == 'events_production' && (code == null || code == 'en')) {
      return 'Events & Celebrations';
    }
    if (slug == 'financial_services' && (code == null || code == 'en')) {
      return 'Loans & Financing';
    }
    final map = switch (code) {
      'rw' => {
          'professional_services': 'Serivisi z\'Ubucuruzi',
          'machinery_equipment': 'Imashini n\'Ibikoresho',
          'transport_logistics': 'Ibikorwa by\'ubuhahirane',
          'specialized_products': 'Ibicuruzwa byihariye',
          'education_training': 'Amashuri n\'Amasomo',
          'travel_international': 'Ingendo n\'Ububanyi',
          'music_video': 'Umuziki na Videwo',
          'weddings_celebrations': 'Ubukwe n\'Amatariki',
        },
      'fr' => {
          'professional_services': 'Services professionnels',
          'machinery_equipment': 'Machinerie et équipements',
          'transport_logistics': 'Transport et logistique',
          'specialized_products': 'Produits spécialisés',
          'education_training': 'Éducation et formation',
          'travel_international': 'Voyages et international',
          'music_video': 'Musique et vidéo',
          'weddings_celebrations': 'Mariages et célébrations',
        },
      'sw' => {
          'professional_services': 'Huduma za kitaalamu',
          'machinery_equipment': 'Mashine na vifaa',
          'transport_logistics': 'Usafirishaji na vifaa',
          'specialized_products': 'Bidhaa maalum',
          'education_training': 'Elimu na mafunzo',
          'travel_international': 'Usafiri na kimataifa',
          'music_video': 'Muziki na video',
          'weddings_celebrations': 'Harusi na sherehe',
        },
      'ar' => {
          'professional_services': 'الخدمات المهنية',
          'machinery_equipment': 'الآلات والمعدات',
          'transport_logistics': 'النقل والخدمات اللوجستية',
          'specialized_products': 'المنتجات المتخصصة',
          'education_training': 'التعليم والتدريب',
          'travel_international': 'السفر والدولي',
          'music_video': 'الموسيقى والفيديو',
          'weddings_celebrations': 'الزفاف والاحتفالات',
        },
      _ => const <String, String>{},
    };

    return map[slug] ??
        NeedCatalogLocalizations.categoryName(localeCode, slug) ??
        baseName ??
        name;
  }

  String? localizedDescription(String? localeCode) {
    return NeedCatalogLocalizations.categoryDescription(localeCode, slug) ??
        baseDescription ??
        description;
  }

  static const Map<String, int> _demandOrder = {
    'machinery_equipment': 1,
    'transport_logistics': 2,
    'specialized_products': 3,
    'construction_building': 4,
    'professional_services': 5,
    'travel_international': 6,
    'agriculture_agribusiness': 7,
    'energy_utilities': 8,
    'technology_digital': 9,
    'marketing_promotion': 10,
    'education_training': 11,
    'events_production': 12,
    'events_celebrations': 12,
    'weddings_celebrations': 12,
    'photo_video_music_talent': 13,
    'photo_video_talent': 13,
    'music_video': 13,
    'beauty_fashion_styling': 14,
    'domestic_household': 15,
    'health_medical': 16,
    'traditional_cultural': 17,
    'financial_services': 18,
    'property_real_estate': 19,
  };

  static List<NeedCategory> sortForDisplay(
    Iterable<NeedCategory> categories,
  ) {
    final sorted = categories.toList()
      ..sort((a, b) {
        final aOrder = _demandOrder[a.slug];
        final bOrder = _demandOrder[b.slug];
        if (aOrder != null && bOrder != null && aOrder != bOrder) {
          return aOrder.compareTo(bOrder);
        }
        if (aOrder != null && bOrder == null) return -1;
        if (aOrder == null && bOrder != null) return 1;

        final configuredOrder = a.sortOrder.compareTo(b.sortOrder);
        return configuredOrder != 0
            ? configuredOrder
            : a.slug.compareTo(b.slug);
      });
    return sorted;
  }

  static const List<NeedCategory> defaultCategories = [
    NeedCategory(
      slug: 'machinery_equipment',
      name: 'Machinery & Equipment',
      icon: '🚜',
      description:
          'Heavy machinery and equipment hire, with or without an operator.',
      sortOrder: 1,
      isActive: true,
    ),
    NeedCategory(
      slug: 'transport_logistics',
      name: 'Transport & Logistics',
      icon: '🚚',
      description: 'Moving, hauling, delivery and fleet services.',
      sortOrder: 2,
      isActive: true,
    ),
    NeedCategory(
      slug: 'specialized_products',
      name: 'Specialized Products & Procurement',
      icon: '🔎',
      description: 'Buying, importing and finding hard-to-get products.',
      sortOrder: 3,
      isActive: true,
    ),
    NeedCategory(
      slug: 'construction_building',
      name: 'Construction & Building',
      icon: '🏗️',
      description: 'Contractors, trades and surveying.',
      sortOrder: 4,
      isActive: true,
    ),
    NeedCategory(
      slug: 'professional_services',
      name: 'Business & Professional Services',
      icon: '🧑‍💼',
      description: 'Legal, accounting, HR, engineering and consulting.',
      sortOrder: 5,
      isActive: true,
    ),
    NeedCategory(
      slug: 'travel_international',
      name: 'Travel & International',
      icon: '✈️',
      description:
          'Travel, visa assistance, flights, accommodation, and relocation.',
      sortOrder: 6,
      isActive: true,
      providerVerificationRequired: true,
    ),
    NeedCategory(
      slug: 'agriculture_agribusiness',
      name: 'Agriculture & Agribusiness',
      icon: '🌾',
      description: 'Farm services, inputs and produce.',
      sortOrder: 7,
      isActive: true,
    ),
    NeedCategory(
      slug: 'pets_animal_services',
      name: 'Pets & Animal Services',
      icon: '🐾',
      description:
          'Veterinary care, pet training, grooming, boarding and animal care.',
      sortOrder: 24,
      isActive: true,
    ),
    NeedCategory(
      slug: 'energy_utilities',
      name: 'Energy & Water',
      icon: '⚡',
      description: 'Solar, power backup, boreholes and water systems.',
      sortOrder: 8,
      isActive: true,
    ),
    NeedCategory(
      slug: 'technology_digital',
      name: 'Technology & Digital',
      icon: '💻',
      description: 'Software, websites, IT support and security.',
      sortOrder: 9,
      isActive: true,
    ),
    NeedCategory(
      slug: 'marketing_promotion',
      name: 'Marketing & Promotion',
      icon: '📢',
      description: 'Advertising, content and influencer work.',
      sortOrder: 10,
      isActive: true,
    ),
    NeedCategory(
      slug: 'education_training',
      name: 'Education & Training',
      icon: '🎓',
      description:
          'Education, internships, professional training and admissions.',
      sortOrder: 11,
      isActive: true,
    ),
    NeedCategory(
      slug: 'events_celebrations',
      name: 'Events & Celebrations',
      icon: '🎉',
      description: 'Weddings, parties, equipment, catering and crews.',
      sortOrder: 12,
      isActive: true,
    ),
    NeedCategory(
      slug: 'photo_video_talent',
      name: 'Photo, Video, Music & Talent',
      icon: '🎬',
      description: 'Creative production, talent and performers.',
      sortOrder: 13,
      isActive: true,
    ),
    NeedCategory(
      slug: 'beauty_fashion_styling',
      name: 'Beauty, Fashion & Styling',
      icon: '💄',
      description: 'Makeup, hair, styling and clothing.',
      sortOrder: 14,
      isActive: true,
    ),
    NeedCategory(
      slug: 'domestic_household',
      name: 'Domestic & Household',
      icon: '🏠',
      description: 'House help, childcare, home cooking and care at home.',
      sortOrder: 15,
      isActive: true,
    ),
    NeedCategory(
      slug: 'health_medical',
      name: 'Health & Medical',
      icon: '⚕️',
      description: 'Health care, medical services and specialist support.',
      sortOrder: 16,
      isActive: true,
    ),
    NeedCategory(
      slug: 'traditional_cultural',
      name: 'Traditional & Cultural Services',
      icon: '🪘',
      description: 'Traditional ceremonies, cultural services and healing.',
      sortOrder: 17,
      isActive: true,
    ),
    NeedCategory(
      slug: 'financial_services',
      name: 'Loans and Financing',
      icon: '💰',
      description:
          'Personal, business, asset, agricultural, property, education, and lifestyle loans and financing.',
      sortOrder: 18,
      isActive: true,
      providerVerificationRequired: true,
      verificationTier: 'C',
    ),
    NeedCategory(
      slug: 'property_real_estate',
      name: 'Property & Real Estate',
      icon: '🏡',
      description: 'Land and homes to buy, rent or lease, and property agents.',
      sortOrder: 19,
      isActive: true,
    ),
    NeedCategory(
      slug: 'investment_services',
      name: 'Investment Services',
      icon: '📈',
      description:
          'Investment brokerage, investment guidance and related services.',
      sortOrder: 20,
      isActive: true,
    ),
    NeedCategory(
      slug: 'investment_opportunities',
      name: 'Investment Opportunities',
      icon: '🤝',
      description:
          'Investor networks, introductions and startup support services.',
      sortOrder: 21,
      isActive: true,
    ),
    NeedCategory(
      slug: 'forex_money_services',
      name: 'Forex and Money Services',
      icon: '💱',
      description:
          'Peer-to-peer currency exchange, forex services, and money transfer.',
      sortOrder: 22,
      isActive: true,
      providerVerificationRequired: false,
      verificationTier: 'C',
    ),
    NeedCategory(
      slug: 'savings_cooperatives',
      name: 'Savings & Cooperatives',
      icon: '🏦',
      description: 'SACCOs, savings groups, VSLAs and cooperatives.',
      sortOrder: 23,
      isActive: true,
    ),
  ];

  static NeedCategory findBySlug(String slug) {
    return defaultCategories.firstWhere(
      (c) => c.slug == slug,
      orElse: () => NeedCategory(
        slug: slug,
        name: slug,
        icon: '🔎',
      ),
    );
  }
}
