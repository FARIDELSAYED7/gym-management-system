# SRS / Figma Gap Analysis

## Sources compared
- SRS: `docs/requirements/1_SWE_Project_SRS.docx` (v1.0, 2026-12-24, Team 1) — extracted and reviewed (FR-001..FR-038, BR-001..BR-012, UC-01..UC-08, NFRs, TBD-01..TBD-07).
- Figma: `https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ` (fileKey `YIUfkS7G6mRuC59jtj8goJ`) — 3 pages, 96 top-level frames, 94 screen-like frames + 1 flow-doc + 1 design-system frame; inspected via Figma MCP metadata/variables (see FIGMA_AUDIT.md for limits).

## Legend
- **Match**: Figma supports/aligns with SRS.
- **Partial**: present but incomplete/ambiguous.
- **Missing**: SRS requires, Figma not shown.
- **Extra (non-conflicting)**: in Figma but not explicitly required by SRS.
- **Conflict/Risk**: Figma could imply behavior that conflicts with SRS/business rules.

## Functional requirements mapping

| SRS | Status | Figma evidence (frame names/IDs) | Gap / action |
|---|---|---|---|
| FR-001 Member registration (name,email,phone,password) | Match | `3:75 Create account · register`, `3:100 regerr`, `3:144 created` | Ensure fields exactly match SRS; no role field. |
| FR-002 Reject invalid/missing/duplicate email | Partial | `3:100 regerr` shows validation error state | UI state exists; duplicate-email/server messages must be implemented per SRS (not visible in design copy). |
| FR-003 Authenticate by email/password | Match | `3:58 login`, `3:133 autherr`, `3:1388 slogin` | Staff separate screen is UI choice; same auth rules apply. |
| FR-004 Role-specific dashboard/navigation | Match | `3:153/3:224 home`, `3:1405 thome`, `3:2051 ahome`, nav bars in `1:195` | Route guards + server role enforcement required (FR-005). |
| FR-005 Prevent unauthorized role access | Partial (UI only) | Role-specific nav/screens exist | UI is not enforcement; must implement RLS/RPC/route guards. No Figma proof needed. |
| FR-006 Sign out + invalidate session | Match | `3:1377 logout`, `3:2040 tlogout`, `3:3538 alogout` | Ensure real token/session invalidation. |
| FR-007 Staff accounts admin-created; public signup Member only | Match/Partial | Register has no role selector; admin has Add Trainer (`3:2428`) | No "Add Admin" screen shown; Admin provisioning may be backend/bootstrap. Must block public staff signup. |
| FR-008 Display active plans | Match | `3:261 plans` | Ensure only active plans queried. |
| FR-009 Plan details before request | Match | `3:316 plan`, `3:446 inactive` | Inactive/stale plan handled. |
| FR-010 Member submits subscription request | Match | `3:316` CTA + `3:368 confirm` | Server validates eligibility. |
| FR-011 Check existing Active/Pending before create | Match | `3:437 exists` | Must be enforced by DB unique partial index + RPC (not just UI). |
| FR-012 Create Pending subscription on accept | Match | `3:377 pending`, `3:392 subpending` | Atomic with payment (FR-013). |
| FR-013 Create Pending payment record and display status | Match | `3:377 pending` shows Payment Pending | Show offline payment instructions/status; exact copy not extracted. |
| FR-014 Assign start/end dates on admin payment confirmation | Partial | Admin paid flow (`3:3152/3:3171/3:3203/3:3110`) | UI shows Paid result; date calculation is backend rule (BR-006). |
| FR-015 Member views current/previous subscriptions | Match | `3:483 sub`, `3:532 subs`, `3:583 nosubs`, `3:392 subpending` | Must include plan name/status/start/end/renewal-end. |
| FR-016 Member views own payment records | Match | `3:620 pays`, `3:673 pay`, `3:720 neterr` | Must show amount/method/status/paid date; own-only. |
| FR-017 Admin view/filter subscriptions | Match | `3:2863 asubs` has search+chips; `3:2935 asub` | Filter by member/plan/status required (chips visible). |
| FR-018 Admin review pending payments and confirm/fail | Match | `3:3028 apending`, `3:3064 apay`, `3:3152 cpaid`, `3:3161 cfail` | Admin-only. |
| FR-019 Paid confirms payment + activates subscription + stores details | Match | Flow 5 doc: "Paid activates subscription"; `3:3203 paidok`, `3:3110 paid` | Must be atomic transaction; record actor/timestamp. |
| FR-020 Preserve history; no silent overwrite | Partial | History lists/details exist (`subs`, `pays`, `asub`, `paid`) | No delete controls visible (good); enforce deactivation/immutability in backend. |
| FR-021 Display active trainer profiles | Match | `3:757 trainers`, `3:845 trainer` | Active-only. |
| FR-022 Display trainer availability windows | Match | `3:882 slots`, `3:936 select` | Published windows only. |
| FR-023 Eligible member requests session in published window | Match | `3:936 select`, `3:992 booked` | Eligibility checks server-side. |
| FR-024 Verify active subscription and no conflicts before save | Partial | `3:1044 noactive`, `3:1000 conflict` | Active-membership check depends on BR-007 (TBD-01). Must also check gym hours/conflicts. |
| FR-025 Save session and show confirmation | Match | `3:992 booked` | Confirmation must include trainer/date/start/end (confirm in UI copy during implementation). |
| FR-026 Reject unavailable/conflicting booking and show updated options | Match | `3:1000 conflict` | Must refresh availability options. |
| FR-027 Trainer views assigned sessions + relevant member info | Match | `3:1446 sessions`, `3:1484 tempty`, `3:1548 session`, `3:1592 minfo` | Only own sessions; limited member info. |
| FR-028 Trainer add/update own availability windows | Match | `3:1628 avail`, `3:1677 cal`, `3:1727 addav`, `3:1806 editav`, `3:1885 avsaved` | Own-only. |
| FR-029 Reject availability change overlapping booked session | Match | `3:1848 avconflict` | Server-side enforcement required. |
| FR-030 Prevent trainer editing others' availability / viewing others' sessions | Partial | `3:1516 denied` exists | Backend RLS/ownership required. |
| FR-031 Admin manage members | Match | `3:2114 members`, `3:2170 member`, `3:2213 addm`, `3:2257 editm`, `3:2297 msaved`, `3:2329 deact` | Deactivate, not delete historical records. |
| FR-032 Admin manage trainers + specialization | Match | `3:2339 atrainers`, `3:2385 atrainer`, `3:2428 addt`, `3:2480 editt`, `3:2520 tsaved`, `3:2552 tdeact` | Admin provisions staff accounts. |
| FR-033 Admin manage membership plans | Match | `3:2630 aplans`, `3:2682 addp`, `3:2732 badplan`, `3:2775 editp`, `3:2821 pdeact`, `3:2831 psaved` | Deactivate plans with history. |
| FR-034 Admin view subscription/payment records | Match | `3:2863 asubs`, `3:2935 asub`, `3:2977 payments`, `3:3028 apending` | Operational access only. |
| FR-035 Record admin identity/timestamp for payment confirmation or privileged updates | Missing in UI | No audit-log screen | Implement as backend audit fields/table/events; surface minimally where useful (e.g., paid detail shows recorded by/paid on exists in `3:3110`). |
| FR-036 Admin create/update gym operating hours per day | Match | `3:3299 schedule`, `3:3351 ehours`, `3:3396 badhours`, `3:3474 hsaved` | Regular hours editor. |
| FR-037 Admin mark closed / effective date range for exceptions | Partial | `3:3433 closure` exists | "Effective date range" not confirmed in metadata; must support effective_from/to. |
| FR-038 Display current gym operating schedule to authenticated users | Match | `3:1324 hours` (member), `3:2004 thours` (trainer), admin schedule view | Read-only for member/trainer. |

