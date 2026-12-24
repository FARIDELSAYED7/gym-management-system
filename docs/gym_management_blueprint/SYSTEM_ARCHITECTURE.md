# System Architecture

## 1. Logical architecture

```mermaid
flowchart TD
    A[Flutter Mobile App]
    A --> P[Presentation: Screens + Widgets]
    P --> V[ViewModels: Provider / ChangeNotifier]
    V --> D[Domain: Entities + Repository Contracts]
    D --> R[Data Repositories]
    R --> S[Supabase Flutter SDK]
    S --> AU[Supabase Auth]
    S --> PG[(PostgreSQL + RLS)]
    R --> RPC[PostgreSQL RPC Functions]
    RPC --> PG
    EF[Supabase Edge Functions] --> AU
    EF --> PG
```

The mobile client handles presentation and user interaction. Supabase Auth handles identity. PostgreSQL stores system-of-record data. RLS protects rows. RPC functions own critical multi-row workflows. Edge Functions are reserved for server-only operations such as creating Trainer/Admin auth accounts with the Auth Admin API.

## 2. Flutter architectural pattern

### Feature-First

Organize by business capability, not by a single app-wide `screens/`, `models/`, and `services/` folder. A feature should be understandable without searching unrelated folders.

### MVVM

- **View:** renders state and forwards user events; contains no business or SQL logic.
- **ViewModel:** owns screen state, calls repositories, exposes loading/data/error flags, and maps failures to user-readable messages.
- **Model/Domain:** represents business entities and repository contracts.

### Repository Pattern

The ViewModel depends on an abstract repository, not Supabase. The repository converts Supabase responses into domain models and isolates persistence details. In tests, replace the repository with a fake/mock.

### Use Cases

Add a Use Case only when an operation has meaningful business orchestration or is shared across multiple screens. Examples: `RequestSubscription`, `ConfirmPayment`, and `CreateTrainingBooking`. Do not create a class for every simple list query unless the project gains a real need.

## 3. Recommended Flutter directory structure

```text
gym_management/
├── AGENTS.md
├── README.md
├── .env.example
├── analysis_options.yaml
├── pubspec.yaml
├── docs/
│   ├── ARCHITECTURE.md
│   ├── DATABASE.md
│   ├── SECURITY.md
│   ├── TESTING.md
│   └── IMPLEMENTATION_PROGRESS.md
├── design/
│   └── figma/
│       ├── README.md
│       ├── design_tokens.json
│       ├── screen_inventory.csv
│       └── exports/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router.dart
│   │   ├── route_names.dart
│   │   └── providers.dart
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── formatting/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   └── features/
│       ├── auth/
│       ├── dashboard/
│       ├── membership_plans/
│       ├── subscriptions/
│       ├── payments/
│       ├── trainers/
│       ├── bookings/
│       ├── trainer_schedule/
│       ├── administration/
│       ├── gym_schedule/
│       └── profile/
├── test/
│   ├── unit/
│   ├── widget/
│   ├── integration/
│   └── fakes/
└── supabase/
    ├── config.toml
    ├── migrations/
    ├── seed/
    └── functions/
```

Each major feature can use this structure, scaled to actual complexity:

```text
feature_name/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── use_cases/       # only for meaningful workflows
└── presentation/
    ├── screens/
    ├── view_models/
    └── widgets/
```

Do not create empty folders or duplicate the same model in every layer without a reason. Small features can omit a layer if it is genuinely unnecessary, but UI must never query Supabase directly.

## 4. Route model

Use named routes and centralize access rules. Example route groups:

- Public: `/splash`, `/sign-in`, `/register`, `/plans`, `/plans/:planId`.
- Member: `/member/home`, `/member/subscriptions`, `/member/payments`, `/member/trainers`, `/member/trainers/:trainerId`, `/member/bookings`, `/member/gym-hours`, `/member/profile`.
- Trainer: `/trainer/home`, `/trainer/availability`, `/trainer/sessions`, `/trainer/sessions/:sessionId`, `/trainer/gym-hours`, `/trainer/profile`.
- Admin: `/admin/home`, `/admin/members`, `/admin/trainers`, `/admin/plans`, `/admin/subscriptions`, `/admin/payments`, `/admin/gym-hours`.

These are logical routes, not a verified Figma screen inventory. Refine route names and route-to-screen mapping after the Figma audit.

Router guards improve navigation only. RLS and trusted backend authorization remain the actual security boundary.

## 5. State management conventions

- One ViewModel per meaningful screen/flow; do not make a single `AppViewModel` manage the whole application.
- Expose immutable view state where practical.
- Use explicit states: initial/loading/data/empty/error/submitting/success.
- Prevent duplicate submissions while a command is running.
- Do not show success before the server response confirms persistence.
- Dispose controllers/listeners correctly.
- Keep form field errors separate from network/server errors.

## 6. Data-flow rules

1. Widgets call ViewModel methods.
2. ViewModels call repository interfaces.
3. Repositories use the Supabase SDK or a named RPC.
4. Critical workflows call a PostgreSQL function or trusted Edge Function.
5. PostgreSQL constraints/RLS remain authoritative even if Flutter validation exists.
6. Repositories normalize backend errors into typed application failures.
7. UI never receives service-role credentials and never builds raw SQL.

## 7. Environment and configuration

Use separate Supabase projects/environments for development and demonstration where practical. Client configuration may include the Supabase project URL and public anon/publishable key. These are not substitutes for RLS. A service-role key is server-only and must never be included in Flutter assets, `.env` bundled with the app, Dart constants, logs, or Git.

Use `--dart-define` or a controlled build configuration to provide client configuration. Commit `.env.example` with placeholder names only. Never commit actual secrets.

## 8. Error model

Define typed errors such as:

- `ValidationFailure`
- `AuthenticationFailure`
- `AuthorizationFailure`
- `NotFoundFailure`
- `ConflictFailure` (already subscribed, unavailable slot, overlapping session)
- `NetworkFailure`
- `ServerFailure`
- `UnexpectedFailure`

Convert Postgres exclusion/unique-constraint errors into meaningful conflict messages. Never display SQL internals, tokens, or stack traces to users.

## 9. Architectural boundaries

- No business rule exists only in the UI.
- No screen directly imports Supabase client.
- No feature reads another feature's private implementation; use its public repository/entity contract.
- No arbitrary global singleton except app-level configured clients and logging.
- No speculative abstractions, microservices, or event bus for this single-gym academic project.
