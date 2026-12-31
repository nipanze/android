// lib/features/provider/presentation/cubit/capabilities_cubit.dart

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/offline_service.dart';
import '../../domain/entities/provider_capability.dart';
import '../../domain/entities/provider_category_activation.dart';
import '../../domain/entities/provider_category_type.dart';
import '../../domain/entities/provider_opportunity.dart';
import '../../domain/repositories/provider_repository_interface.dart';
import 'capabilities_state.dart';

@injectable
class CapabilitiesCubit extends Cubit<CapabilitiesState> {
  CapabilitiesCubit(this._repo) : super(const CapabilitiesInitial()) {
    _connectionSubscription = OfflineService().onReconnected.listen((_) {
      if (!isClosed) unawaited(loadWithOpportunities());
    });
  }

  final IProviderRepository _repo;
  late final StreamSubscription<void> _connectionSubscription;
  final Map<String, DateTime> _confirmedActivations = {};

  void _emitIfOpen(CapabilitiesState nextState) {
    if (!isClosed) emit(nextState);
  }

  List<ProviderCapability> _applyConfirmedActivations(
    List<ProviderCapability> capabilities,
  ) {
    final capabilityIds =
        capabilities.map((capability) => capability.id).toSet();
    _confirmedActivations.removeWhere((id, _) => !capabilityIds.contains(id));
    return capabilities.map((capability) {
      final activatedAt = _confirmedActivations[capability.id];
      if (activatedAt == null) return capability;
      if (capability.activationStatus == 'active' ||
          capability.activationStatus == 'expired' ||
          capability.activationStatus == 'suspended' ||
          (capability.activationStatus != null &&
              !const {'inactive', 'ready', 'draft'}
                  .contains(capability.activationStatus))) {
        _confirmedActivations.remove(capability.id);
        return capability;
      }
      return capability.markActivated(at: activatedAt);
    }).toList();
  }

  Future<Map<String, ProviderCategoryType>> _loadCategoryTypes() async {
    try {
      return await _repo.getMyCategoryTypes();
    } catch (_) {
      // Type preferences are additive and must not block the existing service list.
      return const {};
    }
  }

  Future<List<ProviderCategoryActivation>> _loadCategoryActivations() async {
    try {
      return await _repo.getCategoryActivations();
    } catch (_) {
      // Category activations are additive and must not block the service list.
      return const [];
    }
  }

  Future<void> load() async {
    if (state is! CapabilitiesLoaded) {
      _emitIfOpen(const CapabilitiesLoading());
    }
    try {
      final results = await Future.wait<Object>([
        _repo.getProviderCapabilities(),
        _repo.capabilityProfilesEnabled(),
        _repo.workProfilesEnabled(),
        _loadCategoryTypes(),
        _loadCategoryActivations(),
      ]);
      final caps =
          _applyConfirmedActivations(results[0] as List<ProviderCapability>);
      final enabled = results[1] as bool;
      final workEnabled = results[2] as bool;
      final categoryTypes = results[3] as Map<String, ProviderCategoryType>;
      final categoryActivations =
          results[4] as List<ProviderCategoryActivation>;
      _emitIfOpen(CapabilitiesLoaded(
        capabilities: caps,
        capabilityProfilesEnabled: enabled,
        workProfilesEnabled: workEnabled,
        categoryTypes: categoryTypes,
        categoryActivations: categoryActivations,
      ));
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
    }
  }

  Future<void> loadWithOpportunities({bool rethrowOnError = false}) async {
    if (state is! CapabilitiesLoaded) {
      _emitIfOpen(const CapabilitiesLoading());
    }
    try {
      final results = await Future.wait<Object>([
        _repo.getProviderCapabilities(),
        _repo.getProviderOpportunities(),
        _repo.capabilityProfilesEnabled(),
        _repo.workProfilesEnabled(),
        _loadCategoryTypes(),
        _loadCategoryActivations(),
      ]);
      final caps =
          _applyConfirmedActivations(results[0] as List<ProviderCapability>);
      final opps = results[1] as List<ProviderOpportunity>;
      final enabled = results[2] as bool;
      final workEnabled = results[3] as bool;
      final categoryTypes = results[4] as Map<String, ProviderCategoryType>;
      final categoryActivations =
          results[5] as List<ProviderCategoryActivation>;
      _emitIfOpen(CapabilitiesLoaded(
        capabilities: caps,
        opportunities: opps,
        capabilityProfilesEnabled: enabled,
        workProfilesEnabled: workEnabled,
        categoryTypes: categoryTypes,
        categoryActivations: categoryActivations,
      ));
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      if (rethrowOnError) rethrow;
    }
  }

