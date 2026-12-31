// lib/features/pricing/presentation/cubit/subscription_price_cubit.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../data/subscription_price_repository.dart';

// ─── States ──────────────────────────────────────────────────────────────────

abstract class SubscriptionPriceState extends Equatable {
  const SubscriptionPriceState();
  @override
  List<Object?> get props => [];
}

class SubscriptionPriceInitial extends SubscriptionPriceState {
  const SubscriptionPriceInitial();
}

class SubscriptionPriceLoading extends SubscriptionPriceState {
  const SubscriptionPriceLoading();
}

class SubscriptionPriceLoaded extends SubscriptionPriceState {
  const SubscriptionPriceLoaded(this.data);
  final SubscriptionPriceData data;
  @override
  List<Object?> get props => [
        data.countryCode,
        data.providerAmount,
        data.proAmount,
        data.dailyProviderAmount,
        data.weeklyProviderAmount,
        data.monthlyProviderAmount,
        data.currencyCode
      ];
}

class SubscriptionPriceError extends SubscriptionPriceState {
  const SubscriptionPriceError();
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

@injectable
class SubscriptionPriceCubit extends Cubit<SubscriptionPriceState> {
  SubscriptionPriceCubit(this._repo) : super(const SubscriptionPriceInitial());

  final SubscriptionPriceRepository _repo;

  /// Fetch prices for [countryCode] from the DB.
  /// Emits an error state when the backend price request fails.
  Future<void> load(String countryCode, {bool forceRefresh = false}) async {
    emit(const SubscriptionPriceLoading());
    try {
      final data = await _repo.getPricesForCountry(
        countryCode,
        forceRefresh: forceRefresh,
      );
      emit(SubscriptionPriceLoaded(data));
    } catch (_) {
      emit(const SubscriptionPriceError());
    }
  }
}
