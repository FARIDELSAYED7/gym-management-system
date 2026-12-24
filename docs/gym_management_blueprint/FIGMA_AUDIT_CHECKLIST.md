# Figma Audit Checklist

**Figma link:** https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ  
**Audit status:** Audited 2026-12-24 via Figma MCP (read access confirmed). See `docs/figma_audit/FIGMA_AUDIT.md`.

## Audit result summary
- [x] Figma access verified (`whoami`, `create_session`, `get_metadata`, `get_variable_defs`).
- [x] Enumerated every Figma page (3 pages).
- [x] Enumerated all top-level frames (96 frames total; 94 screen-like 390x844 frames + 1 design-system frame + 1 flow-doc frame).
- [x] Design-system frame inspected (components/tokens present).
- [x] Flow documentation frame inspected (7 flows + 3 role navs).
- [~] Prototype node reactions enumerated — **BLOCKED** by 64KB return limit + Figma MCP Starter rate limit (0 machine-extracted connections).
- [~] Full component/style deep properties — **PARTIAL** (names/variants visible; deep properties/raster assets not fully exported due to rate limit).
- [x] SRS vs Figma gap analysis documented.

## A. File structure

## A. File structure

- [ ] Enumerate every Figma page.
- [ ] Identify the design-system/library page.
- [ ] Identify all Member pages/flows.
- [ ] Identify all Trainer pages/flows.
- [ ] Identify all Admin pages/flows.
- [ ] Identify shared authentication/profile/settings pages.
- [ ] Identify hidden/archived frames and confirm whether they are in scope.

## B. Every screen

- [ ] Record exact page/frame name and node/link ID.
- [ ] Record intended role and entry condition.
- [ ] Record viewport/frame size.
- [ ] Identify every visible control and its expected action.
- [ ] Inspect scroll, overlays, modal, tab, and back behavior.
- [ ] Capture empty/loading/error/disabled/success variations.
- [ ] Record data fields shown and identify source entity/requirement.
- [ ] Map frame to FR/UC or mark as an unresolved scope change.

## C. Prototype links

- [ ] Enumerate every interaction and destination.
- [ ] Check for dead ends and destinations with no return path.
- [ ] Confirm role conditions for protected navigation.
- [ ] Confirm form success and failure paths.
- [ ] Confirm whether controls are real business actions or design/demo controls.
- [ ] Confirm links do not bypass SRS business rules.

## D. Design system

- [ ] Colors and status colors.
- [ ] Typography and font assets.
- [ ] Spacing and responsive rules.
- [ ] Buttons and button variants.
- [ ] Inputs, dropdowns, date/time selection, validation.
- [ ] Cards, tables/lists, chips, badges.
- [ ] Navigation patterns per role.
- [ ] Icons and illustrations.
- [ ] Images/avatars and cropping rules.
- [ ] Dialogs, bottom sheets, snackbars, tooltips.

## E. Business-rule audit

- [ ] One Active/Pending subscription per Member.
- [ ] Pending subscription requires Admin-confirmed Paid payment before activation.
- [ ] Booking eligibility matches BR-007 decision.
- [ ] Availability and gym-hours constraints are visible in booking UI.
- [ ] Same Member/Trainer cannot be double-booked.
- [ ] Trainer sees only own sessions and manages own availability.
- [ ] Admin-only management/payment/schedule actions are role-gated.
- [ ] Historical records are not deleted from normal UI.
- [ ] Demo/test controls are not presented as production functions.

## F. Deliverables

- [ ] `screen_inventory.csv` complete.
- [ ] `design_tokens.json` complete.
- [ ] `prototype_flows.md` complete.
- [ ] `figma_srs_discrepancies.md` complete.
- [ ] `FIGMA_TO_FLUTTER_MAPPING.md` updated with exact screen IDs and Flutter paths.
- [ ] Roadmap updated with screen-by-screen tasks.
- [ ] Figma references/export assets are accessible to the implementation agent.
