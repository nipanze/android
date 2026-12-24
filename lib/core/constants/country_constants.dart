// lib/core/constants/country_constants.dart
import 'dart:ui' show Locale;

class CountryInfo {
  const CountryInfo({
    required this.code,
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.currency,
    required this.regionsLabel,
    required this.regions,
    required this.providerPriceFormatted,
    required this.proPriceFormatted,
    this.mobileMoneyProviderName = 'Mobile Money',
  });

  final String code; // e.g. 'UG', 'KE', 'NG'
  final String name; // e.g. 'Uganda', 'Kenya'
  final String flag; // e.g. '🇺🇬'
  final String dialCode; // e.g. '+256'
  final String currency; // e.g. 'UGX'
  final String regionsLabel; // e.g. 'District', 'County', 'State'
  final List<String> regions;
  final String providerPriceFormatted; // Charm pricing, e.g. 'UGX 19,900'
  final String proPriceFormatted; // Charm pricing, e.g. 'UGX 49,900'
  final String mobileMoneyProviderName; // e.g. 'M-Pesa', 'MTN / Airtel Money'
}

typedef EastAfricaCountry = CountryInfo;

class EastAfricaCountries {
  EastAfricaCountries._();

  static const CountryInfo uganda = CountryInfo(
    code: 'UG',
    name: 'Uganda',
    flag: '🇺🇬',
    dialCode: '+256',
    currency: 'UGX',
    regionsLabel: 'District',
    providerPriceFormatted: 'UGX 19,900',
    proPriceFormatted: 'UGX 49,900',
    mobileMoneyProviderName: 'MTN / Airtel Money',
    regions: [
      'Central',
      'Eastern',
      'Western',
      'Northern',
      'Kampala',
      'Wakiso',
      'Mukono',
      'Jinja',
      'Mbale',
      'Gulu',
      'Mbarara',
      'Masaka',
      'Lira',
      'Soroti',
      'Arua',
      'Fort Portal',
      'Kabale',
      'Other',
    ],
  );

  static const CountryInfo kenya = CountryInfo(
    code: 'KE',
    name: 'Kenya',
    flag: '🇰🇪',
    dialCode: '+254',
    currency: 'KES',
    regionsLabel: 'County',
    providerPriceFormatted: 'KES 690',
    proPriceFormatted: 'KES 1,790',
    mobileMoneyProviderName: 'M-Pesa',
    regions: [
      'Nairobi',
      'Mombasa',
      'Kisumu',
      'Nakuru',
      'Eldoret',
      'Kiambu',
      'Machakos',
      'Other',
    ],
  );

  static const CountryInfo tanzania = CountryInfo(
    code: 'TZ',
    name: 'Tanzania',
    flag: '🇹🇿',
    dialCode: '+255',
    currency: 'TZS',
    regionsLabel: 'Region',
    providerPriceFormatted: 'TZS 12,900',
    proPriceFormatted: 'TZS 32,900',
    mobileMoneyProviderName: 'M-Pesa / Tigo Pesa',
    regions: [
      'Dar es Salaam',
      'Dodoma',
      'Arusha',
      'Mwanza',
      'Zanzibar',
      'Kilimanjaro',
      'Other',
    ],
  );

  static const CountryInfo rwanda = CountryInfo(
    code: 'RW',
    name: 'Rwanda',
    flag: '🇷🇼',
    dialCode: '+250',
    currency: 'RWF',
    regionsLabel: 'Province / District',
    providerPriceFormatted: 'RWF 6,900',
    proPriceFormatted: 'RWF 17,900',
    mobileMoneyProviderName: 'MTN MoMo / Airtel',
    regions: [
      'Kigali',
      'Northern Province',
      'Southern Province',
      'Eastern Province',
      'Western Province',
      'Other',
    ],
  );

