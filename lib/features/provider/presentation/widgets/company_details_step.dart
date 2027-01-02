import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/entities/provider_company_profile.dart';
import '../../domain/repositories/provider_repository_interface.dart';
import 'category_activation_step.dart';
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
    this.initialLogoBytes,
    this.previewMode = false,
    this.draftMode = false,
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
  final Uint8List? initialLogoBytes;
  final bool previewMode;
  final bool draftMode;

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
  bool _logoRemoved = false;
  Uint8List? _companyLogoBytes;
  bool _uploadingLogo = false;
  bool _loadingLogo = false;
  int _companySubstep = 0;

  bool get _hasActivationStep =>
      widget.enableCategoryActivationStep && !widget.draftMode;

  bool get _readOnly => widget.previewMode && !widget.draftMode;

  int get _totalFlowSteps => ProviderFlowProgress.defaultTotalSteps;

  bool get _isTravelCompany => widget.categorySlug == 'travel_international';

  bool get _companyIdentityLocked => _verificationSubmissions.any(
        (submission) => submission['status']?.toString() == 'approved',
      );

  bool get _hasCompanyLogo =>
      !_logoRemoved &&
      (_companyLogoBytes != null ||
          (_companyLogoUrl != null && _companyLogoUrl!.isNotEmpty) ||
          (_logoPath != null && _logoPath!.isNotEmpty));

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
    _companyLogoBytes = widget.initialLogoBytes;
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
      _loadingLogo = _companyLogoBytes == null;
      _loadCompanyLogo(logoPath, setLoadingState: false);
    } else if (_companyLogoBytes == null && widget.categorySlug.isNotEmpty) {
      _loadExistingCompanyLogoFromProfile();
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
    if (oldWidget.initialLogoBytes != widget.initialLogoBytes &&
        widget.initialLogoBytes != null) {
      _companyLogoBytes = widget.initialLogoBytes;
    }
    final nextLogoPath = profile?.logoPath;
    if (nextLogoPath != null &&
        nextLogoPath.isNotEmpty &&
        nextLogoPath != _logoPath) {
      _logoPath = nextLogoPath;
      _logoRemoved = false;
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

  Future<void> _loadExistingCompanyLogoFromProfile() async {
    try {
      final savedProfile = await widget.providerRepository
          .getCompanyProfile(widget.categorySlug);
      final logoPath = savedProfile?.logoPath;
      if (!mounted ||
          _logoRemoved ||
          (_logoPath != null && _logoPath!.isNotEmpty) ||
          _companyLogoBytes != null ||
          logoPath == null ||
          logoPath.isEmpty) {
        return;
      }
      setState(() => _logoPath = logoPath);
      await _loadCompanyLogo(logoPath);
    } catch (_) {
      // Keep the upload affordance available if the profile lookup fails.
    }
  }

  Future<void> _loadCompanyLogo(
    String path, {
    bool setLoadingState = true,
  }) async {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      if (mounted && _logoPath == path && !_logoRemoved) {
        setState(() {
          _companyLogoUrl = path;
          _loadingLogo = false;
        });
      }
      return;
    }
    if (setLoadingState &&
        mounted &&
        _companyLogoBytes == null &&
        (_companyLogoUrl == null || _companyLogoUrl!.isEmpty)) {
      setState(() => _loadingLogo = true);
    }
    try {
      final bytes = await widget.providerRepository.downloadCompanyLogo(path);
      if (mounted && _logoPath == path && !_logoRemoved) {
        setState(() => _companyLogoBytes = bytes);
      }
    } catch (_) {
      try {
        final url = await widget.providerRepository.getCompanyLogoUrl(path);
        if (mounted && _logoPath == path && !_logoRemoved) {
          setState(() => _companyLogoUrl = url);
        }
      } catch (_) {
        // Keep the upload affordance available if an old logo cannot be loaded.
      }
    } finally {
      if (mounted && _logoPath == path) {
        setState(() => _loadingLogo = false);
      }
    }
  }

  Future<void> _pickCompanyLogo() async {
    if (widget.previewMode || _uploadingLogo) return;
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
          _logoRemoved = false;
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
        logoPath: _logoRemoved
            ? null
            : (_logoPath ?? widget.initialProfile?.logoPath),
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

  void _notifyDraftChanged() {
    if (!_readOnly) widget.onDraftChanged(_currentProfile());
  }

  Future<void> _pickCompanyDocument({
    Map<String, dynamic>? existing,
    String? selectedDocumentType,
  }) async {
    if (_readOnly) return;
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

  Future<void> _removeCompanyDocument(Map<String, dynamic> submission) async {
    if (_readOnly) return;
    final submissionId = submission['id']?.toString();
    if (submissionId == null || submissionId.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.companyDocumentRemove),
        content: Text(l10n.providerEvidenceRemoveConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.companyDocumentRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _uploadingDocumentType = submissionId);
    try {
      await widget.providerRepository.removeCompanyDocument(submissionId);
      final submissions = await widget.providerRepository
          .getCompanyVerificationSubmissions(widget.categorySlug);
      if (!mounted) return;
      setState(() => _verificationSubmissions = submissions);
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
                  : widget.previewMode
                      ? 'Switch identities to upload'
                      : submission == null
                          ? 'Upload'
                          : 'Replace',
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.proPurple,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: !widget.previewMode &&
                        !approved &&
                        _uploadingDocumentType == null &&
                        !pending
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
              onPressed: !_readOnly &&
                      !approved &&
                      _uploadingDocumentType == null &&
                      submission['id'] != null
                  ? () => _removeCompanyDocument(submission)
                  : null,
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
    if (_readOnly || _saving) return;
    if (!widget.draftMode &&
        _isTravelCompany &&
        !widget.representativeAuthorized) {
      setState(() {
        _saveError =
            'Turn on “I am authorized to represent this business” before saving.';
      });
      return;
    }
    if (!widget.draftMode && !_hasRequiredCompanyDocuments) {
      final l10n = AppLocalizations.of(context)!;
      setState(() => _saveError = widget.entitySubtype ==
              ProviderEntitySubtype.organization
          ? 'Organization registration + institutional authorization · ${l10n.requiredField}'
          : '${l10n.companyVerificationRegistration} + ${l10n.companyVerificationLicence} · ${l10n.requiredField}');
      return;
    }
    if (!widget.draftMode && _companyNameController.text.trim().isEmpty) {
      setState(() => _saveError =
          widget.entitySubtype == ProviderEntitySubtype.organization
              ? 'Organization name is required.'
              : 'Company or business name is required.');
      return;
    }
    if (!widget.draftMode &&
        widget.representativeAuthorized &&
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
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveError = _errorText(error);
      });
    }
  }

  Widget _buildCategoryActivationView(BuildContext context) {
    return CategoryActivationStep(
      categorySlug: widget.categorySlug,
      providerType: ProviderCategoryType.company,
      providerRepository: widget.providerRepository,
      categoryName: widget.categoryName,
      serviceNames: widget.serviceNames,
      countryCode: widget.countryCode,
      step: 4,
      totalSteps: _totalFlowSteps,
      onActivationCompleted: widget.previewMode
          ? _returnFromActivationPreview
          : widget.onActivationCompleted,
      onNotNow: widget.previewMode
          ? _returnFromActivationPreview
          : widget.onActivationCompleted,
      onResubmit: () {
        if (mounted) setState(() => _companySubstep = 1);
      },
      previewMode: widget.previewMode,
    );
  }

  void _returnFromActivationPreview() {
    if (mounted) setState(() => _companySubstep = 1);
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
          totalSteps: _totalFlowSteps,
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
          readOnly: _readOnly,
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
                    onTap: widget.previewMode || _uploadingLogo
                        ? null
                        : _pickCompanyLogo,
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
                            child: _uploadingLogo ||
                                    (_loadingLogo &&
                                        _companyLogoBytes == null &&
                                        (_companyLogoUrl == null ||
                                            _companyLogoUrl!.isEmpty))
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
                    if (_readOnly) return;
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
                    if (_readOnly) return;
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
                    if (!widget.previewMode &&
                        _companyNameController.text.trim().isEmpty) {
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
                      onChanged: _readOnly
                          ? null
                          : (value) => widget.onPresentationChanged?.call({
                                'representative_authorized': value,
                                'display_mode': value
                                    ? 'company_with_representative'
                                    : 'company',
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
                    onPressed: _readOnly ||
                            _saving ||
                            (!widget.draftMode &&
                                (widget.serviceCount == 0 ||
                                    _companyNameController.text
                                        .trim()
                                        .isEmpty ||
                                    !widget.representativeAuthorized ||
                                    widget.representativeName.trim().isEmpty))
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
                        : Text(widget.draftMode
                            ? 'Save Draft'
                            : widget.previewMode
                                ? 'Switch identities to save'
                                : 'Save company profile'),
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
                    onPressed: _readOnly
                        ? _hasActivationStep
                            ? () => setState(() => _companySubstep = 2)
                            : null
                        : _saving ||
                                (!widget.draftMode &&
                                    !_hasRequiredCompanyDocuments)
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
                        : Text(widget.draftMode
                            ? 'Save Draft'
                            : widget.previewMode
                                ? _hasActivationStep
                                    ? 'View activation requirements'
                                    : 'Switch identities to save'
                                : l10n.companySave),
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
    final text2 = theme.colorScheme.onSurfaceVariant;
    const accent = AppColors.proPurple;
    final allCount = widget.serviceCount + widget.roleCount;
    final representativeName = widget.representativeName.trim();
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
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border.all(color: cardBorder),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 9),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: widget.previewMode || _uploadingLogo
                                ? null
                                : _pickCompanyLogo,
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  foregroundPainter: _hasCompanyLogo
                                      ? null
                                      : const _DashedRoundedRectPainter(
                                          color: accent),
                                  child: Container(
                                    width: 58,
                                    height: 58,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      color: nestedSurface,
                                      border: _hasCompanyLogo
                                          ? Border.all(
                                              color: cardBorder,
                                            )
                                          : null,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: _uploadingLogo ||
                                            (_loadingLogo &&
                                                _companyLogoBytes == null &&
                                                (_companyLogoUrl == null ||
                                                    _companyLogoUrl!.isEmpty))
                                        ? const Center(
                                            child: SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            ),
                                          )
                                        : _buildCompanyLogoImage(
                                            _hasCompanyLogo
                                                ? Icon(
                                                    Icons.image_outlined,
                                                    color: cardMuted,
                                                    size: 24,
                                                  )
                                                : const Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                          Icons
                                                              .add_photo_alternate_outlined,
                                                          color: accent,
                                                          size: 18),
                                                      Text('Add logo',
                                                          style: TextStyle(
                                                              color: accent,
                                                              fontSize: 8)),
                                                    ],
                                                  ),
                                          ),
                                  ),
                                ),
                                if (_hasCompanyLogo && !_readOnly)
                                  Positioned(
                                    right: -4,
                                    bottom: -4,
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: cardColor,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.photo_camera_outlined,
                                        size: 12,
                                        color: theme.colorScheme.onPrimary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${isOrganization ? l10n.providerSubtypeOrganizationName : l10n.providerSubtypeCompanyName} *',
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 3),
                                TextField(
                                  controller: _companyNameController,
                                  readOnly: _readOnly || _companyIdentityLocked,
                                  textCapitalization: TextCapitalization.words,
                                  style: theme.textTheme.bodyMedium,
                                  decoration: InputDecoration(
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 11),
                                    suffixIcon: _companyIdentityLocked
                                        ? const Icon(Icons.lock_outline_rounded,
                                            size: 15)
                                        : null,
                                    suffixIconConstraints:
                                        const BoxConstraints.tightFor(
                                            width: 28, height: 36),
                                  ),
                                  onChanged: _readOnly || _companyIdentityLocked
                                      ? null
                                      : (value) {
                                          setState(() {});
                                          widget.onPresentationChanged?.call({
                                            'display_name': value,
                                          });
                                        },
                                ),
                                if (widget.representativeAuthorized &&
                                    representativeName.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.providerIdentityRepresentedBy(
                                        representativeName),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: accent,
                                      fontSize: 9,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 9),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _hasCompanyLogo
                                      ? 'Your saved logo · tap to change'
                                      : _companyIdentityLocked
                                          ? l10n.providerCompanyNameLocked
                                          : 'Logo optional · JPG or PNG, up to 2 MB',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: cardMuted, fontSize: 10),
                                ),
                              ),
                              if (_hasCompanyLogo && !_readOnly)
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _logoPath = null;
                                      _logoRemoved = true;
                                      _loadingLogo = false;
                                      _companyLogoBytes = null;
                                      _companyLogoUrl = null;
                                    });
                                    _notifyDraftChanged();
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: theme.colorScheme.error,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 0),
                                    minimumSize: const Size(0, 24),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Remove',
                                      style: TextStyle(fontSize: 10)),
                                ),
                            ],
                          ),
                          if (_hasCompanyLogo && _companyIdentityLocked) ...[
                            const SizedBox(height: 2),
                            Text(
                              l10n.providerCompanyNameLocked,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: cardMuted, fontSize: 9),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Divider(height: 1, color: cardBorder),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Also show me as representative',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cardText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  l10n.providerIdentityRepresentativeHelper,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: cardMuted,
                                      height: 1.15,
                                      fontSize: 9),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 52,
                            height: 32,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Transform.scale(
                                scale: 0.72,
                                alignment: Alignment.centerRight,
                                child: Switch(
                                  value: widget.representativeAuthorized,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  thumbColor: WidgetStateProperty.resolveWith(
                                      (states) => states
                                              .contains(WidgetState.selected)
                                          ? theme.colorScheme.onPrimary
                                          : theme.colorScheme.onSurfaceVariant),
                                  trackColor: WidgetStateProperty.resolveWith(
                                      (states) =>
                                          states.contains(WidgetState.selected)
                                              ? accent
                                              : isDark
                                                  ? theme.colorScheme
                                                      .surfaceContainerHighest
                                                  : theme.colorScheme
                                                      .outlineVariant),
                                  trackOutlineColor: WidgetStateProperty
                                      .resolveWith((states) => states
                                              .contains(WidgetState.selected)
                                          ? accent
                                          : theme.colorScheme.outlineVariant),
                                  onChanged: _readOnly
                                      ? null
                                      : (value) =>
                                          widget.onPresentationChanged?.call({
                                            'representative_authorized': value,
                                            'display_mode': value
                                                ? 'company_with_representative'
                                                : 'company',
                                          }),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isOrganization) ...[
                const SizedBox(height: 14),
                Text('Organization type',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: _organizationTypeController,
                  readOnly: _readOnly,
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
                readOnly: _readOnly,
                maxLength: 2000,
                maxLines: 2,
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
                readOnly: _readOnly,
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
                readOnly: _readOnly,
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
              Text(
                  isOrganization
                      ? 'Registration information (where applicable)'
                      : l10n.companyRegistrationNumber,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: _registrationController,
                readOnly: _readOnly || _companyIdentityLocked,
                maxLength: 40,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: l10n.companyRegistrationNumber,
                  counterText: '',
                  suffixIcon: _companyIdentityLocked
                      ? const Icon(Icons.lock_outline_rounded, size: 18)
                      : null,
                ),
                onChanged: _readOnly || _companyIdentityLocked
                    ? null
                    : (_) => _notifyDraftChanged(),
              ),
              const SizedBox(height: 12),
              _ChoiceChips(
                label: l10n.companyTeamSize,
                values: _teamSizes,
                selected: _teamSize,
                onSelected: _readOnly
                    ? null
                    : (value) {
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
                onSelected: _readOnly
                    ? null
                    : (value) {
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
                readOnly: _readOnly,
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

class _DashedRoundedRectPainter extends CustomPainter {
  const _DashedRoundedRectPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(10),
        ),
      );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 3).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 5;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) =>
      oldDelegate.color != color;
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
  final ValueChanged<String>? onSelected;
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
                onSelected:
                    onSelected == null ? null : (_) => onSelected!(values[i]),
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
