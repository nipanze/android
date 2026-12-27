# Category KYC and Progressive Verification Policy

## 1. Purpose

This policy defines the minimum verification required to browse Nipanze, publish a request, declare a provider capability, make or accept an offer, and reveal contact details.

Nipanze should protect users without making registration and ordinary marketplace participation unnecessarily difficult. Verification must therefore be **progressive, risk-based, and specific to the activity being performed**.

Two checks must remain separate:

- **Identity verification (KYC):** confirms who controls the account.
- **Provider credential review:** checks whether a provider is qualified, licensed, or authorized for a particular capability.

Approved identity KYC does not prove that a provider is qualified. A professional certificate does not, by itself, prove the account holder's identity.

## 2. Core principle: low-friction discovery, stronger checks at higher-risk actions

Do not require identity KYC merely to join Nipanze or explore the marketplace.

| Activity | Minimum requirement |
|---|---|
| Browse, search, and view public listings | Verified phone number; no identity KYC |
| View public profiles and service descriptions | Verified phone number; no identity KYC |
| Save/watchlist listings | Verified phone number; no identity KYC |
| Create an account | Basic account registration |
| Post a request | Verified phone number; approved identity KYC for Tier B and Tier C |
| Declare a provider capability | Verified phone number; approved identity KYC for Tier B and Tier C |
| Make an offer | Verified phone number + matching capability; approved identity KYC for Tier B and Tier C |
| Accept an offer / confirm a match | Approved identity KYC |
| Reveal contact details | Approved identity KYC for the participant requesting access |
| Offer a regulated or high-risk service | Approved identity KYC + required capability-specific credential review |
| Receive a Provider Verified badge | Approved identity KYC + admin approval of capability-specific evidence |

A user who has not completed KYC should still be able to discover Nipanze, build a profile, save opportunities, and take permitted low-risk actions. Show the verification prompt when the user reaches an action that actually requires the next verification level.

Pending, failed, rejected, or expired verification must not be treated as approved.

## 3. Verification levels

### Level 0 — Registered

The user has created an account but has not verified a phone number.

Can:
- Complete phone verification.

Cannot:
- Use Nipanze marketplace features until phone verification is complete.

### Level 1 — Phone verified

The user has completed phone OTP verification.

Can:
- Post Tier A requests.
- Declare Tier A provider capabilities.
- Submit offers on Tier A requests where the user has a matching active capability.
- Continue using all Level 0 features.

Must still pass:
- Request ownership and eligibility checks.
- Matching-capability validation.
- Offer limits, spam controls, block rules, and rate limits.
- Category-specific restrictions.

Cannot:
- Perform Tier B or Tier C actions until identity KYC is approved.
- Accept an offer or unlock contact details until identity KYC is approved.
- Offer regulated/high-risk capabilities until the required identity and credential checks are approved.

### Level 2 — Identity verified

The user's identity KYC has been approved.

Can:
- Accept offers and proceed to contact reveal, subject to the existing authorization and participation rules.
- Perform activities whose minimum requirement is identity KYC.
- Apply for capability-specific provider verification.

Identity verification does not automatically make a provider qualified, licensed, safe, or Provider Verified.

### Level 3 — Provider verified

An administrator has reviewed and approved the evidence required for a specific capability.

The badge must be capability-specific, for example:
- Verified Legal Services Provider
- Verified Travel Provider
- Verified Engineering Professional

Do not display a general Provider Verified badge if only one capability has been reviewed. A user may be verified for one capability and unverified for another.

## 4. Risk tiers and category policy

Use the following tiers as the default policy. A market-specific rule or a more specific capability-level rule may impose stricter requirements where justified.

**All tiers require a verified phone number.** Tier A is open to phone-verified users and does not require identity KYC. Tier B and Tier C require approved identity KYC for provider capability declarations and related marketplace actions. Credential review remains separate and capability-specific.

For Tier A provider setup, the user chooses Individual or Company. An Individual identity uses the name and profile picture already on the user's account; no identity KYC or qualification documents are required. A Company identity submits its business registration certificate and business licence for company review. No service-specific proof is required for Tier A. The user still selects at least one service or role to declare a provider capability.

### Tier A — Ordinary, lower-risk services

These categories are open after phone verification and choosing an Individual or Company identity. Tier A does not require identity KYC or role qualification documents. Company identities submit the business registration certificate and business licence described above.

