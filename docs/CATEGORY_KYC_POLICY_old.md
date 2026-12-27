# Category KYC and offer access policy

## Purpose

Define when identity verification is needed to provide a service, post a
request, or interact through offers. Identity KYC confirms the account
holder's identity. It is separate from provider credential review, which checks
whether a provider is qualified or authorized for a specific capability.

## Recommended baseline

Require approved identity KYC before a user can:

- publish any service capability or provider offer;
- post a service request;
- submit, accept, or withdraw an offer;
- reveal contact details or otherwise proceed after an offer is accepted.

Allow browsing, searching, viewing public profiles, and saving listings before
KYC. Apply the same identity gate across categories so users cannot bypass it
by switching categories. Failed, pending, or expired KYC does not satisfy the
gate.

## Category matrix

| Marketplace category | Provider: approved identity KYC | Requester: approved identity KYC to post | Offer interactions: approved identity KYC | Additional provider evidence |
|---|---:|---:|---:|---|
| Loans and Financing | Yes | Yes | Yes | Capability/company proof as configured; identity KYC is not a lending licence. |
| Forex & Money Services | Yes | Yes | Yes | Review applicable money-service authorization for the capability and market. |
| Investment Services | Yes | Yes | Yes | Review applicable professional or business authorization. |
| Investment Opportunities | Yes | Yes | Yes | Review applicable issuer, product, and promotion requirements. |
| Savings & Cooperatives | Yes | Yes | Yes | Review cooperative registration and applicable financial authorization. |
| Travel & International | Yes | Yes | Yes | Review travel/operator authorization for visa assistance, Hajj/Umrah, and related regulated capabilities. |
| Machinery & Equipment | Yes | Yes | Yes | Review operator competency, equipment authority, and safety evidence for high-risk equipment. |
| Transport & Logistics | Yes | Yes | Yes | Review driving class, operator authorization, vehicle registration, or insurance as relevant. |
| Specialized Products & Procurement | Yes | Yes | Yes | Review dealer/product authorization for regulated goods; ordinary sourcing needs no blanket credential check. |
| Construction & Building | Yes | Yes | Yes | Review contractor registration, trade competency, and named professional credentials where required. |
| Business & Professional Services | Yes | Yes | Yes | Review credentials for regulated work such as legal, accounting, engineering, surveying, and medical services. |
| Agriculture & Agribusiness | Yes | Yes | Yes | Review permits for regulated inputs, veterinary products, or other controlled activities. |
| Pets & Animal Services | Yes | Yes | Yes | Review veterinary registration for veterinary care; other evidence should be capability-specific. |
| Energy & Water | Yes | Yes | Yes | Review applicable installer, utility, and safety authorizations. |
| Technology & Digital | Yes | Yes | Yes | No blanket credential requirement; review only regulated capabilities. |
| Marketing & Promotion | Yes | Yes | Yes | No blanket credential requirement; apply rules for regulated financial or health advertising. |
| Education & Training | Yes | Yes | Yes | Review teaching or institution credentials where required for the specific service. |
| Events & Celebrations | Yes | Yes | Yes | Review food handling, venue, or safety permits where applicable. |
| Photo, Video, Music & Talent | Yes | Yes | Yes | No blanket credential requirement; review permits for restricted venues or activities. |
| Beauty, Fashion & Styling | Yes | Yes | Yes | Review health and safety credentials for regulated treatments. |
| Domestic & Household | Yes | Yes | Yes | No blanket credential requirement; review capability-specific safety requirements. |
| Health & Medical | Yes | Yes | Yes | Require current professional registration and facility authorization where applicable. |
| Traditional & Cultural Services | Yes | Yes | Yes | No blanket credential requirement; apply relevant safety or event rules. |
| Property & Real Estate | Yes | Yes | Yes | Review agent, broker, or property-management authorization where applicable. |
| Jobs / Work opportunities | Yes | Yes | Yes, for applications or job-related offers | Keep employer and worker checks specific to the role; a job profile is not provider capability. |
“Yes” refers to identity KYC, not automatic approval of the service or the
other party's claims. Where a flow is not enabled for a category, do not infer
that this table enables it.

## Provider credential review

Apply credential review to individual capabilities, not an entire broad
category. Require it before displaying a **Provider Verified** badge or
allowing a capability that local rules require to be licensed. Accept locally
applicable equivalents and record market-specific requirements. Do not require
professional credentials for ordinary creative, digital, marketing,
procurement, or general advisory work unless that specific capability is
regulated.

Provider credential review is not a substitute for account KYC, and approved
KYC must never automatically grant a Provider Verified badge.

## Interaction details

- A non-verified user may discover categories and read public requests and
  offers where the existing visibility rules permit.
- Gate offer submission and acceptance on approved KYC for the acting user.
- Gate contact reveal on approved KYC for the participant requesting reveal.
- Continue enforcing request ownership, offer participation, block rules, and
  server-side authorization independently of KYC.
- Show the verification prompt at the attempted action and return the user to
  that action after verification where supported.

## Existing implementation note

The central verification policy documented in `BUILD_PLAN.md` already
describes a global KYC gate for requests, provider capabilities, offers,
acceptance, and contact reveal. This document records the recommended
category-level policy and clarifies the distinction between identity KYC and
provider credentials. Any change to actual gates should be made through the
existing verification requirements system and its server-side checks.
