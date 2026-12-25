import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/country_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/models/nipanze_user.dart';
import '../../../pricing/presentation/widgets/flutterwave_checkout_sheet.dart';
import '../../domain/entities/provider_category_registration.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/entities/provider_company_profile.dart';
import '../../domain/repositories/provider_repository_interface.dart';
import 'provider_flow_progress.dart';

class CompanyDetailsStep extends StatefulWidget {
  const CompanyDetailsStep({
    super.key,
    required this.categorySlug,
    this.entitySubtype = ProviderEntitySubtype.company,
    this.requireCompanyDocuments = false,
    this.categoryName = '',
    this.locationHint,
    required this.serviceCount,
    this.serviceNames = const [],
    required this.roleCount,
    required this.initialProfile,
    required this.companyName,
    this.initialContactEmail,
    this.initialContactPhone,
    this.representativeName = '',
    this.representativeAvatarUrl,
    this.representativeAuthorized = false,
    this.onPresentationChanged,
    this.onChangeProfile,
    this.verificationSubmissions = const [],
    required this.providerRepository,
    required this.onDraftChanged,
    required this.onSave,
    this.onEditCompanyName,
    this.enableCategoryActivationStep = false,
    this.onActivationCompleted,
    this.countryCode,
  });

  final String categorySlug;
  final ProviderEntitySubtype entitySubtype;
  final bool requireCompanyDocuments;
  final String categoryName;
  final String? locationHint;
  final int serviceCount;
  final List<String> serviceNames;
  final int roleCount;
  final ProviderCompanyProfile? initialProfile;
  final String companyName;
  final String? initialContactEmail;
  final String? initialContactPhone;
  final String representativeName;
  final String? representativeAvatarUrl;
  final bool representativeAuthorized;
  final ValueChanged<Map<String, dynamic>>? onPresentationChanged;
  final VoidCallback? onChangeProfile;
  final List<Map<String, dynamic>> verificationSubmissions;
  final IProviderRepository providerRepository;
  final ValueChanged<ProviderCompanyProfile> onDraftChanged;
  final Future<void> Function({required Map<String, dynamic> profile}) onSave;
  final VoidCallback? onEditCompanyName;
  final bool enableCategoryActivationStep;
  final VoidCallback? onActivationCompleted;
  final String? countryCode;

  @override
  State<CompanyDetailsStep> createState() => _CompanyDetailsStepState();
}

class _CompanyDetailsStepState extends State<CompanyDetailsStep> {
  late final TextEditingController _companyNameController;
  final _registrationController = TextEditingController();
  final _areasController = TextEditingController();
  final _organizationTypeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _representativePositionController = TextEditingController();
  String? _teamSize;
  String? _yearsInBusiness;
  late List<Map<String, dynamic>> _verificationSubmissions;
  String? _uploadingDocumentType;
  bool _saving = false;
  String? _saveError;
  String? _companyLogoUrl;
  String? _logoPath;
  Uint8List? _companyLogoBytes;
  bool _uploadingLogo = false;
  int _companySubstep = 0;
  ProviderCategoryRegistration? _activationRegistration;
  bool _loadingActivation = false;
  String? _activationError;

  bool get _hasActivationStep =>
      widget.enableCategoryActivationStep && !_isTravelCompany;

  int get _totalFlowSteps => _hasActivationStep ? 4 : 3;

  bool get _isTravelCompany => widget.categorySlug == 'travel_international';

  bool get _companyIdentityLocked => _verificationSubmissions.any(
        (submission) => submission['status']?.toString() == 'approved',
      );

  bool get _hasCompanyLogo =>
      _companyLogoBytes != null ||
      (_companyLogoUrl != null && _companyLogoUrl!.isNotEmpty);

  bool get _hasRequiredCompanyDocuments {
    if (_isTravelCompany) return true;
    if (!widget.requireCompanyDocuments) return true;
    return const ['business_registration', 'business_licence'].every((type) {
      final status = _submissionFor(type)?['status']?.toString();
      return status == 'pending' || status == 'approved';
    });
  }

