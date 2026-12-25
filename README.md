<div align="center">

# 🏋️‍♂️ GYM MANAGEMENT SYSTEM

### *One gym. Three roles. Zero chaos.*

A full-stack Flutter + Supabase application for running a modern fitness club — from member sign-ups and subscriptions to trainer bookings and admin operations.

<p>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" />
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.8+-0175C2?logo=dart&logoColor=white" />
  <img alt="Supabase" src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?logo=supabase&logoColor=white" />
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" />
  <img alt="Architecture" src="https://img.shields.io/badge/Architecture-MVVM%20%2B%20Repository-6C5CE7" />
  <img alt="License" src="https://img.shields.io/badge/Status-Academic%20Project-F39C12" />
</p>

<p>
  <a href="#-the-experience">Experience</a> •
  <a href="#-features-by-role">Features</a> •
  <a href="#-tech-stack">Tech Stack</a> •
  <a href="#-architecture">Architecture</a> •
  <a href="#-getting-started">Getting Started</a> •
  <a href="#-project-structure">Structure</a> •
  <a href="#-documentation">Docs</a>
</p>

</div>

---

## ✨ The Experience

> **Gym Management System** is designed to feel like a real product — not a demo with hardcoded screens.

It brings the core operations of a single fitness club into one mobile app, with **role-aware journeys**, **real database persistence**, and **server-side business rules** that keep bookings, subscriptions, and payments consistent.

<table>
  <tr>
    <td align="center" width="33%">
      <h3>🙋 Member</h3>
      <p>Discover plans, request subscriptions, book trainers, and track your fitness journey.</p>
    </td>
    <td align="center" width="33%">
      <h3>🧑‍🏫 Trainer</h3>
      <p>Publish availability, view assigned sessions, and stay on top of your schedule.</p>
    </td>
    <td align="center" width="33%">
      <h3>🛡️ Admin</h3>
      <p>Manage members, trainers, plans, payments, subscriptions, and gym hours.</p>
    </td>
  </tr>
</table>

---

## 🎯 Features by Role

### 🙋 Member
- Create an account and sign in securely
- Browse membership plans and view plan details
- Request a subscription and track its status
- View subscription & payment history
- Explore trainers and their availability
- Book a personal training session
- View upcoming/booked sessions
- Check gym operating hours and manage profile

### 🧑‍🏫 Trainer
- Sign in to an admin-provisioned account
- Manage personal availability slots
- View assigned training sessions
- See member session details at a glance
- View gym schedule and profile

### 🛡️ Admin
- Manage members and trainer accounts
- Create and manage membership plans
- Review subscription requests
- Confirm or fail offline payments
- Manage gym operating schedule
- Access operational records from a central dashboard

---

## 🧠 What Makes It Solid

This isn't just UI — the system is built around real software-engineering constraints:

- **🔐 Server-side authorization** with PostgreSQL Row-Level Security (RLS)
- **⚛️ Atomic workflows** for critical operations (subscriptions, payments, bookings)
- **📅 Conflict-safe booking** with availability, gym-hours, and overlap checks
- **🧾 Traceable requirements** mapped from SRS (FR-001 → FR-038)
- **🧩 Feature-first architecture** for clean scaling and maintainability
- **📱 Polished mobile UX** with loading, empty, error, and success states

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| **Mobile App** | Flutter (Material 3) |
| **Language** | Dart |
| **State Management** | Provider + ChangeNotifier (MVVM) |
| **Routing** | go_router (role-aware redirects) |
| **Backend** | Supabase |
| **Database** | PostgreSQL |
| **Auth** | Supabase Auth |
| **Authorization** | Row-Level Security (RLS) + SQL/RPC functions |
| **Config** | flutter_dotenv |
| **Utilities** | intl, uuid, equatable |

---

## 🏗 Architecture

The app follows a **Feature-First + MVVM + Repository** approach.

```mermaid
flowchart LR
    A[Screen / Widget] --> B[ViewModel]
    B --> C[Repository Interface]
    C --> D[Repository Implementation]
    D --> E[Supabase Client / RPC]
    E --> F[(PostgreSQL + RLS)]
```

### Why this shape?
- **Screens** stay focused on UI.
- **ViewModels** handle state and user actions.
- **Repositories** isolate data access.
- **PostgreSQL/RPC/RLS** enforce the rules that actually matter.

