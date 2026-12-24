# Figma-to-Flutter Mapping

<aside>
**Status: AUDITED (MCP read access) — 2026-12-24.** Figma file `YIUfkS7G6mRuC59jtj8goJ` was accessed via Figma MCP (whoami/create_session/get_metadata/get_variable_defs). All 3 pages and 96 top-level frames were enumerated. Detailed audit artifacts are in `docs/figma_audit/` (`FIGMA_AUDIT.md`, `SCREEN_INVENTORY.md`, `PROTOTYPE_FLOW_MAP.md`, `DESIGN_TOKENS.md`, `COMPONENT_INVENTORY.md`, `SRS_FIGMA_GAP_ANALYSIS.md`, `ASSET_INVENTORY.md`). Prototype node reactions were NOT machine-extracted due to 64KB return limit + Starter plan rate limit; flow mapping uses the in-file Flow doc frame + frame inventory.
</aside>

Figma: https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ

## 1. Audit goals

After access is available, inspect the actual design file—not just its cover page or first few screens—and produce:

1. A complete frame/screen inventory with exact Figma page and frame names.
2. Role and access classification for every screen.
3. Prototype flow map for every interactive control/link.
4. Shared component inventory and variants.
5. Design token extraction: colors, typography, spacing, radii, elevation, borders, icons, and image rules.
6. Form validation, confirmation, loading, empty, error, permission-denied, and success states.
7. Screens that are presentation-only, demo-only, or explicitly non-production.
8. A discrepancy register comparing Figma with SRS requirements and business rules.

## 2. Screen inventory template

Populate one row per actual screen/frame. Do not invent frame names.

| Figma page | Exact frame name | Screen ID/link | Role | Purpose | Primary action | Data dependencies | Flutter route | Flutter file | State variants | FR/UC | Audit status |
|---|---|---|---|---|---|---|---|---|---|---|
| PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | Not inspected |

## 3. Initial logical screen groups from SRS (not verified Figma frames)

### Shared

- Splash/loading.
- Sign-in.
- Member registration.
- Role-specific navigation.
- Error and empty states.
- Profile summary.
- Sign-out confirmation.

### Member

- Home/dashboard.
- Membership-plan list and detail.
- Subscription status/detail.
- Payment history.
- Trainer directory and profile.
- Trainer availability.
- Booking form and confirmation.
- Upcoming/past sessions.
- Gym hours read-only.

### Trainer

- Trainer dashboard.
- Profile/specialization view.
- Availability calendar/editor.
- Assigned-session list.
- Session detail with limited member summary.
- Gym hours read-only.

### Admin

- Admin dashboard.
- Member management.
- Trainer management.
- Membership-plan management.
- Subscription list/detail.
- Payment queue/detail.
- Gym operating-hours editor.

These are SRS screen groups, not a statement that all are separate frames in Figma.

## 4. Design tokens to extract

Create `design/figma/design_tokens.json` and implement a matching Flutter `ThemeData`/theme extensions.

- Brand/background/surface/text/border/status colors with exact hex values.
- Font families, weights, sizes, line heights, and letter spacing.
- Spacing scale and content padding.
- Border-radius scale, border widths, shadows/elevation.
- Button sizes, variants, states, and icon placement.
- Input heights, label/helper/error treatments, focus/disabled states.
- Card/list row variants.
- Navigation bar/drawer/tab styles.
- Modal, bottom-sheet, dialog, snackbar/toast patterns.
- Image ratios, placeholder rules, avatar sizes.
- Breakpoints and safe-area behavior if represented.

Do not approximate a token when the exact value is available. Do not hardcode values repeatedly across screens; centralize them.

## 5. Component mapping

| Figma component/variant | Flutter component | Shared file | Notes |
|---|---|---|---|
| PENDING | PENDING | PENDING | Use actual component and variant names after audit. |

Prefer reusable widgets for genuinely repeated visual patterns. Do not over-generalize unrelated designs into one widget with many booleans.

## 6. Prototype flow mapping

| Source frame/control | Action | Destination frame | Auth/role condition | Backend action | Error/alternate path | Implemented route |
|---|---|---|---|---|---|---|
| PENDING | PENDING | PENDING | PENDING | PENDING | PENDING | PENDING |

For each route, determine whether the transition is a page navigation, modal, bottom sheet, tab change, overlay, or state change. Preserve back behavior and deep-link behavior where relevant.

## 7. Figma-versus-SRS discrepancy rules

Record each discrepancy using:

| ID | Figma location | SRS FR/BR/UC | Difference | Risk | Decision owner | Decision | Required changes |
|---|---|---|---|---|---|---|---|
| FIG-OPEN-01 | Not inspected | TBD-01 / BR-007 | Pending actual inspection | Unknown | Team/instructor | Open | Do not guess |

Important baseline checks:

- If Figma lets a Member subscribe while another Active/Pending subscription exists, keep the SRS rule and surface the rejection; do not copy an invalid interaction.
- If Figma has a booking flow without active membership, confirm BR-007 before changing behavior.
- If Figma has booking cancellation, payment gateway, attendance, or workout/diet features, mark them scope changes unless explicitly approved.
- If Figma has Admin/Trainer public registration, it conflicts with FR-007.
- If Figma has `Gym Hours` read-only pages for Member/Trainer, implement them from FR-038; do not add edit access for them.
- Demo-only buttons that switch roles or force errors are not production business operations.

## 8. Flutter parity acceptance

A screen passes visual parity only after side-by-side comparison at the same viewport size and state:

- correct layout hierarchy, dimensions, alignment, spacing, and scroll behavior;
- correct color, typography, icon, border, radius, and image treatment;
- same visible content and action order;
- matching interactive behavior and navigation destination;
- matching empty/loading/error/success/disabled states where designed;
- accessible contrast and touch target sizes are not worsened.

## 9. Required outputs after Figma connection

- Completed screen inventory CSV.
- Completed component/token mapping.
- Prototype flow map.
- Figma/SRS discrepancy register with resolved decisions.
- Updated Flutter route/file mapping.
- Exported visual references/assets in `design/figma/exports/` if the team has permission and the coding agent can access them.
- A screen-by-screen implementation checklist in `IMPLEMENTATION_ROADMAP.md`.
