# Asset Inventory

## Source
- Figma file: `https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ`
- Inspection date: 2026-12-24
- Method: `get_metadata` for pages `0:1,1:2,1:3`; limited `use_figma` read.

## Observed assets / visual elements

| Asset/element | Evidence | Status | Implementation note |
|---|---|---|---|
| App brand mark / logo glyph `◆` | Splash frame `3:52` contains text glyph `◆` and "GYM & FITNESS CLUB" | Observed (text glyph) | Use Flutter text/icon/widget matching Figma; confirm if real vector/logo asset exists. |
| Avatar/profile images | Not visible in metadata text/instance names | Not observed | Use placeholder avatar component; do not invent photos. |
| Trainer/member photos | Not observed | Not observed | Placeholder initials/avatar. |
| Icons (nav/action) | Bottom nav/App bar/list cards likely use icons, but icon names not extracted | Partially unknown | Use Material/Cupertino icons approximated to Figma during implementation; verify when MCP quota allows or via export. |
| Illustrations/empty-state graphics | Feedback State component exists (`Type=Empty/Loading/Success/Error`) but internal vector details not extracted | Unknown | Implement FeedbackStateView with iconography consistent with Figma on re-inspection. |
| Plan/facility images | Not observed | Not observed | None required by SRS. |

## Export status
- No image/SVG assets were exported in this audit.
- `get_screenshot` / export calls were not run due to Figma MCP Starter plan rate limit reached after initial inspection calls.
- No design exports exist in `docs/figma_audit/` besides this report.

## Required before pixel-perfect implementation
- Export icons/logo/illustrations if present (with permission).
- Capture per-screen reference screenshots at 390x844 for parity checks.
- Confirm font licensing/availability for Inter (or bundle via Google Fonts in Flutter if acceptable).
