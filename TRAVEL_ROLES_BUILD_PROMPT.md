# BUILD PROMPT: Travel & International work roles (3 steps, conditional proof)

You are a senior Flutter + Supabase engineer in the existing Nipanze repo. Read `BUILD_PLAN.md`, `README.md` and the existing Provider Services build prompt first.

Rework the **Available for jobs > Travel & International** flow so roles and requirements do not overlap, in 3 steps. Reuse the existing dark theme, sheet, components and design tokens.

## 0. Rules
1. **Inspect first, report your plan, and wait for my OK before writing code.**
2. Behind the existing flag `capability_profiles_enabled`. Flag off = no change.
3. SQL goes only in new standalone patch files. Never edit `patch.sql` or `merged.sql`.
4. Do not touch Home or the Marketplace feed.
5. Never rename or delete existing category or capability slugs.
6. Do not change screens or categories outside this scope.

## 1. Principle
- Step 1 = who you are (roles)
- Step 2 = what you do (details)
- Step 3 = how you prove it (uploads) + availability
- Nothing is asked twice. An upload row appears only if something selected in step 1 or 2 requires it.

## 2. Step 1: "What work do you do?"
Multi-select. Show the count ("2 roles selected"). Button: `Next: add details`.

| Role | Hint | Badge |
|---|---|---|
| Tour Guide | Lead tours, with or without driving | Needs proof |
| Travel Agent | Sell and book trips, flights, visas | Needs proof |
| Operations Manager | Run staff, fleet and bookings | Needs proof |

Badge: the existing amber pill with lock icon and the text "Needs proof". There is no separate Driver-Guide role.

## 3. Step 2: "Tell us more"
Show cards only for roles ticked in step 1. Multi-select chips; unselected chips have a visible border. A chip that triggers an upload shows a small amber lock icon. Button: `Next: proof and save`.

**Tour Guide**
- What tours? `Wildlife` `Cultural` `City` `Adventure`
- Switch: **I also drive guests** (default off)
- Only when on, show "What vehicle?": `Safari vehicle` `Minibus` `Car`

**Travel Agent**
- What do you handle? `Flights` (lock) `Tour packages` `Visas` `Airport transfers` `Hajj & Umrah` (lock) `Relocation` (lock)
- Only when Relocation is ticked, show a required single choice: **Do you help people get jobs abroad?** `Yes` / `No, only moving`

**Operations Manager**
- What do you manage? `Staff` `Fleet` (lock) `Bookings` `Suppliers`

## 4. Step 3: "Proof and availability"
Subtitle: "You can save now and upload later. A role goes live once its proof is approved."
Button: `Save work profile`.

Show **only** the rows whose condition is true:

| Upload row | Show when | Belongs to |
|---|---|---|
| Guide licence | Tour Guide ticked | Tour Guide |
| Driving licence | Tour Guide + "I also drive guests" on | Tour Guide |
| Agency licence or employer letter | Travel Agent ticked | Travel Agent |
| IATA or ticketing proof | Travel Agent + Flights | Travel Agent |
| Hajj/Umrah operator authorisation | Travel Agent + Hajj & Umrah | Travel Agent |
| External recruitment licence | Travel Agent + Relocation + jobs abroad = Yes | Travel Agent |
| Employment or reference letter | Operations Manager ticked | Operations Manager |
| Vehicle insurance or logbook | Operations Manager + Fleet | Operations Manager |

Do not show optional documents (first aid, clean driving record, tourism diploma, etc.).

Below the uploads, ask once for all roles:
- Years of experience: `Under 1` `1–2` `2–5` `5–10` `10+` (fix the current `0-10` typo)
- Availability: `Full-time` `Part-time` `Contract` `Weekends`
- Languages: `English` `Swahili` `Luganda` `French` `Arabic` (remove "Languages spoken" from role qualifications)
- Willing to travel / relocate (switch)

## 5. Behaviour
- **Saving is never blocked by a missing upload.** A role with missing proof saves as "Needs proof" and stays hidden from employers until approved.
- **Verification is per role.** A missing or rejected Travel Agent document must not affect Tour Guide or Operations Manager.
- **Changing an answer updates the required uploads immediately.** Unticking a trigger hides its row but does not delete an already uploaded file.
- **Adding a new trigger to an approved role** (e.g. an approved agent later ticks Flights) puts only that specialty into pending. The server must enforce this, not just the UI.
- Upload rules live in data (requirements keyed by role, kind and answer), not hardcoded in widgets, so admin and server use the same rules.
- The Save button must not cover content: add bottom padding to the scroll area.
- "Travel agency licence" style company documents must not be demanded from individuals when an employer letter is supplied.