## Business rules / security / scope checks

| Rule/Area | Status | Evidence | Risk / required action |
|---|---|---|---|
| BR-001 one role (Member/Trainer/Admin) | Match | Role-specific nav and screens | Enforce server-side; no client role escalation. |
| BR-002 unique email | Partial | Registration validation exists (`regerr`) | Backend unique constraint + friendly error. |
| BR-003 only active plans selectable | Partial | `inactive` plan screen exists | Server must reject stale/deactivated plan requests. |
| BR-004 one Active/Pending subscription at a time | Match | `exists` dialog | DB partial unique index required. |
| BR-005 Pending until admin marks Paid | Match | Pending states + admin confirm paid flow | No auto-activation. |
| BR-006 start/end dates on Paid activation | Partial | Paid flow exists | Date calc in backend; timezone/end-date rule TBD. |
| BR-007 active membership required for booking | **Needs decision** | `3:1044 Select Session · noactive` present | Figma implies YES; SRS says assumption/TBD-01. Do not relax without confirmation. Keep rule explicit. |
| BR-008 session within trainer availability and gym hours | Partial | Availability/booking screens exist; no explicit gym-hours error screen | Must enforce server-side. |
| BR-009 no overlapping active sessions (trainer/member) | Partial | conflict screen exists | DB exclusion constraints + transaction required. |
| BR-010 trainer updates only own availability; no conflict with booked session | Match | trainer availability screens + `avconflict` | Enforce ownership + conflict check. |
| BR-011 deactivate plans with history (no destructive delete) | Partial | `pdeact` exists (deactivate) | Good naming; ensure no hard delete for referenced plans. |
| BR-012 only Admin confirms/fails payments, manages users/plans, updates hours | Match | Admin-only screens | Enforce via RLS/RPC. |
| NFR-SEC-08 no real card data/gateway | Match | No card screens | Do not add. |
| No notifications | Match | No notification screens | Out of scope. |
| No booking cancellation/rescheduling | Match | No cancel/reschedule screens | Keep out. |
| No attendance/workout/diet/inventory/payroll/multi-branch | Match | None observed | Keep out. |
| Admin/Trainer public registration | Match (absent) | No public staff registration | Good. |
| Member edit profile screen | Extra/risk | `3:1246/3:1287` | Allow only safe own fields; no role/status/email ownership bypass; or confirm scope. |
| Trainer profile settings screen | Extra/risk | `3:1965 tset` | Admin manages trainers per FR-032; restrict self-edit fields if kept. |

