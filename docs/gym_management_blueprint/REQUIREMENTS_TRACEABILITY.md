# Requirements Traceability Matrix

This matrix is based on SRS Version 1.0. Exact Figma frame names and IDs are pending inspection; the UI column currently names logical screen groups only.

| Requirement | Logical feature / role | UI surface | Data / server responsibility | Acceptance evidence |
|---|---|---|---|---|
| FR-001 | Auth / Member | Register | Auth signup + `users` + `member_profiles`; server-created Member role | Valid signup creates one Member account/profile. |
| FR-002 | Auth / Member | Register form | Unique normalized email; required-field/email validation | Missing/invalid/duplicate email rejected. |
| FR-003 | Auth / All | Sign in | Supabase Auth; account-status check | Valid credentials sign in; invalid/inactive account rejected. |
| FR-004 | App shell / All | Role dashboard + navigation | Read trusted role from `users`; route redirect | Each role lands in correct dashboard. |
| FR-005 | Security / All | Role-specific navigation | RLS/RPC server-side role checks | Direct unauthorized API/RPC attempt denied. |
| FR-006 | Auth / All | Profile/menu sign out | Auth sign-out and token/session invalidation | Sign out ends session and protected routes redirect. |
| FR-007 | Admin + Auth | Staff create/edit | Trusted Admin provisioning; public signup forced to Member | Public signup cannot set Trainer/Admin role. |
| FR-008 | Plans / Member | Plans list | Active `membership_plans` query | Only active plans appear. |
| FR-009 | Plans / Member | Plan details | `membership_plans` read | Selected plan details show duration, price, facilities, description. |
| FR-010 | Subscriptions / Member | Subscribe action | `request_subscription` RPC | Authenticated member can request an active plan. |
| FR-011 | Subscriptions / Member | Subscribe validation | Partial unique index + transactional eligibility check | Second Active/Pending request rejected, including concurrent requests. |
| FR-012 | Subscriptions / Member | Request confirmation/status | `subscriptions` insert with Pending | Exactly one Pending subscription linked to member and plan. |
| FR-013 | Payments / Member | Payment instructions/status | Pending `payments` insert in same transaction | Subscription and Pending payment both exist or neither exists. |
| FR-014 | Payments / Admin | Payment confirmation result | Atomic RPC activates subscription and calculates dates | Paid payment activates linked subscription with correct dates. |
| FR-015 | Subscriptions / Member | Membership/history | Owner-scoped `subscriptions` query | Member sees current and historical own subscriptions only. |
| FR-016 | Payments / Member | Payment history/details | Owner-scoped payments via subscription ownership | Amount/method/status/paid date appear for own records only. |
| FR-017 | Admin | Subscription list/filter | Admin query on subscriptions with member/plan/status filters | Admin can filter and inspect records. |
| FR-018 | Admin / Payments | Pending payment queue/detail | Admin-only pending payments query and finalization RPC | Admin can mark a Pending payment Paid or Failed. |
| FR-019 | Admin / Payments | Payment outcome | Locked transactional update of payment + subscription | Paid transition and activation are atomic; no split state. |
| FR-020 | All authorized roles | History/detail | Foreign keys, deactivation, immutable history policy | Old records remain viewable; no silent overwrite/delete. |
| FR-021 | Trainers / Member | Trainer directory/profile | Active `trainer_profiles` joined to `users` | Only active trainers are discoverable. |
| FR-022 | Trainers / Member | Trainer availability | Published `trainer_availability` query | Member sees only published usable windows. |
| FR-023 | Bookings / Member | Booking form | `create_training_booking` RPC | Eligible member can request a session in a published window. |
| FR-024 | Bookings / Member | Booking submit | RPC validates membership, trainer, gym hours, trainer/member conflicts | Every invalid/out-of-hours/conflicting booking is rejected. |
| FR-025 | Bookings / Member | Confirmation | `training_sessions` insert | Server-confirmed booking shows trainer/date/start/end. |
| FR-026 | Bookings / Member | Conflict/slot refresh | Constraint conflict translation + refreshed availability | Rejected slot returns updated availability options. |
| FR-027 | Trainer | Assigned sessions list/detail | Own-trainer-scoped `training_sessions` and limited member summary | Trainer sees only sessions assigned to self. |
| FR-028 | Trainer | Availability editor | `upsert_own_availability` RPC / own-row RLS | Trainer can add/update own windows. |
| FR-029 | Trainer | Availability editor conflict state | Transactional overlap check against booked sessions | Availability update conflicting with a booking is rejected. |
| FR-030 | Trainer | Own availability/sessions | RLS using `auth.uid()` + trainer role | Trainer cannot edit another trainer's window or view their sessions. |
| FR-031 | Admin | Member management | Admin-only user/member CRUD; deactivation not destructive deletion | Admin can create/update/view/deactivate members. |
| FR-032 | Admin | Trainer management | Admin-only staff provisioning + trainer profile management | Admin can create/update/view/deactivate trainer accounts and specialization. |
| FR-033 | Admin | Plan management | Admin-only `membership_plans` CRUD | Admin manages plans; plan with history is deactivated, not deleted. |
| FR-034 | Admin | Subscription/payment operations | Admin read access to operational records | Admin can view relevant subscription/payment records. |
| FR-035 | Admin | Admin action feedback/history | Audit metadata / recommended `audit_logs` technical table | Actor and timestamp recorded for each payment/privileged update. |
| FR-036 | Admin | Gym hours editor | Admin-only `gym_schedule` create/update | Admin can maintain regular hours per weekday. |
| FR-037 | Admin | Closure exception editor | `gym_schedule` effective date ranges and closure flag | Closed days and date-range exceptions are applied correctly. |
| FR-038 | All authenticated roles | Gym hours view | Read-only `gym_schedule` query | Member, Trainer, Admin can view current published hours. |

