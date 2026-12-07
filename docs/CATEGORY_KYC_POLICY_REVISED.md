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
| Browse, search, and view public listings | No KYC |
| View public profiles and service descriptions | No KYC |
| Save/watchlist listings | No KYC |
| Create an account | Basic account registration |
| Post an ordinary, non-regulated request | Verified phone number |
| Declare an ordinary provider capability | Verified phone number |
| Make an ordinary, non-regulated offer | Verified phone number + matching capability |
| Accept an offer / confirm a match | Approved identity KYC |
| Reveal contact details | Approved identity KYC for the participant requesting access |
| Offer a regulated or high-risk service | Approved identity KYC + required capability-specific credential review |
| Receive a Provider Verified badge | Approved identity KYC + admin approval of capability-specific evidence |

A user who has not completed KYC should still be able to discover Nipanze, build a profile, save opportunities, and take permitted low-risk actions. Show the verification prompt when the user reaches an action that actually requires the next verification level.

Pending, failed, rejected, or expired verification must not be treated as approved.

## 3. Verification levels

### Level 0 — Registered

The user has created an account and completed the basic account setup.

Can:
- Browse and search public marketplace content.
- View public profiles and service descriptions.
- Save listings where the existing watchlist rules permit.

Cannot:
- Publish requests or provider capabilities.
- Submit offers.

### Level 1 — Phone verified

The user has completed phone OTP verification.

Can:
- Post ordinary, non-regulated requests.
- Declare ordinary provider capabilities.
- Submit offers on ordinary, non-regulated requests where the user has a matching active capability.
- Continue using all Level 0 features.

Must still pass:
- Request ownership and eligibility checks.
- Matching-capability validation.
- Offer limits, spam controls, block rules, and rate limits.
- Category-specific restrictions.

Cannot:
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

### Tier A — Ordinary, lower-risk services

These services should generally be accessible with phone verification. Do not require professional certificates simply because a user selects a broad category.

| Category / capabilities | Request posting | Provider capability declaration | Ordinary offers | Extra checks |
|---|---|---|---|---|
| Technology & Digital | Phone verified | Phone verified | Phone verified + matching capability | No blanket credential requirement. Review only regulated or security-sensitive work where justified. |
| Marketing & Promotion | Phone verified | Phone verified | Phone verified + matching capability | No blanket credential requirement. Apply special rules to regulated financial/health promotions. |
| Photo, Video, Music & Talent | Phone verified | Phone verified | Phone verified + matching capability | Capability-specific permits for restricted venues or activities; drone operations require applicable authorization. |
| Beauty, Fashion & Styling | Phone verified | Phone verified | Phone verified + matching capability | Apply additional checks to treatments that are regulated or carry material health risks. |
| Events & Celebrations | Phone verified | Phone verified | Phone verified + matching capability | Food handling, venue, fire, and public-safety permits where applicable. |
| Domestic & Household | Phone verified | Phone verified | Phone verified + matching capability | Apply capability-specific safety checks for higher-risk work. |
| Traditional & Cultural Services | Phone verified | Phone verified | Phone verified + matching capability | Apply relevant safety, venue, or event requirements. |
| Education & Training | Phone verified | Phone verified | Phone verified + matching capability | Require teaching/institution credentials only where the specific service or local rules require them. |

### Tier B — Professional or operational services

Allow discovery, ordinary requests, and capability declarations with low friction. Require identity KYC before the provider can make offers for higher-risk or regulated capabilities. Require professional evidence before representing the provider as qualified or allowing a capability that local rules reserve for licensed persons.

