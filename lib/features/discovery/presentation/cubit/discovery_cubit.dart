import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/app_exception.dart';
import '../../data/discovery_repository.dart';
import '../../domain/models/discovery_question_template.dart';
import '../../domain/models/user_discovery_plan.dart';

part 'discovery_state.dart';

@injectable
class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit(this._repository) : super(const DiscoveryInitial());

  final DiscoveryRepository _repository;
  String? _country;
  Set<String> _excludedCategorySlugs = const {};

  void _emitIfOpen(DiscoveryState nextState) {
    if (!isClosed) emit(nextState);
  }

  Future<void> loadCard(
      {required String country,
      Set<String> excludedCategorySlugs = const {}}) async {
    _country = country;
    _excludedCategorySlugs = {...excludedCategorySlugs};
    await _loadNextCard();
  }

  Future<void> _loadNextCard() async {
    final country = _country;
    if (country == null) return;
    _emitIfOpen(const DiscoveryLoading());
    try {
      final template = await _repository.getNextTemplate(
          country: country, excludedCategorySlugs: _excludedCategorySlugs);
      _emitIfOpen(DiscoveryCardLoaded(template));
    } catch (e) {
      _emitIfOpen(DiscoveryError(userFacingErrorMessage(e)));
    }
  }

  Future<void> loadPlans() async {
    _emitIfOpen(const DiscoveryLoading());
    try {
      final plans = await _repository.getPlans();
      _emitIfOpen(DiscoveryPlansLoaded(plans));
    } catch (e) {
      _emitIfOpen(DiscoveryError(userFacingErrorMessage(e)));
    }
  }

  Future<void> skipTemplate(String templateId) async {
    await _repository.recordInteraction(
      templateId: templateId,
      action: 'skip',
      dismissFor: const Duration(days: 7),
    );
    await _loadNextCard();
  }

  Future<void> dismissTemplate(String templateId) async {
    await _repository.recordInteraction(
      templateId: templateId,
      action: 'dismiss',
      dismissFor: const Duration(days: 30),
    );
    await _loadNextCard();
  }

  Future<void> muteTemplate(String templateId) async {
    await _repository.recordInteraction(
      templateId: templateId,
      action: 'mute',
      muteFor: const Duration(days: 365),
    );
    await _loadNextCard();
  }

  Future<void> answerTemplate({
    required String templateId,
    required Map<String, dynamic> answer,
  }) async {
    await _repository.recordInteraction(
      templateId: templateId,
      action: 'answer',
      answer: answer,
    );
    await _loadNextCard();
  }

  Future<void> createPlan(DiscoveryPlanDraft draft) async {
    try {
      await _repository.createPlan(draft);
      final plans = await _repository.getPlans();
      _emitIfOpen(DiscoveryPlansLoaded(plans));
    } catch (e) {
      _emitIfOpen(DiscoveryError(userFacingErrorMessage(e)));
    }
  }

  Future<void> updatePlan(
    String planId, {
    required String title,
    String? destination,
    String? preferredLocation,
    DateTime? expectedDate,
    String? timeframe,
    String reminderPreference = 'none',
  }) async {
    try {
      await _repository.updatePlan(
        planId,
        title: title,
        destination: destination,
        preferredLocation: preferredLocation,
        expectedDate: expectedDate,
        timeframe: timeframe,
        reminderPreference: reminderPreference,
      );
      final plans = await _repository.getPlans();
      _emitIfOpen(DiscoveryPlansLoaded(plans));
    } catch (e) {
      _emitIfOpen(DiscoveryError(userFacingErrorMessage(e)));
    }
  }

  Future<void> deletePlan(String planId) async {
    try {
      await _repository.deletePlan(planId);
      final plans = await _repository.getPlans();
      _emitIfOpen(DiscoveryPlansLoaded(plans));
    } catch (e) {
      _emitIfOpen(DiscoveryError(userFacingErrorMessage(e)));
    }
  }
}