> Flutter validates for UX. The database validates for truth.

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (compatible with Dart `^3.8.1`)
- A [Supabase](https://supabase.com/) project
- Android emulator/device (or another Flutter-supported target)

### 1) Clone the repository

```bash
git clone <your-repo-url>
cd gym-management-system
```

### 2) Configure environment variables

Create the app env file from the example:

```bash
cp gym_app/.env.example gym_app/.env
```

Update `gym_app/.env` with your Supabase credentials:

```env
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
APP_ENV=development
GYM_TIMEZONE=Africa/Cairo
GYM_CURRENCY=EGP
```

### 3) Set up the database

Run the SQL migrations in your Supabase project (SQL Editor or CLI), in order:

1. `supabase/migrations/202612240001_init.sql`
2. `supabase/migrations/202612240002_rls_and_rpcs.sql`

Optional: load demo seed data from `supabase/seed/seed.sql` (see notes inside the file).

### 4) Install dependencies & run

```bash
cd gym_app
flutter pub get
flutter run
```

> **Note:** If you change `.env`, do a full app restart (hot restart does not reload dotenv).

---

## 📁 Project Structure

```text
gym-management-system/
├── gym_app/                         # Flutter application
│   ├── lib/
│   │   ├── core/                    # App config, router, services, theme
│   │   ├── features/                # Feature-first modules (MVVM)
│   │   │   ├── auth/
│   │   │   ├── member/
│   │   │   ├── trainer/
│   │   │   ├── admin/
│   │   │   ├── membership/
│   │   │   ├── booking/
│   │   │   ├── schedule/
│   │   │   └── profile/
│   │   ├── shared/                  # Shared widgets/models/utilities
│   │   └── main.dart                # App entry point
│   ├── test/                        # Flutter tests
│   ├── .env.example                 # Environment template
│   └── pubspec.yaml
├── supabase/
│   ├── migrations/                  # Database schema, RLS, RPCs
│   └── seed/                        # Demo seed data
├── docs/                            # SRS, blueprint, Figma audit, architecture docs
├── deliverables/                    # Course deliverables & presentation materials
└── README.md
```

---

## 🔄 Core Flows

```mermaid
flowchart TD
    U[User] --> L[Login / Register]
    L --> R{Role}
    R -->|Member| M[Browse Plans]
    M --> S[Request Subscription]
    S --> P[Pending Payment Record]
    P --> A[Admin Confirms / Fails Payment]
    A -->|Confirmed| AC[Subscription Active]
    AC --> B[Book Trainer Session]
    B --> C[Availability + Gym Hours + Conflict Checks]
    C --> OK[Session Booked]
```

---

## 📚 Documentation

The `docs/` directory contains the project's engineering backbone:

- **`docs/gym_management_blueprint/`** — master implementation plan, architecture, DB/security specs, testing strategy, roadmap, and traceability
- **`docs/figma_audit/`** — design audit, component/screen inventory, tokens, and gap analysis
- **`docs/requirements/`** — SRS and requirement artifacts
- **`docs/figma/figma.md`** — Figma source reference

> For implementation decisions and scope boundaries, the blueprint is the source of truth.

---

## 🧪 Quality Gates

- Schema & migration correctness
- Role-based access control (RLS) enforcement
- Subscription/payment workflow integrity
- Booking conflict safety under concurrency
- UI completeness across Member / Trainer / Admin
- Static analysis and automated tests

---

## 👥 Team

| Name | Student ID |
|---|---:|
| Farid Elsayed Ahmed Gharib | 250101686 |
| Abdelrhman Mahmoud Mohamed Selim | 250100818 |

---

## 📌 Project Scope (Version 1.0)

**In scope:** one gym, 3 roles, auth, membership plans, subscription requests, offline payment confirmation, trainer discovery/availability/booking, admin management, gym operating hours.

**Out of scope:** multi-branch support, real payment gateway, recurring billing, notifications, payroll, inventory, workout/diet plans, biometric access, attendance tracking, booking cancellation/rescheduling.

---

<div align="center">

**Built with discipline, not just screens.**  
*Flutter on the front. PostgreSQL truth underneath.*

</div>
