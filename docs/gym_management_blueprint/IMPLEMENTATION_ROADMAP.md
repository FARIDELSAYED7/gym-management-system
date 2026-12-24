# Implementation Roadmap

The implementation agent must execute these phases in order, but may split tasks internally. It must not stop to ask for approval after each phase. It must write progress and tests before proceeding.

| Phase | Goal | Main deliverables | Exit criteria |
|---|---|---|---|
| 0 | Baseline and design audit | SRS review, decision log, Figma screen/token/flow inventory, discrepancies | Open business decisions recorded; Figma inventory complete when access is available. |
| 1 | Repository and environment | Flutter project, Git structure, packages, linting, README, `.env.example` | App launches; configuration validates; no secret committed. |
| 2 | Database foundation | PostgreSQL migrations, enums, 9 core tables (+ optional audit log), indexes, seed data | Clean migration succeeds; constraints and seeds verified. |
| 3 | Security foundation | RLS policies, role helper functions, grants, auth trigger, bootstrap Admin | Member/Trainer/Admin negative tests pass; role cannot be forged by client. |
| 4 | Auth vertical slice | Register, sign-in, sign-out, profile, role routing, provision staff path | UC-01 works with real Auth/backend and tests. |
| 5 | Shared UI foundation | Design tokens, app shell, role navigation, form/button/card components, common states | Shared components match audited Figma and are used by features. |
| 6 | Plans/subscriptions/payments | Public/member plan catalogue, subscribe RPC, member history, admin payment queue/finalization | UC-02/03/04/08 payment slice passes transaction and ownership tests. |
| 7 | Trainer discovery and booking | Directory, availability browsing, booking RPC, booking confirmation, member sessions | UC-05 works; concurrency test proves no double booking. |
| 8 | Trainer workflow | Availability editor, assigned sessions, member summary | UC-06 works; cross-trainer tests pass. |
| 9 | Admin management and gym hours | Member/trainer/plan CRUD, subscription filters, gym schedule editor/view | UC-07/08 complete; audit metadata present. |
| 10 | Figma parity and quality | All screens/states, assets, accessibility, visual refinements | Screen inventory is implemented; parity checklist reviewed. |
| 11 | Stabilization and submission | Full tests, builds, docs, demo data, demo script, known-issues report | Release gates A–E pass or blockers are explicitly documented. |

## Phase 0 — Baseline and design audit

1. Read every SRS section, appendix, and diagram; use FR/BR/UC identifiers.
2. Compare course deliverables against the current SRS and note any mismatches.
3. Resolve or record TBD-01 through TBD-07.
4. Inspect Figma pages/frames, component variants, design tokens, and every important prototype flow.
5. Identify demo-only controls and scope conflicts.
6. Complete traceability and Figma mapping documents.

**Do not fabricate Figma details** if the file is inaccessible. In that case create an explicit blocker and continue non-visual work.

## Phase 1 — Repository and app bootstrap

1. Create Flutter app and Git repository structure.
2. Add Provider, go_router, supabase_flutter, intl, and only packages justified by actual screens/tests.
3. Configure analysis options and formatting.
4. Create app root, error handling, config validation, Supabase initialization, and initial route.
5. Add `.env.example`; verify actual credentials are ignored by Git.
6. Add CI or a repeatable local validation script if practical.

## Phase 2 — Database foundation

1. Implement migrations in the order in `DATABASE_IMPLEMENTATION.md`.
2. Keep migration files small and focused.
3. Add check constraints, unique indexes, date constraints, and exclusion constraints.
4. Add synthetic data for every role and major state.
5. Run migrations from an empty test database; verify foreign-key behavior and query performance.

## Phase 3 — RLS and server functions

1. Enable RLS on every exposed table.
2. Implement secure role helpers and least-privilege grants.
3. Add public signup trigger that always creates Member.
4. Implement `request_subscription`, `admin_finalize_payment`, `create_training_booking`, and `upsert_own_availability`.
5. Add audit writes for privileged changes.
6. Test each function as Member A, Member B, Trainer A, Trainer B, and Admin.

## Phase 4 — Authentication vertical slice

1. Build register and sign-in screens using audited Figma layouts.
2. Add Auth repository and ViewModels.
3. Load trusted role/status and route to appropriate dashboard.
4. Add sign-out and protected route redirects.
5. Implement trusted staff provisioning if required by the demo.
6. Add unit/widget/integration tests for UC-01.

## Phase 5 — Shared UI and navigation

1. Translate Figma tokens into ThemeData and theme extensions.
2. Build reusable input, button, card, list, status, dialog, loading, empty, and error widgets where actual repetition exists.
3. Implement role-specific shell/navigation.
4. Confirm exact route structure against audited prototype flows.
5. Avoid static mock data in production paths; fixtures belong only in tests/demo seed data.

## Phase 6 — Member plan/subscription/payment slice

1. Build plan list and detail.
2. Build subscribe request and pending-state confirmation.
3. Implement atomic `request_subscription` use case/repository.
4. Build membership history and payment history.
5. Build Admin pending payment list/detail.
6. Implement atomic Paid/Failed finalization and audit records.
7. Test duplicate subscriptions, stale plans, payment retries, and ownership.

## Phase 7 — Trainer discovery and booking

1. Build trainer list/profile.
2. Build availability display and date/time selection.
3. Build booking review and server submission.
4. Implement server checks and Postgres exclusion constraints.
5. Build confirmation and conflict refresh states.
6. Run concurrent double-booking tests.

## Phase 8 — Trainer workflow

1. Build own availability calendar/editor.
2. Implement own-window upsert RPC.
3. Block intervals that overlap booked sessions.
4. Build assigned sessions list/detail and limited member summary.
5. Test cross-trainer access denial.

## Phase 9 — Admin and gym schedule

1. Implement member management.
2. Implement trainer account/profile provisioning and management.
3. Implement plan management and deactivation behavior.
4. Implement subscription filters/details.
5. Implement regular hours and date-range closure exceptions.
6. Implement schedule read-only screens for all authenticated roles.
7. Add audit entries and test history preservation.

## Phase 10 — Figma parity and quality

1. Compare each Figma frame with the Flutter screen at the same viewport.
2. Fix spacing, typography, colors, icons, images, and navigation.
3. Complete loading, empty, error, validation, conflict, and success states.
4. Verify role navigation, safe areas, keyboard, scroll, and device sizes.
5. Record approved discrepancies and any intentional implementation differences.

## Phase 11 — Stabilization and academic demo

1. Run all static analysis and automated test suites.
2. Run RLS, RPC, transaction, and concurrency tests.
3. Run performance checks against SRS thresholds.
4. Build Android artifact in the agreed environment.
5. Prepare synthetic demo accounts and data.
6. Prepare concise demo walkthrough covering at least four core main functionalities (the course bonus minimum).
7. Update README, setup guides, known limitations, architecture/database/security docs, and results.
8. Never mark an unavailable test/build as passed.

## Per-phase progress record

Maintain `IMPLEMENTATION_PROGRESS.md` with:

- Current phase and task.
- Files created/changed.
- Migrations/functions added.
- Tests run and exact outcomes.
- Build status.
- Unresolved blocker and workaround.
- Next deterministic task.

Commit after each coherent vertical slice where Git is available. Do not discard working code to regenerate it from scratch.