## 6. Existing data
- Keep the existing Driver-Guide slug. Propose a migration that maps those users to Tour Guide with "I also drive guests" on, preserving vehicles, evidence and verification status.
- Move `Airport transfers` from vehicle types to Travel Agent. Move `Visas` / `Visa & documentation` and `Tours` out of Operations Manager.
- Do not silently drop any selection. Give me a dry-run report of affected rows, including drivers who do not guide, and wait for my OK.

## 7. Acceptance tests
1. Tour Guide only, drive off: step 3 shows Guide licence only.
2. Turn drive on: Driving licence appears. Turn it off: it disappears.
3. Travel Agent + Visas: only Agency licence or employer letter.
4. Travel Agent + Flights: agency row + IATA or ticketing proof.
5. Travel Agent + Hajj & Umrah: agency row + Hajj/Umrah authorisation.
6. Travel Agent + Relocation + No: agency row only.
7. Travel Agent + Relocation + Yes: agency row + External recruitment licence.
8. Operations Manager + Staff: Employment or reference letter only.
9. Operations Manager + Fleet: letter + Vehicle insurance or logbook.
10. All three roles ticked: each required row appears once, grouped by role.
11. Save with no uploads: succeeds, roles show "Needs proof".
12. Approve Tour Guide only: the other roles stay unapproved.
13. Flag off: app behaves as today.

## 8. Deliverables
- `flutter analyze` clean, `flutter test` passing
- Screenshots at 390px of each step, plus the Relocation and Fleet states
- A short "how to try it"
- List of any document names that need legal confirmation before launch (Uganda Tourism Board licence, Hajj/Umrah authorisation, external recruitment licence)

---

# Company settings (Offering as Business / Organization)

Applies to **Travel & International > Offer services** when the user is offering as a Business / Organization. All rules in section 0 apply. Where this section differs from the individual flow above, this section wins for companies only.

## C1. Principle
Companies are lower risk than individuals. **No per-service documents, locks or "Needs proof" badges.** Every company uploads the same two general documents, whatever services it ticks.

## C2. Three steps
Use the same blue accent on all three steps (no purple: this is an offer flow).

**Step 1 of 3: Services offered by your company** (`Next: company details`)
- Bookings: `Flight Tickets & Bookings` `Accommodation` `Airport Transfers` `Tour Packages`
- Documents & Cover: `Visas & Travel Documents` `Travel Insurance`
- Specialised: `Hajj & Umrah` `International Relocation`
- Footer shows only the service count ("2 services"). No "No roles".

**Step 2 of 3: Company details** (`Next: proof and save`)
- Helper text: "Your logo, name and description are public. Registration number, contacts and documents are private."
- Logo (optional), company name (required), description, business email, business phone, registration number, team size, where they work.
- Years in business: `Under 1` `1–2` `2–5` `5–10` `10+` (same ranges as individuals).

**Step 3 of 3: Verify your company** (`Save company profile`)
- Business registration certificate (required for approval)
- Operating licence or permit, hint "For example a trading or tourism licence" (required for approval)
- JPG, PNG or PDF, up to 5 MB each
- Switch: "I am authorized to represent this business" (required to save)

## C3. Behaviour
- Saving is allowed without the documents. The company goes live only after both are approved.
- Approval is per company for this category and covers all its ticked Travel services. Adding another Travel service later does not ask for new documents.
- Remove the "International Relocation needs its own approved proof" notice and any per-service proof gate for companies in this category. Check server-side gates too, and report any that would still block an approved company.
- Individual rules are unchanged.

## C4. Overlaps and existing data
- Merge `Visa Assistance` and `Travel Documentation` into one visible option, `Visas & Travel Documents`.
- Hide `Travel Consultation` from the picker.
- Do not delete or rename slugs. Propose a mapping for existing rows, include counts in the dry-run report, and wait for my OK.
- Do not auto-approve existing companies as part of this change.

## C5. Acceptance tests
1. Company ticks Hajj & Umrah + Relocation: step 3 shows only the two general documents.
2. Company ticks all services: still only the two documents, each once.
3. Save with no documents and the switch on: succeeds, hidden from clients.
4. Save with the switch off: blocked with a clear message.
5. Only one document approved: not live. Both approved: all ticked services live.
6. Approved company adds Travel Insurance: live without new uploads.
7. Visas & Travel Documents appears once; Travel Consultation does not appear.
8. Individual flow tests 1 to 13 still pass.