  Widget _buildCompanyLogoImage(Widget fallback) {
    if (_companyLogoBytes != null) {
      return Image.memory(
        _companyLogoBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    if (_companyLogoUrl != null && _companyLogoUrl!.isNotEmpty) {
      return Image.network(
        _companyLogoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return fallback;
  }

  static const _teamSizes = ['1-5', '6-20', '21-50', '50+'];
  static const _businessYears = [
    '<1',
    '1-2',
    '2-5',
    '5-10',
    '10+',
  ];

  @override
  void initState() {
    super.initState();
    _companyNameController = TextEditingController(text: widget.companyName);
    final profile = widget.initialProfile;
    _registrationController.text = profile?.registrationNumber ?? '';
    _areasController.text = profile?.serviceAreas.join(', ') ?? '';
    _organizationTypeController.text = profile?.organizationType ?? '';
    _descriptionController.text = profile?.description ?? '';
    _contactEmailController.text =
        _firstNonEmpty(profile?.contactEmail, widget.initialContactEmail);
    _contactPhoneController.text =
        _firstNonEmpty(profile?.contactPhone, widget.initialContactPhone);
    _representativePositionController.text =
        profile?.representativePosition ?? '';
    _teamSize = profile?.teamSize;
    _yearsInBusiness = profile?.yearsInBusiness;
    _verificationSubmissions = List.of(widget.verificationSubmissions);
    final logoPath = profile?.logoPath;
    if (logoPath != null && logoPath.isNotEmpty) {
      _logoPath = logoPath;
      _loadCompanyLogo(logoPath);
    }
  }

  @override
  void didUpdateWidget(covariant CompanyDetailsStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(
      oldWidget.verificationSubmissions,
      widget.verificationSubmissions,
    )) {
      _verificationSubmissions = List.of(widget.verificationSubmissions);
    }
    if (oldWidget.companyName != widget.companyName &&
        _companyNameController.text != widget.companyName) {
      _companyNameController.text = widget.companyName;
    }
    final profile = widget.initialProfile;
    final nextLogoPath = profile?.logoPath;
    if (nextLogoPath != null &&
        nextLogoPath.isNotEmpty &&
        nextLogoPath != _logoPath) {
      _logoPath = nextLogoPath;
      _loadCompanyLogo(nextLogoPath);
    }
    if (profile == null ||
        oldWidget.initialProfile != null ||
        oldWidget.categorySlug != widget.categorySlug) {
      return;
    }
    if (_registrationController.text.isEmpty &&
        profile.registrationNumber != null) {
      _registrationController.text = profile.registrationNumber!;
    }
    if (_areasController.text.isEmpty && profile.serviceAreas.isNotEmpty) {
      _areasController.text = profile.serviceAreas.join(', ');
    }
    _teamSize ??= profile.teamSize;
    _yearsInBusiness ??= profile.yearsInBusiness;
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _registrationController.dispose();
    _areasController.dispose();
    _organizationTypeController.dispose();
    _descriptionController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _representativePositionController.dispose();
    super.dispose();
  }

  static String _errorText(Object error) => switch (error) {
        StateError(:final message) => message.toString(),
        FormatException(:final message) => message,
        _ => userFacingErrorMessage(error),
      };

  static String _firstNonEmpty(String? preferred, String? fallback) {
    if (preferred?.trim().isNotEmpty == true) return preferred!;
    return fallback ?? '';
  }

  Future<void> _loadCompanyLogo(String path) async {
    try {
      final bytes = await widget.providerRepository.downloadCompanyLogo(path);
      if (mounted) setState(() => _companyLogoBytes = bytes);
    } catch (_) {
      try {
        final url = await widget.providerRepository.getCompanyLogoUrl(path);
        if (mounted) setState(() => _companyLogoUrl = url);
      } catch (_) {
        // Keep the upload affordance available if an old logo cannot be loaded.
      }
    }
  }

  Future<void> _pickCompanyLogo() async {
    if (_uploadingLogo) return;
    setState(() => _uploadingLogo = true);
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(
              label: 'Entity logo', extensions: ['jpg', 'jpeg', 'png']),
        ],
      );
      if (file == null) return;
      final extension = file.name.split('.').last.toLowerCase();
      final mimeType = switch (extension) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        _ => '',
      };
      if (mimeType.isEmpty) {
        throw const FormatException('Choose a JPG or PNG image.');
      }
      final bytes = await file.readAsBytes();
      final path = await widget.providerRepository.uploadCompanyLogo(
        categorySlug: widget.categorySlug,
        fileName: file.name,
        mimeType: mimeType,
        bytes: bytes,
      );
      await widget.providerRepository.saveCompanyLogo(
        categorySlug: widget.categorySlug,
        filePath: path,
      );
      String? url;
      try {
        url = await widget.providerRepository.getCompanyLogoUrl(path);
      } catch (_) {
        // Keep the in-memory preview even if signed URL generation fails.
      }
      if (mounted) {
        setState(() {
          _logoPath = path;
          _companyLogoBytes = bytes;
          if (url != null) _companyLogoUrl = url;
        });
        _notifyDraftChanged();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_errorText(error))));
      }
    } finally {
      if (mounted) setState(() => _uploadingLogo = false);
    }
  }

  ProviderCompanyProfile _currentProfile() => ProviderCompanyProfile(
        categorySlug: widget.categorySlug,
        entitySubtype: widget.entitySubtype,
        companyName: _companyNameController.text,
        logoPath: _logoPath ?? widget.initialProfile?.logoPath,
        registrationNumber: _registrationController.text,
        organizationType: _organizationTypeController.text,
        description: _descriptionController.text,
        contactEmail: _contactEmailController.text,
        contactPhone: _contactPhoneController.text,
        representativePosition: _representativePositionController.text,
        teamSize: _teamSize,
        yearsInBusiness: _yearsInBusiness,
        serviceAreas: _areasController.text
            .split(',')
            .map((area) => area.trim())
            .where((area) => area.isNotEmpty)
            .toSet()
            .toList(),
      );

  void _notifyDraftChanged() => widget.onDraftChanged(_currentProfile());

  Future<void> _pickCompanyDocument({
    Map<String, dynamic>? existing,
    String? selectedDocumentType,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final documentType = existing?['document_type']?.toString() ??
        selectedDocumentType ??
        'business_registration';
    final submissionId = existing?['id']?.toString();
    setState(() => _uploadingDocumentType = submissionId ?? documentType);
    try {
      final group = XTypeGroup(
        label: l10n.companyDocumentsTitle,
        extensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      final file = await openFile(acceptedTypeGroups: [group]);
      if (file == null) return;
      if (await file.length() > 5 * 1024 * 1024) {
        throw StateError(l10n.companyEvidenceTooLarge);
      }
      final bytes = await file.readAsBytes();
      final extension = file.name.split('.').last.toLowerCase();
      final mime = switch (extension) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'pdf' => 'application/pdf',
        _ => '',
      };
      if (mime.isEmpty) throw StateError(l10n.companyEvidenceUnsupported);
      final path =
          await widget.providerRepository.uploadCompanyVerificationDocument(
        categorySlug: widget.categorySlug,
        documentType: documentType,
        fileName: file.name,
        mimeType: mime,
        bytes: bytes,
      );
      await widget.providerRepository.saveCompanyDocument(
        categorySlug: widget.categorySlug,
        documentType: documentType,
        filePath: path,
        fileName: file.name,
        submissionId: submissionId,
      );
      final submissions = await widget.providerRepository
          .getCompanyVerificationSubmissions(widget.categorySlug);
      if (!mounted) return;
      setState(() => _verificationSubmissions = submissions);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.companyVerificationUploaded)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorText(error))),
      );
    } finally {
      if (mounted) setState(() => _uploadingDocumentType = null);
    }
  }

  Map<String, dynamic>? _submissionFor(String documentType) =>
      _orderedSubmissions.cast<Map<String, dynamic>?>().firstWhere(
            (row) => row?['document_type']?.toString() == documentType,
            orElse: () => null,
          );

  String _documentStatusLabel(AppLocalizations l10n, String? status) =>
      switch (status) {
        'pending' => l10n.companyVerificationPending,
        'approved' => l10n.companyVerificationVerified,
        'rejected' => l10n.companyVerificationRejected,
        _ => l10n.companyVerificationNotSubmitted,
      };

  Widget _companyDocumentRow({
    required String documentType,
    required String title,
    required AppLocalizations l10n,
    required ThemeData theme,
    required Color text2,
  }) {
    final submission = _submissionFor(documentType);
    final status = submission?['status']?.toString();
    final approved = status == 'approved';
    final pending = status == 'pending';
    final uploading = _uploadingDocumentType != null &&
        (_uploadingDocumentType == documentType ||
            _uploadingDocumentType == submission?['id']?.toString());
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  submission == null
                      ? l10n.companyVerificationNotSubmitted
                      : '${_documentStatusLabel(l10n, status)}${submission['file_name'] == null ? '' : ' · ${submission['file_name']}'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color:
                        status == 'rejected' ? theme.colorScheme.error : text2,
                  ),
                ),
                if (submission?['reject_reason'] != null)
                  Text(submission!['reject_reason'].toString(),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (approved)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.lock_outline_rounded,
                  size: 18, color: theme.disabledColor),
            )
          else
            Tooltip(
              message: pending
                  ? l10n.companyVerificationPending
                  : submission == null
                      ? 'Upload'
                      : 'Replace',
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.proPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: _uploadingDocumentType == null && !pending
                    ? () => _pickCompanyDocument(
                          selectedDocumentType: documentType,
                          existing: submission,
                        )
                    : null,
                icon: pending
                    ? const Icon(Icons.hourglass_top_rounded, size: 18)
                    : uploading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file_rounded, size: 18),
                label: pending
                    ? Text(l10n.companyVerificationPending)
                    : submission == null
                        ? const SizedBox.shrink()
                        : const Text('Replace'),
              ),
            ),
          if (submission != null)
            IconButton(
              tooltip: l10n.companyDocumentRemove,
              visualDensity: VisualDensity.compact,
              onPressed: null,
              disabledColor: theme.disabledColor,
              icon: const Icon(Icons.delete_outline, size: 19),
            ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _orderedSubmissions {
    final sorted = List<Map<String, dynamic>>.of(_verificationSubmissions);
    sorted.sort((a, b) => (b['created_at']?.toString() ?? '')
        .compareTo(a['created_at']?.toString() ?? ''));
    return sorted;
  }

  String _companyStatusLabel(AppLocalizations l10n) {
    final statuses = _verificationSubmissions
        .map((row) => row['status']?.toString())
        .toSet();
    if (statuses.contains('pending')) return l10n.companyVerificationPending;
    if (statuses.contains('rejected')) return l10n.companyVerificationRejected;
    if (statuses.contains('approved')) return l10n.companyVerificationVerified;
    return l10n.companyVerificationNotSubmitted;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_isTravelCompany && !widget.representativeAuthorized) {
      setState(() {
        _saveError =
            'Turn on “I am authorized to represent this business” before saving.';
      });
      return;
    }
    if (!_hasRequiredCompanyDocuments) {
      final l10n = AppLocalizations.of(context)!;
      setState(() => _saveError = widget.entitySubtype ==
              ProviderEntitySubtype.organization
          ? 'Organization registration + institutional authorization · ${l10n.requiredField}'
          : '${l10n.companyVerificationRegistration} + ${l10n.companyVerificationLicence} · ${l10n.requiredField}');
      return;
    }
    if (_companyNameController.text.trim().isEmpty) {
      setState(() => _saveError =
          widget.entitySubtype == ProviderEntitySubtype.organization
              ? 'Organization name is required.'
              : 'Company or business name is required.');
      return;
    }
    if (widget.representativeAuthorized &&
        widget.representativeName.trim().isEmpty) {
      setState(() => _saveError =
          'Add your name to your Profile or turn off the representative option.');
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final profile = _currentProfile();
    try {
      await widget.onSave(
        profile: profile.toJson(),
      );
      if (!mounted) return;
      if (_hasActivationStep) {
        setState(() {
          _saving = false;
          _saveError = null;
          _companySubstep = 2;
        });
        await _loadActivationRegistration();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = _errorText(error);
      });
    }
  }

  Future<void> _loadActivationRegistration() async {
    if (!mounted) return;
    setState(() {
      _loadingActivation = true;
      _activationError = null;
    });
    try {
      final registrations =
          await widget.providerRepository.getMyCategoryRegistrations();
      final match = registrations
          .where((item) =>
              item.categorySlug == widget.categorySlug &&
              item.identityType == ProviderCategoryType.company.name)
          .firstOrNull;
      if (!mounted) return;
      setState(() {
        _activationRegistration = match;
        _loadingActivation = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingActivation = false;
        _activationError = userFacingErrorMessage(error);
      });
    }
  }

  String _formatActivationAmount(int amountMinorUnits, String currencyCode) {
    final code = currencyCode.toUpperCase();
    final exponent = const {
      'BIF',
      'CLP',
      'DJF',
      'GNF',
      'ISK',
      'JPY',
      'KMF',
      'KRW',
      'PYG',
      'RWF',
      'UGX',
      'VND',
      'VUV',
      'XAF',
      'XOF',
      'XPF',
    }.contains(code)
        ? 0
        : 2;
    final divisor = exponent == 0 ? 1 : 100;
    final whole = amountMinorUnits ~/ divisor;
    final fraction = exponent == 0
        ? ''
        : '.${(amountMinorUnits % divisor).toString().padLeft(exponent, '0')}';
    final value = whole.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );
    return '$code $value$fraction';
  }

  CountryInfo _resolveCountryForCurrency(String? currencyCode) {
    final code = currencyCode?.toUpperCase();
    if (code != null && code.isNotEmpty) {
      for (final c in EastAfricaCountries.all) {
        if (c.currency.toUpperCase() == code) return c;
      }
    }
    return EastAfricaCountries.findByCode(widget.countryCode);
  }

  String _displayCategoryName() {
    final label = widget.categoryName.trim();
    if (label.isNotEmpty) return label;
    return widget.categorySlug
        .split('_')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Future<void> _openFlutterwavePaymentDrawer() async {
    final registration = _activationRegistration;
    final amountMinor = registration?.activationPriceMinorUnits;
    if (registration == null || amountMinor == null || amountMinor <= 0) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final currencyCode = registration.currencyCode ?? 'UGX';
    final priceFormatted = _formatActivationAmount(amountMinor, currencyCode);
    final categoryLabel = _displayCategoryName();
    final country = _resolveCountryForCurrency(currencyCode);

    final paid = await FlutterwaveCheckoutSheet.show(
      context,
      plan: SubscriptionPlan.provider,
      priceFormatted: priceFormatted,
      priceMinorUnits: amountMinor,
      country: country,
      orderTitle: l10n.categoryActivationFeeTitle,
      orderSubtitle: categoryLabel,
      processingFinalStepLabel: l10n.categoryActivationProcessingStep,
      successMessage: l10n.categoryActivationSuccessMessage(categoryLabel),
      onExecutePayment: () async {
        final payment =
            await widget.providerRepository.createCategoryActivationPayment(
          categorySlug: widget.categorySlug,
          identityType: ProviderCategoryType.company.name,
        );
        final status = payment['status']?.toString();
        if (status == 'already_activated' || status == 'payment_confirmed') {
          return payment['provider_tx_ref']?.toString() ?? 'ACTIVATED';
        }
        return payment['provider_tx_ref']?.toString();
      },
    );

    if (paid == true && mounted) {
      widget.onActivationCompleted?.call();
    }
  }

  Widget _buildCategoryActivationView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final text2 = colorScheme.onSurfaceVariant;
    final cardColor = colorScheme.surface;
    final cardBorder = colorScheme.outlineVariant;
    const accent = AppColors.proPurple;

    final categoryLabel = _displayCategoryName();
    final registration = _activationRegistration;
    final isAlreadyActive = registration?.activationActive == true;
    final amountMinor = registration?.activationPriceMinorUnits;
    final currencyCode = registration?.currencyCode ?? 'UGX';
    final hasPrice = amountMinor != null && amountMinor > 0;
    final servicesLabel = widget.serviceNames.isNotEmpty
        ? widget.serviceNames.join(', ')
        : categoryLabel;
    final isCompanyVerified = _verificationSubmissions.any(
          (row) => row['status']?.toString() == 'approved',
        ) ||
        registration?.verificationStatus == 'approved';

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              ProviderFlowProgress(
                step: 4,
                totalSteps: _totalFlowSteps,
                providerType: ProviderCategoryType.company,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.categoryActivationStepLabel(4, _totalFlowSteps),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                l10n.categoryActivationTitle,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.categoryActivationSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: text2,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.business_center_rounded,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.categoryActivationFeeTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                categoryLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: text2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Divider(
                        height: 1,
                        color: cardBorder,
                      ),
                    ),
                    if (_loadingActivation)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    else if (isAlreadyActive)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          l10n.categoryActivationAlreadyActive,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (hasPrice) ...[
                      Text(
                        _formatActivationAmount(amountMinor, currencyCode),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: accent.withValues(alpha: 0.7),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.credit_card_rounded,
                              size: 16,
                              color: colorScheme.onSurface,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.categoryActivationOneTimePayment,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Text(
                        _activationError ??
                            l10n.categoryActivationPriceUnavailable,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _activationError != null
                              ? colorScheme.error
                              : text2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _loadActivationRegistration,
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(l10n.categoryActivationRetry),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _ActivationCheckItem(
                text: isCompanyVerified
                    ? l10n.categoryActivationCheckApproved
                    : l10n.categoryActivationCheckSubmitted,
              ),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                text: l10n.categoryActivationCheckServices(servicesLabel),
              ),
              const SizedBox(height: 12),
              _ActivationCheckItem(
                text: l10n.categoryActivationCheckConfirmation,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isAlreadyActive
                    ? widget.onActivationCompleted
                    : (_loadingActivation || !hasPrice)
                        ? null
                        : _openFlutterwavePaymentDrawer,
                child: _loadingActivation
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isAlreadyActive
                            ? l10n.categoryActivationDoneButton
                            : l10n.categoryActivationPayButton,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTravelCompanyView(
    BuildContext context,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final text2 = theme.colorScheme.onSurfaceVariant;
    final cardBorder = theme.colorScheme.outlineVariant;
    final cardColor = theme.colorScheme.surface;
    const accent = AppColors.proPurple;

    Widget progress(int step) => ProviderFlowProgress(
          step: step,
          providerType: ProviderCategoryType.company,
        );

    Widget field({
      required TextEditingController controller,
      required String label,
      int maxLines = 1,
      TextInputType? keyboardType,
    }) =>
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          onChanged: (_) => _notifyDraftChanged(),
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        );

    if (_companySubstep == 0) {
      return Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                progress(2),
                const SizedBox(height: 12),
                Text(
                  'STEP 2 OF 3',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text('Company details', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Your logo, name and description are public. Registration number, contacts and documents are private.',
                  style: theme.textTheme.bodySmall?.copyWith(color: text2),
                ),
                const SizedBox(height: 16),
                Material(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  child: InkWell(
                    onTap: _uploadingLogo ? null : _pickCompanyLogo,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: cardBorder),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 62,
                            height: 62,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              border: Border.all(color: accent),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _uploadingLogo
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : _buildCompanyLogoImage(
                                    const Icon(
                                      Icons.business_rounded,
                                      size: 30,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _hasCompanyLogo
                                  ? 'Change company logo'
                                  : 'Add logo (optional)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(Icons.upload_rounded, color: accent),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                field(
                  controller: _companyNameController,
                  label: 'Company name (required)',
                ),
                const SizedBox(height: 12),
                field(
                  controller: _descriptionController,
                  label: 'Description',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                field(
                  controller: _contactEmailController,
                  label: 'Business email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                field(
                  controller: _contactPhoneController,
                  label: 'Business phone',
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                field(
                  controller: _registrationController,
                  label: 'Registration number',
                ),
                const SizedBox(height: 14),
                Text('Team size',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _ChoiceChips(
                  label: '',
                  values: _teamSizes,
                  selected: _teamSize,
                  labels: const ['1–5', '6–20', '21–50', '50+'],
                  onSelected: (value) {
                    setState(() => _teamSize = value);
                    _notifyDraftChanged();
                  },
                ),
                const SizedBox(height: 14),
                Text('Years in business',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _ChoiceChips(
                  label: '',
                  values: _businessYears,
                  selected: _yearsInBusiness,
                  labels: const ['Under 1', '1–2', '2–5', '5–10', '10+'],
                  onSelected: (value) {
                    setState(() => _yearsInBusiness = value);
                    _notifyDraftChanged();
                  },
                ),
                const SizedBox(height: 12),
                field(
                  controller: _areasController,
                  label: 'Where you work',
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: cardColor,
                border: Border(top: BorderSide(color: cardBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (_companyNameController.text.trim().isEmpty) {
                      setState(
                        () => _saveError =
                            'Company or business name is required.',
                      );
                      return;
                    }
                    setState(() {
                      _saveError = null;
                      _companySubstep = 1;
                    });
                  },
                  child: const Text('Next: proof and save'),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              progress(3),
              const SizedBox(height: 12),
              Text(
                'STEP 3 OF 3',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text('Verification', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Saving is allowed without documents. Your company goes live after both documents are approved.',
                style: theme.textTheme.bodySmall?.copyWith(color: text2),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    _companyDocumentRow(
                      documentType: 'business_registration',
                      title: 'Business registration certificate',
                      l10n: l10n,
                      theme: theme,
                      text2: text2,
                    ),
                    _companyDocumentRow(
                      documentType: 'business_licence',
                      title: 'Operating licence or permit',
                      l10n: l10n,
                      theme: theme,
                      text2: text2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'For example a trading or tourism licence',
                style: theme.textTheme.bodySmall?.copyWith(color: text2),
              ),
              const SizedBox(height: 12),
              Text(
                'JPG, PNG or PDF, up to 5 MB each',
                style: theme.textTheme.bodySmall?.copyWith(color: text2),
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'I am authorized to represent this business',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Switch(
                      value: widget.representativeAuthorized,
                      activeThumbColor: accent,
                      activeTrackColor: accent.withValues(alpha: 0.35),
                      trackOutlineColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.selected)
                            ? accent.withValues(alpha: 0.35)
                            : cardBorder,
                      ),
                      onChanged: (value) => widget.onPresentationChanged?.call({
                        'representative_authorized': value,
                        'display_mode':
                            value ? 'company_with_representative' : 'company',
                      }),
                    ),
                  ],
                ),
              ),
              if (!widget.representativeAuthorized ||
                  widget.representativeName.trim().isEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  !widget.representativeAuthorized
                      ? 'Required to save'
                      : 'Add your name to your Profile to continue.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: text2,
                  ),
                ),
              ],
              if (_saveError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _saveError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.serviceCount} ${widget.serviceCount == 1 ? 'service' : 'services'}',
                  style: theme.textTheme.bodySmall?.copyWith(color: text2),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saving ||
                            widget.serviceCount == 0 ||
                            _companyNameController.text.trim().isEmpty ||
                            !widget.representativeAuthorized ||
                            widget.representativeName.trim().isEmpty
                        ? null
                        : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save company profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompanyVerificationView(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final text2 = theme.colorScheme.onSurfaceVariant;
    final cardColor = theme.colorScheme.surface;
    final cardBorder = theme.colorScheme.outlineVariant;
    final nestedSurface = theme.colorScheme.surfaceContainerHighest;
    final isOrganization =
        widget.entitySubtype == ProviderEntitySubtype.organization;
    const accent = AppColors.proPurple;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              ProviderFlowProgress(
                step: 3,
                totalSteps: _totalFlowSteps,
                providerType: ProviderCategoryType.company,
              ),
              const SizedBox(height: 12),
              Text(
                'STEP 3 OF $_totalFlowSteps',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                isOrganization
                    ? 'Review and verify'
                    : l10n.companyVerificationTitle,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                widget.requireCompanyDocuments
                    ? isOrganization
                        ? 'Organization registration + institutional authorization · ${l10n.requiredField}'
                        : '${l10n.companyVerificationRegistration} + ${l10n.companyVerificationLicence} · ${l10n.requiredField}'
                    : 'Optional. Upload company documents for review by Nipanze.',
                style: theme.textTheme.bodySmall?.copyWith(color: text2),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isOrganization
                          ? 'Organization legitimacy review'
                          : l10n.companyVerificationTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: nestedSurface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      _companyStatusLabel(l10n),
                      style: theme.textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    _companyDocumentRow(
                      documentType: 'business_registration',
                      title: isOrganization
                          ? 'Organization registration / institutional legitimacy'
                          : l10n.companyVerificationRegistration,
                      l10n: l10n,
                      theme: theme,
                      text2: text2,
                    ),
                    _companyDocumentRow(
                      documentType: 'business_licence',
                      title: isOrganization
                          ? 'Institutional authorization (where applicable)'
                          : l10n.companyVerificationLicence,
                      l10n: l10n,
                      theme: theme,
                      text2: text2,
                    ),
                  ],
                ),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _saveError!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed:
                        _saving || !_hasRequiredCompanyDocuments ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.companySave),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_companySubstep == 2 && _hasActivationStep) {
      return _buildCategoryActivationView(context);
    }
    if (_companySubstep == 1) {
      return _isTravelCompany
          ? _buildTravelCompanyView(context)
          : _buildCompanyVerificationView(context);
    }
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = theme.colorScheme.surface;
    final cardBorder = theme.colorScheme.outlineVariant;
    final cardText = theme.colorScheme.onSurface;
    final cardMuted = theme.colorScheme.onSurfaceVariant;
    final nestedSurface = theme.colorScheme.surfaceContainerHighest;
    final successSurface =
        isDark ? const Color(0xFF173525) : const Color(0xFFDCF4E5);
    final successText =
        isDark ? const Color(0xFF9AD6A8) : const Color(0xFF168044);
    final warningSurface =
        isDark ? const Color(0xFF3A2B14) : const Color(0xFFFFF0D6);
    final warningText =
        isDark ? const Color(0xFFFFC66D) : const Color(0xFFAA6500);
    final text2 = theme.colorScheme.onSurfaceVariant;
    const accent = AppColors.proPurple;
    final allCount = widget.serviceCount + widget.roleCount;
    final representativeName = widget.representativeName.trim();
    final representativePhoto = widget.representativeAvatarUrl?.trim();
    final representativeInitials = representativeName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final entityName = widget.entitySubtype == ProviderEntitySubtype.company
        ? l10n.providerSubtypeCompany
        : l10n.providerSubtypeOrganization;
    final isOrganization =
        widget.entitySubtype == ProviderEntitySubtype.organization;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              ProviderFlowProgress(
                step: 2,
                totalSteps: _totalFlowSteps,
                providerType: ProviderCategoryType.company,
              ),
              const SizedBox(height: 12),
              Text('STEP 2 OF $_totalFlowSteps',
                  style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7)),
              const SizedBox(height: 5),
              Text(_isTravelCompany ? 'Company details' : '$entityName details',
                  style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                  _isTravelCompany
                      ? 'Your logo, name and description are public. Registration number, contacts and documents are private.'
                      : l10n.companyDetailsSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: text2)),
              const SizedBox(height: 16),
              Text(l10n.providerIdentityDisplayHeading,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Material(
                color: cardColor,
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  onTap: _uploadingLogo ? null : _pickCompanyLogo,
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: cardBorder),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 62,
                          height: 62,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: nestedSurface,
                            border: Border.all(color: accent),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _uploadingLogo
                              ? const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                )
                              : _buildCompanyLogoImage(
                                  const Icon(
                                    Icons.upload_rounded,
                                    color: accent,
                                    size: 26,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _hasCompanyLogo
                                    ? 'Change $entityName logo'
                                    : '$entityName logo',
                                style: TextStyle(
                                  color: cardText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Optional. JPG or PNG, up to 2 MB. A square image works best.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cardMuted,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                  '${isOrganization ? l10n.providerSubtypeOrganizationName : l10n.providerSubtypeCompanyName} *',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _companyNameController,
                readOnly: _companyIdentityLocked,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  suffixIcon: _companyIdentityLocked
                      ? const Icon(Icons.lock_outline_rounded, size: 18)
                      : null,
                ),
                onChanged: _companyIdentityLocked
                    ? null
                    : (value) {
                        setState(() {});
                        widget.onPresentationChanged?.call({
                          'display_name': value,
                        });
                      },
              ),
              const SizedBox(height: 5),
              Text(
                  _companyIdentityLocked
                      ? l10n.providerCompanyNameLocked
                      : isOrganization
                          ? 'Enter the official organization name.'
                          : l10n.providerCompanyNameRequired,
                  style: theme.textTheme.bodySmall?.copyWith(color: text2)),
              if (isOrganization) ...[
                const SizedBox(height: 14),
                Text('Organization type',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: _organizationTypeController,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'For example, NGO, SACCO or school',
                    counterText: '',
                  ),
                  onChanged: (_) => _notifyDraftChanged(),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                  isOrganization
                      ? 'Organization description'
                      : 'Business description',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLength: 2000,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Describe your entity and the services it provides',
                  counterText: '',
                ),
                onChanged: (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 14),
              Text(
                  isOrganization
                      ? 'Official contact details'
                      : 'Business contact details',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _contactEmailController,
                maxLength: 254,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                  counterText: '',
                ),
                onChanged: (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _contactPhoneController,
                maxLength: 30,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Phone',
                  counterText: '',
                ),
                onChanged: (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 14),
              Visibility(
                visible: !_isTravelCompany,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border.all(color: cardBorder),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.providerIdentityAuthority,
                                style: TextStyle(
                                  color: cardText,
                                  fontWeight: FontWeight.w700,
                                )),
                            const SizedBox(height: 3),
                            Text(
                              l10n.providerIdentityRepresentativeHelper,
                              style: TextStyle(color: cardMuted, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: widget.representativeAuthorized,
                        thumbColor: WidgetStateProperty.resolveWith((states) =>
                            states.contains(WidgetState.selected)
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant),
                        trackColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? accent
                                : isDark
                                    ? theme.colorScheme.surfaceContainerHighest
                                    : theme.colorScheme.outlineVariant),
                        trackOutlineColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? accent
                                : theme.colorScheme.outlineVariant),
                        onChanged: (value) =>
                            widget.onPresentationChanged?.call({
                          'representative_authorized': value,
                          'display_mode':
                              value ? 'company_with_representative' : 'company',
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.representativeAuthorized) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _representativePositionController,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Representative position (optional)',
                    counterText: '',
                  ),
                  onChanged: (_) => _notifyDraftChanged(),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: nestedSurface,
                    border: Border.all(color: cardBorder),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          shape: BoxShape.circle,
                        ),
                        child: representativePhoto?.isNotEmpty == true
                            ? Image.network(
                                representativePhoto!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Text(
                                    representativeInitials.isEmpty
                                        ? '•'
                                        : representativeInitials,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  representativeInitials.isEmpty
                                      ? '•'
                                      : representativeInitials,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.providerIdentityRepresentativeName,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: text2)),
                            Text(
                              representativeName.isEmpty
                                  ? 'Profile name not set'
                                  : representativeName,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text('Name and photo from your Profile',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: text2)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: representativeName.isEmpty
                              ? warningSurface
                              : successSurface,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              representativeName.isEmpty
                                  ? Icons.sync_problem_rounded
                                  : Icons.check_rounded,
                              size: 13,
                              color: representativeName.isEmpty
                                  ? warningText
                                  : successText,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              representativeName.isEmpty
                                  ? 'Not synced'
                                  : 'Synced',
                              style: TextStyle(
                                color: representativeName.isEmpty
                                    ? warningText
                                    : successText,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.onChangeProfile != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: widget.onChangeProfile,
                      style: TextButton.styleFrom(
                        foregroundColor: accent,
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                      ),
                      child: Text(l10n.providerCompanyNameEdit),
                    ),
                  ),
              ],
              const SizedBox(height: 18),
              Text(l10n.providerIdentityPublicPreview,
                  style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: AppFonts.heading,
                      fontSize: 10,
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6)),
              const SizedBox(height: 7),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: nestedSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _buildCompanyLogoImage(
                        Icon(
                          isOrganization
                              ? Icons.account_balance_outlined
                              : Icons.business_outlined,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.companyName,
                              style: TextStyle(
                                color: cardText,
                                fontWeight: FontWeight.w700,
                              )),
                          if (widget.representativeAuthorized &&
                              widget.representativeName.trim().isNotEmpty)
                            Text(
                                l10n.providerIdentityRepresentedBy(
                                    widget.representativeName),
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: cardMuted)),
                          if (widget.categoryName.isNotEmpty)
                            Text(widget.categoryName,
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: cardMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                  isOrganization
                      ? 'Organization information'
                      : l10n.companyDetailsTitle,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(
                  isOrganization
                      ? 'Registration information (where applicable)'
                      : l10n.companyRegistrationNumber,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _registrationController,
                readOnly: _companyIdentityLocked,
                maxLength: 40,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: l10n.companyRegistrationNumber,
                  counterText: '',
                  suffixIcon: _companyIdentityLocked
                      ? const Icon(Icons.lock_outline_rounded, size: 18)
                      : null,
                ),
                onChanged: _companyIdentityLocked
                    ? null
                    : (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 12),
              _ChoiceChips(
                label: l10n.companyTeamSize,
                values: _teamSizes,
                selected: _teamSize,
                onSelected: (value) {
                  setState(() => _teamSize = value);
                  _notifyDraftChanged();
                },
                labels: [
                  l10n.companyTeamOneToFive,
                  l10n.companyTeamSixToTwenty,
                  l10n.companyTeamTwentyOneToFifty,
                  l10n.companyTeamFiftyPlus,
                ],
              ),
              const SizedBox(height: 14),
              _ChoiceChips(
                label: l10n.companyYearsInBusiness,
                values: _businessYears,
                selected: _yearsInBusiness,
                onSelected: (value) {
                  setState(() => _yearsInBusiness = value);
                  _notifyDraftChanged();
                },
                labels: _isTravelCompany
                    ? const ['Under 1', '1–2', '2–5', '5–10', '10+']
                    : [
                        l10n.companyYearsUnderOne,
                        l10n.companyYearsOneToTwo,
                        l10n.companyYearsThreeToFive,
                        l10n.companyYearsSixToTen,
                        l10n.companyYearsTenPlus,
                      ],
              ),
              const SizedBox(height: 18),
              Text(l10n.companyServiceAreas,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _areasController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: widget.locationHint?.trim().isNotEmpty == true
                      ? widget.locationHint
                      : l10n.locationLabel,
                ),
                onChanged: (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 5),
              Text(l10n.companyServiceAreasHint,
                  style: theme.textTheme.bodySmall?.copyWith(color: text2)),
              if (_saveError != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(_saveError!,
                      style: TextStyle(color: theme.colorScheme.error)),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(top: BorderSide(color: cardBorder)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(children: [
                Text(
                  _isTravelCompany
                      ? '${widget.serviceCount} ${widget.serviceCount == 1 ? 'service' : 'services'}'
                      : l10n.companySelectionCount(
                          widget.serviceCount, widget.roleCount),
                  style: theme.textTheme.bodySmall?.copyWith(color: text2),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saving ||
                            (_isTravelCompany
                                ? widget.serviceCount == 0
                                : allCount == 0)
                        ? null
                        : () {
                            if (_companyNameController.text.trim().isEmpty) {
                              setState(() => _saveError = widget
                                          .entitySubtype ==
                                      ProviderEntitySubtype.organization
                                  ? 'Organization name is required.'
                                  : 'Company or business name is required.');
                              return;
                            }
                            setState(() {
                              _saveError = null;
                              _companySubstep = 1;
                            });
                          },
                    child: Text(
                      _isTravelCompany
                          ? 'Next: proof and save'
                          : 'Next: review and verify',
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceChips extends StatelessWidget {
  const _ChoiceChips({
    required this.label,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.labels,
  });

  final String label;
  final List<String> values;
  final String? selected;
  final ValueChanged<String> onSelected;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    const accent = AppColors.proPurple;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 7),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (var i = 0; i < values.length; i++)
              ChoiceChip(
                label: Text(labels[i]),
                selected: selected == values[i],
                onSelected: (_) => onSelected(values[i]),
                selectedColor: accent.withValues(alpha: isDark ? 0.2 : 0.1),
                backgroundColor:
                    isDark ? colors.surfaceContainerHighest : colors.surface,
                side: BorderSide(
                  color: selected == values[i] ? accent : colors.outlineVariant,
                ),
                checkmarkColor: accent,
                labelStyle: TextStyle(
                  color:
                      selected == values[i] ? accent : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
      ],
    );
  }
}

class _ActivationCheckItem extends StatelessWidget {
  const _ActivationCheckItem({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.check_rounded,
            size: 18,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