## Nonfunctional requirements coverage

| SRS requirement | Implementation measure | Test / evidence |
|---|---|---|
| NFR-PERF-01 | Optimize list/detail queries and indexes; test up to 30 concurrent active users | 95th percentile ordinary read target ≤3 seconds in the agreed demo environment. |
| NFR-PERF-02 | Keep writes bounded and return server-confirmed results | Successful specified writes target ≤4 seconds under normal test conditions. |
| NFR-PERF-03 | Index trainer/plan search fields and limit/paginate results | Search target ≤3 seconds on academic dataset. |
| NFR-PERF-04 | Transactional booking RPC + exclusion constraints | Concurrent same-slot requests: exactly one succeeds. |
| NFR-SEC-01 | Supabase Auth password handling; no custom plaintext or reversible password store | Inspect schema/config; no password field in app database. |
| NFR-SEC-02 | Server-side Admin role checks | Non-Admin direct RPC/API requests denied. |
| NFR-SEC-03 | Member ownership RLS on profile/subscriptions/payments/bookings | Cross-member read/write tests denied. |
| NFR-SEC-04 | Trainer ownership RLS on availability/sessions | Cross-trainer access tests denied. |
| NFR-SEC-05 | Admin-only data policies and audit records | Payment/admin change has actor + timestamp. |
| NFR-SEC-06 | HTTPS deployment; protected Supabase session; sign-out | Network/config inspection and sign-out test. |
| NFR-SEC-07 | Server validation, parameterized Supabase queries/RPC | Invalid payload and injection-oriented tests. |
| NFR-SEC-08 | No card number/CVV storage; offline payment method only | Schema review and UI review. |
| Usability | Consistent navigation, labeled fields, touch targets, accessible contrast | Task walkthrough and accessibility checklist. |
| Reliability | No optimistic success before persisted server response | Simulate network/server failure; no false confirmation. |
| Correctness | Explicit state transitions and database invariants | Unit + database integration tests. |
| Maintainability | Feature-first MVVM/repositories and documented contracts | Architecture review; no Supabase calls in widgets. |
| Portability | Android first; avoid platform-specific code unless needed | Android build; iOS may be checked if team environment permits. |
| Testability | Trace each FR to test/demo scenario | This matrix plus test report. |

## Use-case coverage

| Use Case | Main implementation slices |
|---|---|
| UC-01 Register Account and Sign In | Auth, user profile, role resolution, session handling. |
| UC-02 Browse Membership Plans | Public active plan list and detail. |
| UC-03 Subscribe to a Membership Plan | Eligibility, Pending subscription, Pending payment, payment instructions. |
| UC-04 View Subscription and Payment History | Owner-scoped subscription/payment queries and empty/error states. |
| UC-05 Browse Trainers and Book a Personal Training Session | Trainer directory, slots, membership/gym-hours/conflict validation, booking transaction. |
| UC-06 Manage Trainer Availability and View Assigned Sessions | Own availability editor, overlap protection, assigned-session list/detail. |
| UC-07 Manage Members, Trainers, and Membership Plans | Admin data management and staff provisioning. |
| UC-08 Manage Payments and Gym Operating Schedule | Payment finalization + activation; regular hours and exceptions. |

## Change control

Any added screen, action, or table must cite an existing FR/BR or be recorded as a proposed scope change. Figma-only actions that contradict the SRS must not be implemented silently. Update this matrix whenever a requirement, database table, or flow changes.
