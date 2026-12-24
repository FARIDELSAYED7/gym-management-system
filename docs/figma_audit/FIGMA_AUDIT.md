# Figma Audit

## Audit metadata
- Date: 2026-12-24
- Auditor: OpenCode (Big Pickle) via Figma MCP
- Figma file: https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ
- Figma session (MCP): `d7c0bc23-03bc-4c31-a510-0e4f81ad2ace` (created for this audit)
- Authenticated Figma user (whoami): FARID ELSAYED (faridelsayed7@gmail.com), plan `faridelsayed7's team` (starter, admin, code_layers_enabled=true)

## Access verification (REQUIRED)
**Figma access: SUCCESSFUL (read access confirmed).**

Evidence:
- `tools.figma.whoami` succeeded and returned the authenticated user/plan.
- `tools.figma.create_session` succeeded for fileKey `YIUfkS7G6mRuC59jtj8goJ` (sessionId `d7c0bc23-03bc-4c31-a510-0e4f81ad2ace`).
- `tools.figma.get_metadata` succeeded for the document (listed top-level pages) and for each page node (`0:1`, `1:2`, `1:3`).
- `tools.figma.get_variable_defs` succeeded (returned design variables/tokens) for node `1:32`.
- `tools.figma.use_figma` (read-only inspection code) succeeded once to extract page/frame inventory counts, but a follow-up larger extraction exceeded the 64KB return limit and was not committed; subsequent `use_figma` calls hit the Figma MCP Starter plan tool-call rate limit. See "Limits / inaccessible content".

## Inspected scope (actual)
### Pages (3 total, all inspected at metadata level)
| Page node ID | Page name | Top-level frames/text nodes (metadata) |
|---|---|---:|
| `0:1` | `00–01 · Overview & Design System` | 1 frame (design system) |
| `1:2` | `02–03 · Authentication & Member` | 37 frames + 2 section title text nodes |
| `1:3` | `04–06 · Trainer, Admin & Flows` | 58 frames + 2 section title text nodes |

**Total top-level frames across pages: 96** (1 design system + 37 + 58).
**Screen-like mobile frames (390x844): 94** (all frames on pages `1:2` and `1:3` except `1:195` which is a 1004x1276 flow/navigation documentation frame; plus the design system frame is 1576x2273).

### Frame inventory (all top-level frames enumerated)
#### Page `0:1` — 00–01 · Overview & Design System
- `1:32` `01 — Design System` (1576x2273) — contains cover, color swatches, typography samples, and component section.

#### Page `1:2` — 02–03 · Authentication & Member (37 frames)
Auth (7): `3:52 splash · splash`, `3:58 Welcome back · login`, `3:75 Create account · register`, `3:100 Create account · regerr`, `3:127 loading · loading`, `3:133 Sign in · autherr`, `3:144 created · created`.
Member (30): `3:153 Hi Omar 👋 · home`, `3:224 Hi Omar 👋 · homenew`, `3:261 Membership Plans · plans`, `3:316 Plan Details · plan`, `3:368 confirm · confirm`, `3:377 pending · pending`, `3:392 Subscription Status · subpending`, `3:437 exists · exists`, `3:446 Plan Details · inactive`, `3:483 My Subscription · sub`, `3:532 Subscription History · subs`, `3:583 Subscription History · nosubs`, `3:620 Payment History · pays`, `3:673 Payment Details · pay`, `3:720 Payment History · neterr`, `3:757 Trainers · trainers`, `3:808 Trainers · notrainers`, `3:845 Trainer Profile · trainer`, `3:882 Availability · slots`, `3:936 Select Session · select`, `3:992 booked · booked`, `3:1000 Select Session · conflict`, `3:1044 Select Session · noactive`, `3:1081 My Sessions · upcoming`, `3:1125 My Sessions · previous`, `3:1177 My Profile · profile`, `3:1246 Edit Profile · edit`, `3:1287 Edit Profile · saved`, `3:1324 Gym Hours · hours`, `3:1377 logout · logout`.

#### Page `1:3` — 04–06 · Trainer, Admin & Flows (58 frames)
Flow doc (1): `1:195 06 — User Flows & Navigation` (1004x1276) — documents navigation and 7 numbered flows (see PROTOTYPE_FLOW_MAP.md).
Trainer (17): `3:1388 Staff sign in · slogin`, `3:1405 Coach Sara · thome`, `3:1446 Assigned Sessions · sessions`, `3:1484 Assigned Sessions · tempty`, `3:1516 Session · denied`, `3:1548 Session Details · session`, `3:1592 Member Information · minfo`, `3:1628 My Availability · avail`, `3:1677 Availability Calendar · cal`, `3:1727 Add Availability · addav`, `3:1769 Add Availability · badtime`, `3:1806 Edit Availability · editav`, `3:1848 Edit Availability · avconflict`, `3:1885 Availability · avsaved`, `3:1917 My Profile · tprofile`, `3:1965 Profile Settings · tset`, `3:2004 Gym Hours · thours`, `3:2040 tlogout · tlogout`.
Admin (40): `3:2051 Dashboard · ahome`, `3:2114 Members · members`, `3:2170 Member Details · member`, `3:2213 Add Member · addm`, `3:2257 Edit Member · editm`, `3:2297 Members · msaved`, `3:2329 deact · deact`, `3:2339 Trainers · atrainers`, `3:2385 Trainer Details · atrainer`, `3:2428 Add Trainer · addt`, `3:2480 Edit Trainer · editt`, `3:2520 Trainers · tsaved`, `3:2552 tdeact · tdeact`, `3:2562 More · more`, `3:2630 Membership Plans · aplans`, `3:2682 Add Plan · addp`, `3:2732 Add Plan · badplan`, `3:2775 Edit Plan · editp`, `3:2821 pdeact · pdeact`, `3:2831 Plans · psaved`, `3:2863 Subscriptions · asubs`, `3:2935 Subscription Details · asub`, `3:2977 Payments · payments`, `3:3028 Pending Payments · apending`, `3:3064 Payment Details · apay`, `3:3110 Payment Details · paid`, `3:3152 cpaid · cpaid`, `3:3161 cfail · cfail`, `3:3171 Payment · paying`, `3:3203 Payment · paidok`, `3:3235 Payment · failed`, `3:3267 Payment · payerr`, `3:3299 Gym Schedule · schedule`, `3:3351 Edit Hours · ehours`, `3:3396 Edit Hours · badhours`, `3:3433 Schedule Exception · closure`, `3:3474 Gym Schedule · hsaved`, `3:3506 Admin Profile · aprofile`, `3:3538 alogout · alogout`.