  Future<void> addCapabilities(
    List<String> slugs, {
    String? categorySlug,
    Map<String, Map<String, dynamic>> metadataBySlug = const {},
  }) async {
    await addCapabilitiesAndReport(
      slugs,
      categorySlug: categorySlug,
      metadataBySlug: metadataBySlug,
    );
  }

  Future<bool> addCapabilitiesAndReport(
    List<String> slugs, {
    String? categorySlug,
    Map<String, Map<String, dynamic>> metadataBySlug = const {},
  }) async {
    try {
      await _repo.addCapabilities(
        slugs,
        categorySlug: categorySlug,
        metadataBySlug: metadataBySlug,
      );
      return true;
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      return false;
    }
  }

  Future<void> saveCapabilitiesBulk({
    required List<Map<String, dynamic>> items,
    String? categorySlug,
    List<String> removeSlugs = const [],
  }) async {
    try {
      await _repo.saveProviderCapabilitiesBulk(
        items: items,
        categorySlug: categorySlug,
        removeSlugs: removeSlugs,
      );
      await loadWithOpportunities();
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded ||
          parseSupabaseError(e) is! NetworkException) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  Future<void> setCapabilityPaused({
    required String providerCapabilityId,
    required bool paused,
  }) async {
    try {
      await _repo.setCapabilityPaused(
        providerCapabilityId: providerCapabilityId,
        paused: paused,
      );
      await loadWithOpportunities();
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded ||
          parseSupabaseError(e) is! NetworkException) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
    }
  }

  Future<Map<String, dynamic>> createCategoryActivationPayment({
    required String categorySlug,
    required String identityType,
    required String paymentReference,
  }) {
    return _repo.createCategoryActivationPayment(
      categorySlug: categorySlug,
      identityType: identityType,
      paymentReference: paymentReference,
    );
  }

  Future<void> activateCapability({
    required String providerCapabilityId,
  }) async {
    try {
      await _repo.activateCapability(
        providerCapabilityId: providerCapabilityId,
      );
      final activatedAt = DateTime.now();
      _confirmedActivations[providerCapabilityId] = activatedAt;
      final current = state;
      if (!isClosed &&
          current is CapabilitiesLoaded &&
          current.capabilities
              .any((capability) => capability.id == providerCapabilityId)) {
        _emitIfOpen(CapabilitiesLoaded(
          capabilities: current.capabilities
              .map((capability) => capability.id == providerCapabilityId
                  ? capability.markActivated(at: activatedAt)
                  : capability)
              .toList(),
          opportunities: current.opportunities,
          capabilityProfilesEnabled: current.capabilityProfilesEnabled,
          workProfilesEnabled: current.workProfilesEnabled,
          categoryTypes: current.categoryTypes,
          categoryActivations: current.categoryActivations,
        ));
      }
      await loadWithOpportunities();
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  Future<void> removeCapability(String providerCapabilityId) async {
    try {
      await _repo.removeCapability(providerCapabilityId);
      await loadWithOpportunities();
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  Future<void> hideProviderCategory({
    required String categorySlug,
    required String identityType,
  }) async {
    try {
      await _repo.hideProviderCategory(
        categorySlug: categorySlug,
        identityType: identityType,
      );
      await loadWithOpportunities(rethrowOnError: true);
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  Future<void> restoreProviderCategory({
    required String categorySlug,
    required String identityType,
  }) async {
    try {
      await _repo.restoreProviderCategory(
        categorySlug: categorySlug,
        identityType: identityType,
      );
      await loadWithOpportunities(rethrowOnError: true);
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  Future<void> cancelCapabilityRemoval(String providerCapabilityId) async {
    try {
      await _repo.cancelCapabilityRemoval(providerCapabilityId);
      await loadWithOpportunities();
    } catch (e) {
      OfflineService().reportRequestFailure(e);
      if (state is! CapabilitiesLoaded) {
        _emitIfOpen(CapabilitiesError(userFacingErrorMessage(e)));
      }
      rethrow;
    }
  }

  @override
  Future<void> close() {
    _connectionSubscription.cancel();
    return super.close();
  }
}
