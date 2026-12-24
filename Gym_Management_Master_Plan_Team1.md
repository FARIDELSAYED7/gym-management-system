# Master Implementation Plan

## 1. Executive objective

Build a real, working Flutter application for one gym, connected to a relational backend, whose implemented behavior is traceable to the SRS and whose interface reproduces the approved Figma design. The project must demonstrate software-engineering practices—not merely a collection of static screens.

The implementation is complete only when:

- every in-scope FR has a working path and a test or demonstrable acceptance scenario;
- all three roles are authenticated and authorized on the server;
- data persists in PostgreSQL and survives app restarts;
- subscription/payment transitions are consistent and atomic;
- booking availability and overlap checks remain correct under concurrent requests;
- the app has loading, empty, error, validation, and success states;
- Flutter screens match the audited Figma design system and flows;
- automated tests, static analysis, and a build have actually run successfully;
- setup, environment, database, and demo instructions are documented.

## 2. Authoritative scope

### Actors

| Role | Capabilities |
|---|---|
| Member | Self-register/sign in; browse plans; request a subscription; view own subscription/payment history; browse trainers; inspect availability; book a valid session; view own sessions and gym hours. |
| Trainer | Sign in to an admin-provisioned account; manage only their own availability; view only sessions assigned to them and the member summary needed for the session; view gym hours. |
| Admin | Manage members, trainers, plans, subscriptions, payment decisions, and gym operating schedule; view operational records. |

### In-scope functional areas

1. Authentication and role-specific routing.
2. Membership-plan catalogue and detail.
3. Subscription request and pending payment creation.
4. Subscription and payment history.
5. Trainer directory and availability display.
6. Personal-training booking with membership, trainer-availability, gym-hours, and conflict checks.
7. Trainer availability editor and assigned sessions.
8. Admin member/trainer/plan management.
9. Admin subscription/payment management and payment confirmation/failure.
10. Gym opening hours and date-range closure exceptions.

### Explicit non-goals

Do not implement a payment gateway, store card data, add multi-branch support, build payroll/inventory/diet/workout prescription, create attendance workflows, add notifications, or add booking cancellation/rescheduling unless the team updates the SRS and obtains approval.

## 3. Selected solution

| Layer | Decision | Why |
|---|---|---|
| Mobile client | Flutter + Dart | Required/planned client in the SRS; Android target first. |
| UI system | Material 3 foundation, customized from Figma tokens | Provides accessible controls without forcing a generic visual style. |
| State management | Provider + ChangeNotifier ViewModels | Easy to teach, test, and explain; sufficient for this project size. |
| Navigation | go_router | Central route definitions and role-aware redirects. |
| Auth | Supabase Auth | Managed password hashing and token lifecycle; avoids custom credential storage. |
| Database | Supabase PostgreSQL | Relational model, foreign keys, partial unique indexes, exclusion constraints, and transactions fit the requirements. |
| Authorization | PostgreSQL RLS + controlled RPC/Edge Functions | Data security must be enforced server-side, not by Flutter visibility. |
| Critical workflows | PostgreSQL functions/RPC; Edge Functions only where privileged Auth Admin APIs are needed | Allows multi-row writes and consistency rules to execute atomically. |
| Testing | flutter_test + repository/ViewModel tests + database/RLS/RPC tests + integration tests | Covers UI and business invariants independently. |

The SRS intentionally leaves the backend/database choice open. These are the implementation decisions recommended by this plan, not claims that the SRS itself mandated Supabase.

## 4. Architecture rule

Use **Feature-First + MVVM + Repository Pattern**, with a small Domain layer. A feature owns its screens, ViewModels, repository contract, data model, and repository implementation. Avoid a global mega-controller, direct database calls from widgets, and unnecessary use-case classes for every button.

A feature request follows:

`Screen/Widget → ViewModel → Repository interface → Repository implementation → Supabase/RPC → PostgreSQL`

Critical business decisions must be validated by PostgreSQL/RPC or a trusted Edge Function. Flutter validation is for immediate feedback only.

## 5. Work breakdown

The detailed phase plan is in `IMPLEMENTATION_ROADMAP.md`. The high-level sequence is:

1. Baseline requirements and design audit.
2. Repository/environment/bootstrap.
3. PostgreSQL schema, migrations, seed data, RLS, and database tests.
4. Authentication, account provisioning, and role routing.
5. Design system, app shell, reusable components, and navigation.
6. Member catalogue, subscription request, payment/history flows.
7. Trainer directory, availability, booking, and assigned sessions.
8. Admin management and gym schedule.
9. Figma parity, error/empty/loading states, accessibility, and polish.
10. End-to-end/security/concurrency/performance tests, build, documentation, and demo rehearsal.

Do not build every screen first and add a backend later. Implement end-to-end vertical slices: data + authorization + business logic + UI + tests for each feature.

## 6. Required outputs in the implementation repository

- Flutter source under `lib/`.
- Supabase SQL migrations under `supabase/migrations/`.
- Edge Functions under `supabase/functions/` only where required.
- Synthetic seed data under `supabase/seed/`.
- Automated tests under `test/` and backend/database test locations.
- Figma design assets/tokens or export manifest under `design/figma/` once made available.
- `README.md`, `.env.example`, `ARCHITECTURE.md`, `DATABASE.md`, `SECURITY.md`, `TESTING.md`, and `IMPLEMENTATION_PROGRESS.md`.
- No secrets or real member payment credentials in Git.

## 7. Definition of Done for every feature

A feature is Done only when all applicable checks pass:

1. It is traceable to requirement IDs.
2. Its route and navigation behavior work for the correct role.
3. It reads/writes real persisted data, not hardcoded placeholder data.
4. Client and server validations exist where appropriate.
5. RLS/authorization prevents another role or owner from accessing the data.
6. Loading, empty, success, and error states are handled.
7. Positive, negative, and boundary tests exist.
8. `flutter analyze` reports no new errors; tests for the feature pass.
9. The screen is compared against the Figma reference when Figma access is available.
10. Documentation and `IMPLEMENTATION_PROGRESS.md` are updated.

## 8. Release gates

- **Gate A — Data correctness:** migrations apply cleanly; foreign keys and constraints are valid; seed data works.
- **Gate B — Security:** Member/Trainer/Admin RLS tests pass; client cannot self-upgrade role; no service-role key in Flutter.
- **Gate C — Business integrity:** subscription/payment transitions and concurrent booking tests pass.
- **Gate D — UI completeness:** all required role screens and system states exist and match audited Figma.
- **Gate E — Submission readiness:** app builds on the agreed Android environment; test summary and demo script are truthful.

## 9. Decisions that must be confirmed

The SRS is marked a draft. Before final release, confirm: (1) BR-007 active-membership requirement for booking, (2) what a failed payment does to its subscription, (3) date/end-date convention and gym timezone, (4) currency, (5) whether the Figma prototype contains any approved screens beyond SRS scope, and (6) minimum Android/device target. Proposed defaults are documented in `ARCHITECTURAL_DECISIONS.md`.