## Components & design system (inspected)
- Components observed in Design System frame (`1:32`): `Button` (variants: Type=Primary/Secondary/Danger/Disabled), `Input` (State=Default/Error), `Status Badge` (Status=Active/Pending/Expired/Inactive/Paid/Failed), `Bottom Nav` (Role=Member/Trainer/Admin), `App Bar`, `List Card`, `Stat Card`, `Highlight Card`, `Search Bar`, `Chip` (State=Selected/Default), `Feedback State` (Type=Empty/Loading/Success/Error), `Dialog`.
- Design variables/tokens retrieved via `get_variable_defs` on node `1:32` (see DESIGN_TOKENS.md for full list). Key values: primary `#234334`, primary-dark `#14271f`, lime accent `#c8f169`, bg `#f5f7f3`, surface `#ffffff`, text `#17211d`, secondary text `#748078`, border `#e4eae3`, success/warning/error `#36a66b/#e5a43b/#d9534f`, radii md/lg/pill = 12/16/999, spacing 4/8/16/24/32, Inter typography (Display/H1/H2/Body/Label/Button).
- Local paint/text/effect styles: NOT fully enumerated (rate limit prevented use_figma extraction). Variable defs were retrieved.

## Prototype / interactions inspection
- **Node-level prototype reactions (Figma `reactions`): NOT RETRIEVED.** A `use_figma` read-only extraction that would have enumerated per-node reactions was attempted but the first large payload exceeded the 64KB return limit (not committed) and subsequent calls were blocked by the Figma MCP Starter plan tool-call rate limit. Therefore, exact connection IDs/triggers/transitions could not be programmatically enumerated.
- **Flow intent evidence (available):** The design includes a dedicated documentation frame `1:195` "06 — User Flows & Navigation" (page `1:3`) which explicitly lists navigation per role and 7 flows (Registration, Subscription, Booking, Availability, Sessions, Payment, Management, Gym Schedule). This was fully read via metadata. It is treated as design-intent documentation, not as executable prototype wiring proof.
- Prototype connections inspected count (programmatic): **0 (blocked by rate limit / return-size limit; see Limits).**
- Flow steps documented in-file: 7 flows + 3 role nav bars (fully captured).

## Limits / inaccessible or partially accessible content
1. **Figma MCP rate limit (Starter plan):** After initial successful calls (whoami, create_session, get_metadata x4, get_variable_defs x1, use_figma x1), further `use_figma`/component-detail calls returned: "You've reached the Figma MCP tool call limit on the Starter plan". This blocked: per-node reaction extraction, full component property/variant deep dive, local style enumeration, and `get_design_context`/screenshots for individual screens.
2. **Large-return limit:** One `use_figma` attempt to return full frame+reaction JSON exceeded 64KB (362KB) and was not committed (safe to retry, but rate limit then hit).
3. **No screenshots/assets exported:** `get_screenshot` / asset export not performed due to rate limit and to avoid unnecessary calls; also no export permission confirmed beyond read.
4. **Per-node text/style details for every screen:** Only top-level frame metadata + sampled visible text/instance names from metadata were available (metadata includes child text/instance summaries but was large/truncated in the tool output capture; the p3 payload was partially cut in the saved tool output). Screen-level details below are therefore based on: frame names/IDs (complete), metadata-visible structure where captured, flow doc frame (complete), and SRS mapping. No invented pixel/style values.
5. **Branch/other files:** Only the provided file key was inspected.

## Design system findings (summary)
- Clear mobile-first design system (390x844 frames, consistent App Bar/Bottom Nav/cards/inputs/dialogs/feedback states).
- Token-driven palette (green/dark-green/lime) and Inter type scale present as Figma variables.
- Components cover the main UI patterns needed by SRS (forms, lists, badges, dialogs, feedback states, role nav).
- Status badges include Active/Pending/Expired/Inactive/Paid/Failed — aligns with SRS subscription/payment states (but "Inactive" badge exists while subscription uses Pending/Active/Failed/Expired; see gaps).
- No evidence of real payment-gateway UI; payments are shown as records/status (aligns with SRS).

## Implementation-readiness assessment
**Ready for implementation planning with documented gaps; NOT fully "pixel-perfect verified" due to prototype-reaction/rate-limit constraints.**

Can proceed (with caution): information architecture, route map, data model, backend/RLS/RPC rules, role-based feature scope, and screen skeletons based on the complete frame inventory + SRS.
Must resolve/confirm before/ during implementation: prototype wiring (no node-level reactions extracted), BR-007 booking-without-active-subscription behavior (Figma shows a "noactive" booking screen but SRS marks BR-007 as TBD), failed-payment -> subscription transition, date/currency/timezone, and a few Figma/SRS mismatches listed in SRS_FIGMA_GAP_ANALYSIS.md.
