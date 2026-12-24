# Prototype Flow Map

## Source and evidence
- Figma file: `https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ`
- Evidence sources: (1) top-level frame inventory from `get_metadata` for pages `0:1,1:2,1:3` (complete), (2) flow documentation frame `1:195` "06 — User Flows & Navigation" (page `1:3`, fully read), (3) screen names/states.
- **Programmatic prototype reactions:** NOT extracted. `use_figma` extraction of node `reactions` was blocked by 64KB return limit on first attempt and subsequent Figma MCP Starter plan rate limit. **Prototype connections inspected (machine-readable): 0.** The flows below are therefore mapped from explicit in-file flow documentation + screen adjacency/naming; each is marked as "documented / inferred", not "reaction-verified".

## Role navigation (documented in frame `1:195`)

| Role | Navigation (as documented) | Figma evidence |
|---|---|---|
| Member | Home \| Plans \| Trainers \| Bookings \| Profile | `1:196`-`1:200` |
| Trainer | Home \| Sessions \| Availability \| Profile | `1:201`-`1:205` |
| Admin | Dashboard \| Members \| Trainers \| More (Plans, Subscriptions, Payments, Gym Schedule, Profile, Logout) | `1:206`-`1:210` |

## Documented user flows (from `1:195`)

### Flow 1 — Registration (UC-01 / FR-001..FR-004)
`Splash (3:52)` → `Register (3:75)` → `Validate` → `Account Created (3:144)` → `Member Dashboard (3:153/3:224)`.
- Alternate/error screens present: `regerr (3:100)`, `loading (3:127)`, `autherr (3:133)`.
- Also present: `login (3:58)`, `logout (3:1377)`.
- Gaps: no explicit email-verification screen (SRS doesn't require; OK). Public registration creates Member only (FR-007) — no role selector shown (good).

### Flow 2 — Subscription (UC-03 / FR-008..FR-014)
`Dashboard (3:153/3:224)` → `Plans (3:261)` → `Plan Details (3:316)` → `Confirm (3:368)` → `Pending + Payment Instructions (3:377)` → `Status (3:392 / 3:483)`.
- Alternates present: `exists (3:437)` (already has Active/Pending sub, BR-004/FR-011), `inactive (3:446)` (plan deactivated/stale), `subpending (3:392)`, `sub (3:483)`, `subs/nosubs (3:532/3:583)`, `pays/pay/neterr (3:620/3:673/3:720)`.
- Gaps: no explicit "payment instructions" detail content visible in metadata; currency shown as `CUR` placeholder.

### Flow 3 — Booking (UC-05 / FR-021..FR-026)
`Dashboard` → `Trainers (3:757)` → `Profile (3:845)` → `Availability (3:882)` → `Select Time (3:936)` → `Validate` → `Confirmation (3:992)` → `Upcoming (3:1081)`.
- Alternates present: `notrainers (3:808)`, `conflict (3:1000)`, `noactive (3:1044)`, `previous (3:1125)`.
- Gaps/risk: `noactive` screen exists (implies booking blocked without active membership) which matches BR-007 assumption — but BR-007 is TBD-01 in SRS. Must confirm. No "outside gym hours / outside availability window" specific error screen named (conflict screen may be generic).

### Flow 4a — Trainer Availability (UC-06 / FR-028..FR-030)
`Login (3:1388)` → `Trainer Home (3:1405)` → `Availability (3:1628)` → `Add/Edit (3:1727/3:1806)` → `Check Conflicts` → `Save (3:1885)`.
- Alternates: `cal (3:1677)`, `badtime (3:1769)`, `avconflict (3:1848)`.
- Gaps: no explicit "overlaps booked session" message text extracted (but avconflict exists - aligns with FR-029).

### Flow 4b — Trainer Sessions (UC-06 / FR-027,FR-030)
`Trainer Home` → `Assigned Sessions (3:1446)` → `Session Details (3:1548)` → `Member Info (3:1592)`.
- Alternates: `tempty (3:1484)`, `denied (3:1516)`.

### Flow 5 — Payment (UC-08 / FR-018..FR-020)
`Admin Home (3:2051)` → `Pending Payments (3:3028)` → `Details (3:3064)` → `Paid / Failed (3:3152/3:3161 confirm dialogs)` → `Status Updated (3:3203 paidok / 3:3235 failed)`.
- Alternates: `paying (3:3171)`, `payerr (3:3267)`, `payments (3:2977)`, `paid (3:3110)`.
- Notable: flow doc states "Paid activates subscription" (matches FR-019/BR-006). Failed path exists but resulting subscription state not shown (SRS TBD-02 / DEC-02).

### Flow 6 — Management (UC-07 / FR-031..FR-035)
`Admin Home` → `Records` → `Add / Edit / Deactivate` → `Confirm` → `Updated`.
- Covered screens: members (3:2114/3:2170/3:2213/3:2257/3:2297/3:2329), trainers (3:2339/3:2385/3:2428/3:2480/3:2520/3:2552), plans (3:2630/3:2682/3:2732/3:2775/3:2821/3:2831).
- Gaps: no explicit "audit log/history" screen (FR-035 requires recording actor/timestamp; can be backend-only + reflected in details).

### Flow 7 — Gym Schedule (UC-08 / FR-036..FR-038)
`Admin Home` → `Gym Schedule (3:3299)` → `Edit Hours / Add Exception (3:3351/3:3433)` → `Validate` → `Saved (3:3474)`.
- Alternates: `badhours (3:3396)`. Read-only views: member `hours (3:1324)`, trainer `thours (3:2004)`.
- Gap: closure/exception screen exists (`closure 3:3433`) but date-range effective dates not visible from metadata; FR-037 requires effective date range.

## Cross-cutting / disconnected / ambiguous findings

| Finding | Severity | Detail |
|---|---|---|
| Prototype reactions not machine-verified | High (audit) | No node-level reaction wiring could be extracted; navigation is inferred from flow doc and screen names. |
| "Select Session" naming vs SRS "booking form" | Low | Same intent; preserve frame name mapping. |
| Admin "More" hub | Low | Reasonable nav pattern; not in SRS but doesn't violate it. Contains Plans/Subscriptions/Payments/Schedule/Profile/Logout. |
| Staff sign-in screen (`slogin`) separate from member login | Medium | SRS allows same auth with role routing; separate screen is acceptable if it doesn't create a separate insecure auth path. Must not allow public staff registration. |
| `noactive` booking block screen | Medium | Implies BR-007 enforced in UI. Matches SRS assumption but BR-007 is TBD-01; keep behavior configurable/confirmed. |
| No booking cancellation/reschedule screens | OK | Correctly absent (out of scope). |
| No real payment gateway/card screens | OK | Correctly absent. |
| No attendance/workout/diet screens | OK | Correctly absent. |
| Member "Edit Profile" screen | Medium | SRS has no explicit "edit profile" FR (FR-001 registers; admin manages). Allow only safe own-profile fields, no role/status changes; confirm scope. |
| Trainer "Profile Settings" (`tset`) | Medium | SRS gives Admin trainer management (FR-032); trainer self-edit of specialization/bio may conflict unless limited. Needs decision. |
| Payment failure subscription outcome not visualized | Medium | `failed` payment screen exists but no subscription-failed screen/state shown; DEC-02/TBD-02 unresolved. |
| Logout confirmations exist for all roles | OK | Supports FR-006. |
| "Gym Hours" read-only for Member/Trainer present | OK | Matches FR-038. |
| No screen for "subscription expired" transition/action | Low | Expiry can be computed/server-side; UI should display Expired badge/state (badge exists). |

## Reachability notes (inferred)
- All major SRS flows have at least one screen path represented in the inventory.
- Dead-end risk (unverifiable without reactions): confirmation/success screens (`created`, `pending`, `booked`, `*saved`, `paidok/failed`) depend on CTA wiring; must be wired during implementation.
- Dialog screens (`confirm`, `exists`, `logout`, `deact`, `tdeact`, `pdeact`, `cpaid`, `cfail`, `alogout`, `tlogout`) must return to originating context on cancel and to correct next state on confirm.