| Category / capabilities | Request posting | Provider capability declaration | Ordinary offers | Extra checks |
|---|---|---|---|---|
| Marketing & Promotion | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Photo, Video, Music & Talent | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Beauty, Fashion & Styling | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Events & Celebrations | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Domestic & Household | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Traditional & Cultural Services | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |
| Education & Training | Phone verified | Choose Individual or Company; no identity KYC | Phone verified + matching capability | No Tier A role qualification documents. |

### Tier B — Professional or operational services

Require a verified phone number and approved identity KYC for provider capability declarations and related marketplace actions. Require professional evidence before representing the provider as qualified or allowing a capability that local rules reserve for licensed persons.

| Category / capabilities | Request posting | Provider capability declaration | Offer requirement | Additional provider evidence |
|---|---|---|---|---|
| Business & Professional Services | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Legal practice, accounting practice, engineering, architecture, surveying, and other regulated credentials as applicable. |
| Technology & Digital | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review cybersecurity and other sensitive capabilities separately; capability-specific evidence may apply. |
| Construction & Building | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Contractor registration, trade competency, engineer/architect/surveyor registration, and safety evidence as applicable. |
| Machinery & Equipment | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Operator competency, equipment ownership/authority, inspection, and safety evidence as relevant. |
| Transport & Logistics | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Driving class, PSV/operator authorization, vehicle registration, insurance, and cargo-specific permits as relevant. |
| Agriculture & Agribusiness | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Permits for regulated inputs, veterinary products, and controlled activities. |
| Pets & Animal Services | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Require current veterinary registration for clinical care; review applicable permits, animal-welfare, transport, and breeding evidence by capability. |
| Energy & Water | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Applicable installer, electrical, utility, drilling, and safety authorizations. |
| Specialized Products & Procurement | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Dealer/product authorization for regulated goods. Ordinary sourcing does not need a blanket credential check. |

### Tier C — Financial, regulated, and elevated-risk services

Require a verified phone number and approved identity KYC because of the potential financial, legal, or personal harm.

| Category / capabilities | Request posting | Provider capability declaration | Offers / acceptance | Additional provider evidence |
|---|---|---|---|---|
| Loans and Financing | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Capability/company evidence as configured. Identity KYC is not a lending licence. |
| Forex & Money Services | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review applicable money-service authorization for the capability and market. |
| Investment Services | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review applicable professional or business authorization. |
| Investment Opportunities | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review applicable issuer, product, and promotion requirements. |
| Savings & Cooperatives | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review cooperative registration and applicable financial authorization. |
| Property & Real Estate | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review agent, broker, property-management, or client-money authorization where applicable. |
| Health & Medical | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Current professional registration and facility authorization before providing regulated care. |
| Travel & International — visa, immigration, Hajj/Umrah and similar regulated assistance | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Review applicable travel/operator authorization and evidence for the specific capability and market. |
| Jobs / Work opportunities | Phone + approved identity KYC | Phone + approved identity KYC | Phone + approved identity KYC | Employer and worker checks specific to role, sector, and risk. A job profile is not automatically a provider capability. |

**Important:** Identity KYC does not establish professional qualification. Do not display a regulated capability as approved, licensed, or Provider Verified before its required credential review.

## 5. Special rules for the Nipanze financial modules

Loans and Forex are standalone financial modules, not ordinary Needs categories. Keep their stronger identity-verification gates.

- Require approved identity KYC before posting a loan or forex request, declaring a financial provider capability, submitting or accepting a financial offer, or revealing contact details.
- Apply applicable provider/company authorization checks separately from identity KYC.
- Do not imply that Nipanze is a lender, money-service operator, investment adviser, custodian, escrow provider, or payment intermediary.
- Keep the platform non-custodial: Nipanze matches participants and controls permitted contact sharing; it does not hold or transfer their funds.

## 6. Provider credential review

Review credentials against the individual capability, not the entire broad category.

1. A user may declare multiple capabilities across categories.
2. Each capability has its own verification status.
3. A capability can be self-declared without being approved.
4. Require evidence before displaying a Provider Verified badge or enabling a capability that local rules require to be licensed.
5. Accept locally applicable equivalents and record market-specific requirements.
6. Do not require professional credentials for ordinary creative, digital, marketing, procurement, or general advisory work unless the specific capability is regulated.
7. Identity KYC is not a substitute for provider credential review, and provider credential review is not a substitute for identity KYC.

## 7. Interaction and user-experience rules

