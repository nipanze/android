import 'package:flutter_test/flutter_test.dart';
import 'package:nipanze/features/account/domain/models/user_profile.dart';

const _base = UserProfile(
  id: 'u-1',
  email: 'user@test.com',
  fullName: 'James Okello',
  accountStatus: 'active',
);

void main() {
  group('UserProfile', () {
    test('displayName prefers fullName over email', () {
      expect(_base.displayName, 'James Okello');
    });

    test('initials from two-part name', () {
      expect(_base.initials, 'JO');
    });

    test('initials from single name', () {
      expect(_base.copyWith(fullName: 'James').initials, 'J');
    });

    test('initials from email when no name', () {
      const noName = UserProfile(
        id: 'u-1',
        email: 'user@test.com',
        accountStatus: 'active',
      );
      expect(noName.initials, 'U');
    });

    test('isKycApproved only when status is approved', () {
      expect(_base.copyWith(kycStatus: 'approved').isKycApproved, isTrue);
      expect(_base.copyWith(kycStatus: 'pending').isKycApproved, isFalse);
    });

    test('hasActiveProPlan requires pro + active', () {
      expect(_base
          .copyWith(subscriptionPlan: 'pro', subscriptionStatus: 'active')
          .hasActiveProPlan, isTrue);
      expect(_base
          .copyWith(subscriptionPlan: 'pro', subscriptionStatus: 'expired')
          .hasActiveProPlan, isFalse);
      expect(_base
          .copyWith(subscriptionPlan: 'lender', subscriptionStatus: 'active')
          .hasActiveProPlan, isFalse);
    });

    test('canBorrow requires active account', () {
      expect(_base.canBorrow, isTrue);
      expect(_base.copyWith(accountStatus: 'suspended').canBorrow, isFalse);
    });

    test('canLend requires Provider or Pro plan active', () {
      expect(_base
          .copyWith(subscriptionPlan: 'provider', subscriptionStatus: 'active')
          .canLend, isTrue);
      expect(_base
          .copyWith(subscriptionPlan: 'lender', subscriptionStatus: 'active')
          .canLend, isTrue);
      expect(_base
          .copyWith(subscriptionPlan: 'pro', subscriptionStatus: 'active')
          .canLend, isTrue);
      expect(_base
          .copyWith(subscriptionPlan: 'free', subscriptionStatus: 'active')
          .canLend, isFalse);
      expect(_base
          .copyWith(subscriptionPlan: 'provider', subscriptionStatus: 'expired')
          .canLend, isFalse);
    });

    test('canUnlockFree for paid plan or free unlocks remaining', () {
      expect(_base
          .copyWith(subscriptionPlan: 'provider', subscriptionStatus: 'active')
          .canUnlockFree, isTrue);
      expect(_base.copyWith(freeUnlocksRemaining: 1).canUnlockFree, isTrue);
      expect(_base.copyWith(freeUnlocksRemaining: 0).canUnlockFree, isFalse);
    });

    test('hasIncompleteAccountSteps returns true if profile info or KYC is missing/unapproved', () {
      const incomplete = UserProfile(
        id: 'u-1',
        email: 'user@test.com',
        accountStatus: 'active',
      );
      expect(incomplete.hasIncompleteAccountSteps, isTrue);

      final completeProfileUnapprovedKyc = _base.copyWith(
        phone: '+256700000000',
        district: 'Kampala',
        kycStatus: 'pending',
      );
      expect(completeProfileUnapprovedKyc.hasIncompleteAccountSteps, isTrue);

      final fullyComplete = _base.copyWith(
        phone: '+256700000000',
        district: 'Kampala',
        kycStatus: 'approved',
      );
      expect(fullyComplete.hasIncompleteAccountSteps, isFalse);
    });

    test('copyWith only changes provided fields', () {
      final updated = _base.copyWith(fullName: 'New Name');

      expect(updated.fullName, 'New Name');
      expect(updated.email, 'user@test.com');
      expect(updated.id, 'u-1');
    });

    test('Equatable props detects preferredBank and tag changes', () {
      final p1 = _base.copyWith(preferredBank: 'Equity Bank', showProfessionalTag: true);
      final p2 = _base.copyWith(preferredBank: null, showProfessionalTag: false);

      expect(p1 == p2, isFalse);
      expect(p1.props.contains('Equity Bank'), isTrue);
      expect(p2.props.contains('Equity Bank'), isFalse);
    });
  });
}