## Discrepancies requiring decision (blockers/confirmations)

| ID | Discrepancy | SRS refs | Figma refs | Recommended handling |
|---|---|---|---|---|
| GAP-001 | BR-007 active-subscription-required-for-booking is TBD in SRS but represented in Figma (`noactive`). | BR-007, FR-024, TBD-01, DEC-01 | `3:1044` | Confirm with instructor/team. Default: enforce active subscription (matches Figma + safer). |
| GAP-002 | Failed payment effect on subscription not fully specified. | FR-019, UC-03/08, TBD/DEC-02 | `3:3161`, `3:3235` | Default: mark payment Failed and close subscription as Failed (per blueprint DEC-02) so member can request again; confirm. |
| GAP-003 | Membership end-date inclusivity and gym timezone unspecified. | BR-006, FR-014, TBD-03/DEC-03/04 | Active sub detail shows renewal/end date | Use gym-local timezone; default inclusive end date (`activation + duration_days - 1`). |
| GAP-004 | Currency not confirmed (Figma uses `CUR`). | TBD-03, DEC-05 | `3:483`, `3:3064` etc. | Add configurable currency; do not hardcode. |
| GAP-005 | Member profile edit screen exists but not in SRS. | Scope control | `3:1246/3:1287` | Keep minimal (name/phone) if safe; no role/status escalation; mark as UI convenience. |
| GAP-006 | Trainer self profile settings exists; SRS says admin manages trainer details. | FR-032 | `3:1965` | Restrict to non-privileged fields or admin-only; confirm. |
| GAP-007 | Payment "failed" subscription state not shown. | DEC-02 | `3:3235` | Add status mapping in UI (Failed badge exists). |
| GAP-008 | Prototype wiring not verifiable (rate limit). | Figma audit | all | Re-run reaction extraction when MCP quota available; until then wire by flow doc + SRS. |
| GAP-009 | Figma MCP rate limit prevented deep component/style/reaction inspection. | Audit completeness | all | Treat as audit limitation; not a product feature gap. |
| GAP-010 | Audit log UI absent for FR-035. | FR-035 | `3:3110` shows recorded by/paid on only | Backend audit required; minimal UI evidence acceptable. |

## Overall
- Figma coverage is strong for the SRS MVP: all 8 use cases have visible screen flows/states.
- Main risks are not missing screens but unresolved business-rule decisions (BR-007, failed-payment transition, timezone/currency/end-date) and missing machine-verified prototype reactions.
- No out-of-scope feature screens (payments gateway, chat, notifications, attendance, workout plans) were observed.