- Keep browsing, searching, public listing views, public profile views, and watchlisting open without KYC.
- Do not interrupt onboarding with a mandatory identity-verification wall before users can understand the marketplace.
- Ask for phone verification when a user first attempts a Level 1 action.
- Ask for identity KYC only when the user attempts an action that requires Level 2.
- For regulated capabilities, explain the exact additional evidence required and why it is required.
- Preserve the user's intended action after verification. Where supported, return the user to the request, capability, or offer they were trying to complete.
- Use clear labels such as **Phone verified**, **Identity verified**, **Credential review pending**, and **Provider verified**. Do not combine these into one ambiguous verified badge.
- Explain that self-declared means the user selected the capability; it does not mean Nipanze has checked their qualifications.
- Do not remove or hide existing listings solely because a user has not completed a higher verification level, unless the listing itself falls into a restricted activity. Apply the relevant gate to the restricted action instead.

## 8. Abuse prevention without unnecessary KYC friction

Lower-friction access must be paired with proportionate abuse controls:

- Verify phone numbers before posting, declaring capabilities, or making ordinary offers.
- Apply per-account and per-phone posting/offer limits, cooldowns, and duplicate-content detection.
- Enforce matching capabilities before an offer can be submitted.
- Keep contact details hidden until the required acceptance and identity checks are complete.
- Enforce blocks, report handling, request ownership, offer participation, and server-side authorization independently of verification.
- Monitor unusual account creation, repeated failed attempts, spam, suspicious capability switching, and reported conduct.
- Use manual review or temporary restrictions when risk signals arise; do not automatically require full KYC from every user as the first response.
- Keep audit records for KYC decisions, credential approvals, restrictions, and admin changes.

## 9. Implementation requirements

The verification requirements engine should support rules at the most specific level available:

`Capability Level → Category Level → Activity Level → Global Level`

The most specific applicable rule should take precedence, while mandatory legal or safety restrictions must not be weakened by a broader permissive rule.

Use server-side checks as the source of truth. Flutter interception is a user-experience layer and must not be the only enforcement.

Suggested activity keys (adapt to the existing implementation rather than creating duplicate systems):

- `browse_marketplace`
- `save_listing`
- `post_request`
- `declare_provider_capability`
- `submit_offer`
- `accept_offer`
- `reveal_contact`
- `provide_regulated_service`

Suggested verification levels:

- `registered`
- `phone_verified`
- `identity_verified`
- `provider_verified` (capability-specific, admin-controlled)

Before changing production gates:
1. Inspect the current `verification_requirements` rows and existing trigger/RPC checks.
2. Map each activity and category to the intended minimum level.
3. Confirm the rule precedence and behavior for pending, rejected, expired, and missing verification.
4. Test both allowed and denied cases using real role/permission scenarios.
5. Keep Loans and Forex at their stricter identity-KYC level.
6. Roll out ordinary low-risk categories first and monitor abuse, completion, and conversion rates.
7. Update the README and implementation documentation so they do not continue describing a global identity-KYC gate for every request, capability, and offer.

Do not change the monolithic `patch.sql` for schema, function, trigger, or policy changes. Use a standalone, descriptive SQL patch and document it in the build plan.

## 10. Rollout and measurement

Roll out progressively rather than changing every category at once.

### Suggested rollout

1. Keep browsing and watchlisting open.
2. Enable phone-verified posting and capability declarations for ordinary categories.
3. Enable phone-verified offers for ordinary, non-regulated capabilities.
4. Keep acceptance and contact reveal behind approved identity KYC.
5. Keep Loans, Forex, and regulated capabilities behind their stricter gates.
6. Add capability-specific credential review and admin queues.
7. Review country-specific requirements before enabling each regulated capability in a new market.

### Measure whether the policy is working

Track:
- Account registration completion.
- Phone-verification completion.
- Percentage of users who browse but do not post.
- Request creation completion and abandonment.
- Capability declaration completion.
- Offer submission and acceptance rates.
- KYC prompt-to-completion rate.
- Reports, spam, fake capabilities, and confirmed fraud by category.
- Time taken for credential review.

If conversion improves but abuse rises in a category, tighten that category or activity specifically. Do not automatically impose the strictest verification rule on the entire marketplace.

## 11. Policy summary

**Make discovery easy. Use phone verification for ordinary participation. Require identity KYC at higher-trust milestones. Require professional evidence for regulated capabilities. Keep financial modules and high-risk activities strictly controlled.**

The objective is not to remove verification. It is to request the right verification at the right moment, so genuine users can experience Nipanze before facing unnecessary friction.

---

## Related documentation that must stay consistent

The current README's central verification section describes identity KYC as a global prerequisite for all requests, provider capabilities, and offers. That wording conflicts with this progressive policy.

When adopting this policy, update the relevant README sections and the actual `verification_requirements` configuration/server-side guards together. Do not update this document alone and assume the live app's gates have changed.
