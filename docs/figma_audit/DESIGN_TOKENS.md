# Design Tokens (Figma-extracted)

## Source
- Extracted via `tools.figma.get_variable_defs` for file `YIUfkS7G6mRuC59jtj8goJ`, node `1:32` (Design System frame), session `d7c0bc23-03bc-4c31-a510-0e4f81ad2ace`, 2026-12-24.
- Local paint/text/effect styles were NOT fully enumerated due to Figma MCP Starter plan rate limit after initial calls. Variable defs below were returned successfully.

## Colors

| Token | Value | Usage (from name/context) |
|---|---|---|
| `color/primary-dark` | `#14271F` | Dark primary/background accent |
| `color/primary` | `#234334` | Primary brand/action |
| `color/lime` | `#C8F169` | Accent/highlight |
| `color/background` | `#F5F7F3` | App background |
| `color/surface` | `#FFFFFF` | Cards/surfaces |
| `color/text` | `#17211D` | Primary text |
| `color/text-secondary` | `#748078` | Secondary text |
| `color/border` | `#E4EAE3` | Borders/dividers |
| `color/success` | `#36A66B` | Success/paid/active positive |
| `color/warning` | `#E5A43B` | Warning/pending |
| `color/error` | `#D9534F` | Error/failed/danger |

## Typography (Inter)

| Token | Family | Style | Size | Weight | Line height | Letter spacing |
|---|---|---|---:|---:|---:|---:|
| `Display` | Inter | Bold | 32 | 700 | 100% | 0 |
| `H1` | Inter | Bold | 24 | 700 | 100% | 0 |
| `H2` | Inter | Semi Bold | 18 | 600 | 100% | 0 |
| `Body` | Inter | Regular | 14 | 400 | 100% | 0 |
| `Label` | Inter | Medium | 12 | 500 | 100% | 0 |
| `Button` | Inter | Semi Bold | 15 | 600 | 100% | 0 |

Notes:
- Line height 100% in tokens may require implementation adjustment for readability (Flutter default/explicit line height). Confirm against actual rendered Figma text nodes during implementation.
- Only Inter family observed in variables; verify font asset availability/licensing.

## Spacing

| Token | Value |
|---|---:|
| `space/4` | 4 |
| `space/8` | 8 |
| `space/16` | 16 |
| `space/24` | 24 |
| `space/32` | 32 |

## Radius

| Token | Value |
|---|---:|
| `radius/md` | 12 |
| `radius/lg` | 16 |
| `radius/pill` | 999 |

## Shadows / elevation / other tokens
- No shadow/elevation/stroke-width/motion variables were returned by `get_variable_defs` for the inspected node. They may exist as styles or non-variable properties; not extractable after rate limit.

## Gaps / verification needed
- Export full local styles (paint/text/effect) when Figma MCP quota allows.
- Confirm exact line heights, paragraph spacing, and letter spacing on key screens.
- Confirm icon set, stroke widths, and image treatment.
- Confirm button/input heights, paddings, and state colors from component specs (component-level inspection blocked by rate limit).
