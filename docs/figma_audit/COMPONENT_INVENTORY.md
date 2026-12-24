# Component Inventory (Figma)

## Source
- Figma file `YIUfkS7G6mRuC59jtj8goJ`, Design System frame `1:32` on page `0:1`.
- Extracted from `get_metadata` (component/instance names and structure). Deep variant property extraction via `use_figma` was blocked by Starter plan rate limit after initial calls; details below reflect observed metadata.

## Components

| Component (Figma) | Node/Context | Variants observed | Used in | Proposed Flutter widget | Notes |
|---|---|---|---|---|---|
| `Button` | Component set in `1:32` | `Type=Primary`, `Type=Secondary`, `Type=Danger`, `Type=Disabled` (nodes 1:88/90/92/94) | Auth, plans, booking, profile, admin forms/dialogs | `AppButton` (`lib/shared/widgets/app_button.dart`) | Map Disabled to enabled=false; Danger for destructive confirms. |
| `Input` | Component set | `State=Default` (1:97), `State=Error` (1:101) | Login/register/edit/add forms, schedule/plan forms | `AppTextField` (`lib/shared/widgets/app_text_field.dart`) | Support label, hint, error, obscure, controller; validators server-aligned. |
| `Status Badge` | Component set | `Status=Active, Pending, Expired, Inactive, Paid, Failed` | Subscription/payment/session/member/trainer statuses | `StatusBadge` (`lib/shared/widgets/status_badge.dart`) | Covers SRS payment/subscription states; "Inactive" used for accounts/plans. |
| `Bottom Nav` | Component set | `Role=Member,Trainer,Admin` | All role shell screens | `RoleBottomNav` (`lib/shared/widgets/role_bottom_nav.dart`) | Role-specific destinations; active tab state must follow route. |
| `App Bar` | Component | single (3:2) | Most screens | `AppTopBar` (`lib/shared/widgets/app_top_bar.dart`) | Title/back/action slots per screen. |
| `List Card` | Component | single (3:5) | Lists (plans, subs, payments, trainers, sessions, schedules, admin records) | `AppListCard` (`lib/shared/widgets/app_list_card.dart`) | Support leading/title/subtitle/trailing/badge/tap. |
| `Stat Card` | Component | single (3:13) | Admin dashboard stats | `StatCard` (`lib/shared/widgets/stat_card.dart`) | Numeric/value + label. |
| `Highlight Card` | Component | single (3:16) | Home/profile/summary headers | `HighlightCard` (`lib/shared/widgets/highlight_card.dart`) | Prominent summary card. |
| `Search Bar` | Component | single (3:20) | Trainers, admin subscriptions | `AppSearchBar` (`lib/shared/widgets/app_search_bar.dart`) | Debounce + server/local filter per feature. |
| `Chip` | Component set | `State=Selected`, `State=Default` (3:22/24) | Home quick actions, filters, schedule day/exception toggles | `AppChip` (`lib/shared/widgets/app_chip.dart`) | Used as filter/toggle; semantics must be clear. |
| `Feedback State` | Component set | `Type=Empty, Loading, Success, Error` (3:27/31/35/39) | Loading/empty/error/success screens | `FeedbackStateView` (`lib/shared/widgets/feedback_state_view.dart`) | Standardize icon/message/CTA. |
| `Dialog` | Component | single (3:44) | Confirm/logout/deactivate/payment confirm/exists | `AppDialog` (`lib/shared/widgets/app_dialog.dart`) | Confirm/cancel actions; destructive variant. |

## Instance usage evidence (from metadata samples)
- Buttons/Inputs/AppBar/BottomNav/ListCard/FeedbackState/Dialog/Chip/SearchBar/HighlightCard/StatCard appear across the 94 screen frames (see SCREEN_INVENTORY.md; instance names visible in metadata include `Button`, `Input`, `App Bar`, `Bottom Nav`, `List Card`, `Feedback State`, `Dialog`, `Chip`, `Search Bar`, `Highlight Card`, `Stat Card`).

## Missing / not observed components
- No dedicated date/time picker component documented (availability/booking/schedule need date/time selection) — implementation will need Flutter pickers styled to tokens.
- No table component (lists use cards) — acceptable for mobile.
- No pagination/infinite-scroll component visible.
- No toast/snackbar component in design system frame (success screens used instead in many cases); Flutter may still use snackbars for transient errors where appropriate but follow Figma patterns.
- No avatar/image component shown; profile/trainer visuals may be placeholders.

## Implementation rules
- Centralize tokens in `ThemeData`/theme extensions; no hardcoded colors/sizes in screens.
- Use real data states (loading/empty/error/success) per SRS; do not keep static mock content.
- Keep component APIs small; avoid boolean explosion.
