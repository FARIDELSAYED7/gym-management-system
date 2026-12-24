# Architectural Decisions and Open Questions

## ADR-001 — Flutter client

**Decision:** Flutter/Dart.  
**Reason:** The SRS defines Flutter as the planned mobile client. Android is the first supported target; iOS can be enabled if the team has the build/test environment.

## ADR-002 — Supabase Auth + PostgreSQL

**Decision:** Use Supabase as the managed backend platform.  
**Reason:** The data is relational and needs foreign keys, partial uniqueness, transactions, row-level authorization, and robust overlap protection. PostgreSQL is a better fit than a document-only data model for the SRS ERD.  
**Trade-off:** The team must configure policies and server-side SQL/RPC carefully; using Supabase does not automatically make the system secure.

## ADR-003 — Provider + ChangeNotifier

**Decision:** Use Provider for screen-level ViewModels.  
**Reason:** It is relatively easy to learn, explain in a viva, and test. Keep providers feature-scoped and avoid one global state object.  
**Revisit if:** state complexity becomes much larger than expected.

## ADR-004 — go_router

**Decision:** Use go_router for named navigation and role-aware redirects.  
**Reason:** Keeps route definitions and access-aware navigation centralized. Route guards are not the security boundary; RLS is.

## ADR-005 — Feature-First + MVVM + Repository

**Decision:** Each business feature owns its presentation, domain contract, and data implementation.  
**Reason:** Supports separation of concerns, maintainability, testability, and an understandable architecture for a two-person team. Keep abstraction proportional to the feature.

## ADR-006 — Critical business logic on the server

**Decision:** Put subscription creation/payment finalization/booking/availability enforcement in PostgreSQL RPC or trusted Edge Functions.  
**Reason:** Client checks are bypassable and cannot safely prevent concurrent conflicts. Database transactions and constraints are authoritative.

## ADR-007 — Physical `users` mapping

**Decision:** Keep the SRS `users` application entity as `public.users`, linked to `auth.users`; credentials stay in Supabase Auth.  
**Reason:** Preserves the SRS domain model without implementing custom password handling. Public signup hardcodes the Member role.

## ADR-008 — Booking overlap prevention

**Decision:** Use Postgres exclusion constraints on trainer ID + time range and member ID + time range for booked sessions, in addition to validation in the booking RPC.  
**Reason:** A pre-check followed by an insert is vulnerable to two concurrent requests. The database constraint is the final guard.

## ADR-009 — Audit history

**Decision:** Recommend a technical `audit_logs` table to preserve every privileged change required by FR-035.  
**Reason:** A single `updated_by` field preserves only the latest editor, not each update. This is a technical implementation table, not a new user-facing feature. Confirm whether the instructor accepts adding it beyond the nine core SRS tables.

## Open questions to close before release

| ID | Question | Proposed default | Owner / evidence |
|---|---|---|---|
| DEC-01 | Does BR-007 require Active subscription for every booking? | Yes, pending confirmation | Team/instructor confirmation; SRS TBD-01. |
| DEC-02 | What happens to subscription after payment is marked Failed? | Close it as Failed so a new request can be made | Confirm with team/instructor; SRS leaves this transition unclear. |
| DEC-03 | Is membership end date inclusive? | `activation date + duration_days - 1` in gym timezone | Confirm against instructor expectation. |
| DEC-04 | What is gym timezone? | One configured IANA timezone | Team confirmation. |
| DEC-05 | What currency should be shown? | Configuration value, do not hardcode before confirmation | Team/gym assumption. |
| DEC-06 | Are failed payments retried under same subscription? | No by default; a failed attempt closes that subscription | Confirm with UC-03/UC-08 flow. |
| DEC-07 | Are booking cancellation/rescheduling features required? | No for V1 | SRS TBD-05 says not included unless approved. |
| DEC-08 | Can a Trainer mark a session completed? | No for V1 | SRS TBD-06 says not included. |
| DEC-09 | Are there screens/actions in Figma not represented by SRS? | Inspect and classify before implementation | Figma audit. |
| DEC-10 | Does instructor require exactly nine ERD tables? | Keep nine core tables; document audit_logs as a technical extension if accepted | Compare grading guidance/instructor preference. |
| DEC-11 | What Android min version/device will be used? | Choose after checking demo environment | SRS TBD-07. |

Never hide an unresolved business decision inside code. Record the chosen behavior in docs and tests.