  static const CountryInfo nigeria = CountryInfo(
    code: 'NG',
    name: 'Nigeria',
    flag: '🇳🇬',
    dialCode: '+234',
    currency: 'NGN',
    regionsLabel: 'State',
    providerPriceFormatted: 'NGN 2,900',
    proPriceFormatted: 'NGN 7,900',
    mobileMoneyProviderName: 'Mobile Money',
    regions: [
      'Lagos',
      'Abuja (FCT)',
      'Kano',
      'Ibadan',
      'Port Harcourt',
      'Enugu',
      'Kaduna',
      'Other',
    ],
  );

  static const CountryInfo southAfrica = CountryInfo(
    code: 'ZA',
    name: 'South Africa',
    flag: '🇿🇦',
    dialCode: '+27',
    currency: 'ZAR',
    regionsLabel: 'Province',
    providerPriceFormatted: 'ZAR 99',
    proPriceFormatted: 'ZAR 249',
    mobileMoneyProviderName: 'Capitec Pay / Mobile Money',
    regions: [
      'Gauteng',
      'Western Cape',
      'KwaZulu-Natal',
      'Eastern Cape',
      'Free State',
      'Mpumalanga',
      'Limpopo',
      'Other',
    ],
  );

  static const CountryInfo egypt = CountryInfo(
    code: 'EG',
    name: 'Egypt',
    flag: '🇪🇬',
    dialCode: '+20',
    currency: 'EGP',
    regionsLabel: 'Governorate',
    providerPriceFormatted: 'EGP 199',
    proPriceFormatted: 'EGP 499',
    mobileMoneyProviderName: 'Vodafone Cash',
    regions: [
      'Cairo',
      'Alexandria',
      'Giza',
      'Shubra El Kheima',
      'Port Said',
      'Suez',
      'Luxor',
      'Other',
    ],
  );

  /// Exactly the 7 supported countries: Uganda, Kenya, Tanzania, Rwanda, Nigeria, South Africa, Egypt
  static const List<CountryInfo> all = [
    uganda,
    kenya,
    tanzania,
    rwanda,
    nigeria,
    southAfrica,
    egypt,
  ];

  static CountryInfo get defaultCountry => uganda;

  static const Map<String, CountryInfo> legacyDecodable = {
    'BI': CountryInfo(
      code: 'BI',
      name: 'Burundi',
      flag: '🇧🇮',
      dialCode: '+257',
      currency: 'BIF',
      regionsLabel: 'Province',
      providerPriceFormatted: 'BIF 0',
      proPriceFormatted: 'BIF 0',
      regions: ['Other'],
    ),
    'SS': CountryInfo(
      code: 'SS',
      name: 'South Sudan',
      flag: '🇸🇸',
      dialCode: '+211',
      currency: 'SSP',
      regionsLabel: 'State',
      providerPriceFormatted: 'SSP 0',
      proPriceFormatted: 'SSP 0',
      regions: ['Other'],
    ),
    'CD': CountryInfo(
      code: 'CD',
      name: 'DR Congo',
      flag: '🇨🇩',
      dialCode: '+243',
      currency: 'CDF',
      regionsLabel: 'Province',
      providerPriceFormatted: 'CDF 0',
      proPriceFormatted: 'CDF 0',
      regions: ['Other'],
    ),
    'SO': CountryInfo(
      code: 'SO',
      name: 'Somalia',
      flag: '🇸🇴',
      dialCode: '+252',
      currency: 'SOS',
      regionsLabel: 'Region',
      providerPriceFormatted: 'SOS 0',
      proPriceFormatted: 'SOS 0',
      regions: ['Other'],
    ),
  };

  static CountryInfo findByCode(String? code) {
    if (code == null || code.isEmpty) return defaultCountry;
    for (final c in all) {
      if (c.code == code) return c;
    }
    return legacyDecodable[code] ?? defaultCountry;
  }

  static CountryInfo findByLocale(Locale? locale) {
    if (locale == null || locale.countryCode == null) return defaultCountry;
    return findByCode(locale.countryCode!.toUpperCase());
  }