| Category / capabilities | Request posting | Provider capability declaration | Offer requirement | Additional provider evidence |
|---|---|---|---|---|
| Business & Professional Services | Phone verified | Phone verified | Phone verified for ordinary advisory/design work; identity KYC for regulated work | Legal practice, accounting practice, engineering, architecture, surveying, and other regulated credentials as applicable. |
| Construction & Building | Phone verified | Phone verified | Phone verified for ordinary work; identity KYC for higher-risk/regulated work | Contractor registration, trade competency, engineer/architect/surveyor registration, and safety evidence as applicable. |
| Machinery & Equipment | Phone verified | Phone verified | Phone verified for ordinary equipment hire; identity KYC for high-risk equipment or operation | Operator competency, equipment ownership/authority, inspection, and safety evidence as relevant. |
| Transport & Logistics | Phone verified | Phone verified | Phone verified for ordinary delivery; identity KYC for higher-risk transport operations | Driving class, PSV/operator authorization, vehicle registration, insurance, and cargo-specific permits as relevant. |
| Agriculture & Agribusiness | Phone verified | Phone verified | Phone verified for ordinary services; identity KYC for controlled or regulated activities | Permits for regulated inputs, veterinary products, and controlled activities. |
| Pets & Animal Services | Phone verified | Phone verified | Phone verified for ordinary pet care; identity KYC for clinical veterinary care and higher-risk animal services | Require current veterinary registration for clinical care; review applicable permits, animal-welfare, transport, and breeding evidence by capability. |
| Energy & Water | Phone verified | Phone verified | Phone verified for ordinary services; identity KYC for regulated/high-risk installations | Applicable installer, electrical, utility, drilling, and safety authorizations. |
| Specialized Products & Procurement | Phone verified | Phone verified | Phone verified for ordinary sourcing; identity KYC for regulated goods or high-risk procurement | Dealer/product authorization for regulated goods. Ordinary sourcing does not need a blanket credential check. |

### Tier C — Financial, regulated, and elevated-risk services

These activities require stronger checks because of the potential financial, legal, or personal harm.

| Category / capabilities | Request posting | Provider capability declaration | Offers / acceptance | Additional provider evidence |
|---|---|---|---|---|
| Loans & Financing | Approved identity KYC | Approved identity KYC | Approved identity KYC | Capability/company evidence as configured. Identity KYC is not a lending licence. |
| Forex & Money Services | Approved identity KYC | Approved identity KYC | Approved identity KYC | Review applicable money-service authorization for the capability and market. |
| Investment Services | Approved identity KYC | Approved identity KYC | Approved identity KYC | Review applicable professional or business authorization. |
| Investment Opportunities | Approved identity KYC | Approved identity KYC | Approved identity KYC | Review applicable issuer, product, and promotion requirements. |
| Savings & Cooperatives | Approved identity KYC | Approved identity KYC | Approved identity KYC | Review cooperative registration and applicable financial authorization. |
| Property & Real Estate | Approved identity KYC | Approved identity KYC | Approved identity KYC | Review agent, broker, property-management, or client-money authorization where applicable. |
| Health & Medical | Phone verified for ordinary non-clinical requests | Phone verified for declaration only | Approved identity KYC before clinical/high-risk offers | Current professional registration and facility authorization before providing regulated care. |
| Travel & International — visa, immigration, Hajj/Umrah and similar regulated assistance | Phone verified for request posting | Phone verified for capability declaration | Approved identity KYC and capability review before offers | Review applicable travel/operator authorization and evidence for the specific capability and market. |
| Jobs / Work opportunities | Phone verified for ordinary job posts | Phone verified for employer capability declaration | Phone verified for ordinary applications; identity KYC before acceptance/contact reveal | Employer and worker checks specific to role, sector, and risk. A job profile is not automatically a provider capability. |

**Important:** A phone-verified user may be allowed to declare that they offer a regulated service, but the declaration must be clearly labelled as unverified and must not enable restricted offers. Do not display a regulated capability as approved, licensed, or Provider Verified before the required review.

For Health & Medical, do not allow phone verification alone to authorize clinical practice. The table's phone-verification allowance is for discovery, non-clinical requests, or an unapproved declaration only.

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
