import '../models/marketplace_item.dart';

enum MarketplaceActionSurface {
  feedCard,
  requestDetail,
  recommendation,
  drawer
}

/// UI visibility only. Offer authorization remains enforced by the backend.
class MarketplaceActionVisibilityPolicy {
  const MarketplaceActionVisibilityPolicy._();

  static bool canMakeNeedsOffer({
    required MarketplaceItem item,
    required MarketplaceActionSurface surface,
    bool isInterestRecommendation = false,
    DateTime? now,
  }) {
    if (surface != MarketplaceActionSurface.requestDetail &&
        surface != MarketplaceActionSurface.drawer) {
      return false;
    }
    if (isInterestRecommendation || item.module != MarketplaceModule.needs) {
      return false;
    }
    final need = item.needs;
    if (need == null ||
        need.requestId.isEmpty ||
        need.requestType != 'general') {
      return false;
    }
    if (need.status.toLowerCase() != 'active') return false;
    final expiry = need.expiresAt;
    return expiry == null || expiry.isAfter(now ?? DateTime.now());
  }
}