  /// Tries to match phone number prefix to country or defaults to Uganda.
  static CountryInfo findByPhone(String? phone) {
    if (phone == null || phone.isEmpty) return defaultCountry;
    final clean = phone.trim();
    for (final c in all) {
      if (clean.startsWith(c.dialCode)) return c;
    }
    return defaultCountry;
  }
}

class CountryLocations {
  CountryLocations._();

  static const Map<String, List<String>> _localitiesByCountry = {
    'UG': ['Kampala', 'Entebbe', 'Mukono', 'Jinja', 'Mbarara', 'Gulu'],
    'KE': ['Nairobi', 'Mombasa', 'Kisumu', 'Nakuru', 'Eldoret', 'Kiambu'],
    'TZ': [
      'Dar es Salaam',
      'Dodoma',
      'Arusha',
      'Mwanza',
      'Zanzibar City',
      'Mbeya',
    ],
    'RW': ['Kigali', 'Musanze', 'Huye', 'Rubavu', 'Rusizi', 'Rwamagana'],
    'NG': ['Lagos', 'Abuja', 'Kano', 'Ibadan', 'Port Harcourt', 'Enugu'],
    'ZA': [
      'Johannesburg',
      'Cape Town',
      'Durban',
      'Pretoria',
      'Gqeberha',
      'Bloemfontein',
    ],
    'EG': ['Cairo', 'Alexandria', 'Giza', 'Luxor', 'Aswan', 'Port Said'],
    'CD': [
      'Kinshasa',
      'Lubumbashi',
      'Goma',
      'Kisangani',
      'Bukavu',
      'Mbuji-Mayi',
    ],
    'BI': [
      'Bujumbura',
      'Gitega',
      'Ngozi',
      'Rumonge',
      'Muyinga',
      'Ruyigi',
    ],
    'SS': ['Juba', 'Wau', 'Malakal', 'Bor', 'Yei', 'Aweil'],
    'SO': [
      'Mogadishu',
      'Hargeisa',
      'Bosaso',
      'Kismayo',
      'Baidoa',
      'Garowe',
    ],
  };

  static const Map<String, String> _nationalityByCountry = {
    'UG': 'Ugandan',
    'KE': 'Kenyan',
    'TZ': 'Tanzanian',
    'RW': 'Rwandan',
    'NG': 'Nigerian',
    'ZA': 'South African',
    'EG': 'Egyptian',
    'CD': 'Congolese (DRC)',
    'BI': 'Burundian',
    'SS': 'South Sudanese',
    'SO': 'Somali',
  };

  static const List<String> _nationalities = [
    'Ugandan',
    'Kenyan',
    'Tanzanian',
    'Rwandan',
    'Nigerian',
    'South African',
    'Egyptian',
    'Congolese (DRC)',
    'Burundian',
    'South Sudanese',
    'Somali',
  ];

  static const Map<String, String> _countryCodeByNationality = {
    'Ugandan': 'UG',
    'Kenyan': 'KE',
    'Tanzanian': 'TZ',
    'Rwandan': 'RW',
    'Nigerian': 'NG',
    'South African': 'ZA',
    'Egyptian': 'EG',
    'Congolese (DRC)': 'CD',
    'Burundian': 'BI',
    'South Sudanese': 'SS',
    'Somali': 'SO',
  };

  static List<String> localitiesFor(CountryInfo country) =>
      _localitiesByCountry[country.code] ?? country.regions;

  static String? flagForNationality(String nationality) {
    final countryCode = _countryCodeByNationality[nationality];
    if (countryCode == null) return null;
    return EastAfricaCountries.findByCode(countryCode).flag;
  }

  static List<String> nationalitiesFor(CountryInfo country) {
    final countryNationality =
        _nationalityByCountry[country.code] ?? country.name;
    return [
      countryNationality,
      ..._nationalities
          .where((nationality) => nationality != countryNationality),
    ];
  }
}
