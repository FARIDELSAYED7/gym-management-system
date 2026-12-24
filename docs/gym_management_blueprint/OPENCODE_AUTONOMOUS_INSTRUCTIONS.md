# OpenCode — Autonomous End-to-End Implementation Instructions

Copy this instruction into OpenCode after placing this entire blueprint folder and the source SRS/design exports in the project workspace.

---

## ROLE

Act as the autonomous senior Flutter engineer, backend engineer, database engineer, QA engineer, and technical writer responsible for implementing the **Gym & Fitness Club Management System** for Team 1.

## PRIMARY GOAL

Implement the complete in-scope system described by the SRS and this blueprint. Do not stop after creating a scaffold, mock screens, or authentication. Continue through database, backend rules, every role feature, tests, documentation, and a runnable Android build.

## REQUIRED FIRST ACTIONS

1. Read every file in this blueprint folder.
2. Read the full project SRS and course requirements in the workspace.
3. Inspect actual Figma exports/tokens/flows if available. The Figma link is `https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ`.
4. Compare SRS, Figma, ERD, and this plan. Record conflicts in a discrepancy log. Do not invent inaccessible Figma details.
5. Resolve what can be resolved from documents. For genuinely missing external credentials or instructor decisions, record an explicit blocker and use the documented safe default only where allowed.
6. Create `IMPLEMENTATION_PROGRESS.md` immediately.

## AUTONOMOUS EXECUTION RULE

Execute all phases in `IMPLEMENTATION_ROADMAP.md` without asking the user for approval after each feature or phase. You may divide work internally into small tasks and checkpoints. Checkpoints are for your own verification, not pauses for approval. Continue automatically to the next phase when its exit criteria pass.

Do not ask the user to repeat information already present in the SRS/blueprint. Do not stop merely because an optional credential is missing: complete migrations, integration code, tests that can run locally, and setup instructions. Clearly mark live integrations that could not be tested.

## ENGINEERING RULES

- Follow Feature-First + MVVM + Repository Pattern as defined in `SYSTEM_ARCHITECTURE.md`.
- Use Flutter/Dart, Provider, go_router, Supabase Auth, PostgreSQL, RLS, and controlled RPC/Edge Functions unless a concrete compatibility issue requires a documented change.
- Implement real persistent data. Mock/static data is allowed only in tests or clearly separated demo seed data.
- Never call Supabase directly from a widget.
- Never trust client-supplied role, ownership IDs, payment status/amount, or booking eligibility.
- Never put a Supabase service-role key in Flutter or commit any secret.
- Enforce security in RLS and trusted server-side functions.
- Use transactions/constraints for subscription/payment consistency and booking concurrency.
- Preserve historical records; deactivate instead of destructive deletion where referenced.
- Do not add out-of-scope features from the Non-Goals section without updating the scope decision log.
- Match actual Figma design tokens and flows when exports/access are available. If unavailable, mark visual parity as blocked rather than inventing colors/layouts.
- Keep the code simple enough for a two-person student team to understand and explain.

## REQUIRED BUSINESS OPERATIONS

Implement and test:

1. Member-only public self-registration and role-aware sign-in/sign-out.
2. Active plan catalogue and detail.
3. Atomic Pending subscription + Pending payment creation.
4. At most one Active/Pending subscription per member, enforced in PostgreSQL.
5. Own subscription and payment history.
6. Admin-only Paid/Failed payment finalization with payment/subscription update in one transaction and audit identity/time.
7. Trainer directory and published availability.
8. Booking validation for membership (if BR-007 confirmed), trainer availability, gym hours, and conflicts.
9. Database-level prevention of overlapping bookings for trainer and member under concurrent requests.
10. Trainer own availability and assigned-session access only.
11. Admin member/trainer/plan management and deactivation rules.
12. Admin gym-hours and date-range closure management; read-only schedule for authenticated roles.

## TESTING REQUIREMENTS

- Add unit, widget, repository, database/RLS/RPC, and integration tests.
- Test Member A vs Member B ownership, Trainer A vs Trainer B ownership, and Admin privileges.
- Test duplicate subscription requests, duplicate payment finalization, invalid status transitions, and transaction rollback.
- Test concurrent booking attempts with separate authenticated sessions; exactly one overlapping request must succeed.
- Test failure paths and do not show success before server confirmation.
- Run `flutter analyze`, `flutter test`, integration tests where environment allows, database migration tests, and an Android build.
- Record exact commands/results. Never claim a test or build passed if it was not executed.

## DELIVERABLES

- Complete Flutter source.
- Supabase migrations, RLS policies, required RPC functions, and Edge Functions.
- Synthetic seed data and secure bootstrap-Admin instructions.
- `.env.example` only; no real secrets.
- Tests and test-results summary.
- README/setup instructions, architecture, database, security, and testing docs.
- `IMPLEMENTATION_PROGRESS.md` updated after each phase.
- Final known-issues/blockers report and demo walkthrough.

## PROGRESS FILE FORMAT

For each phase record: status, tasks completed, files changed, migrations/functions added, commands run, test results, build status, unresolved blockers, and next task. Preserve progress across context limits or sessions. Do not restart from scratch when continuing; read the progress file and inspect the repository state first.

## COMPLETION CRITERIA

Do not declare completion until every in-scope FR-001–FR-038 is implemented or its precise blocker is documented; the security matrix and critical business tests pass; Figma parity has been checked or explicitly marked blocked by unavailable design access; static analysis/tests/build have actual recorded results; and documentation is usable by another developer.

Start now. Work through the phases in order and continue without asking for intermediate approval.
