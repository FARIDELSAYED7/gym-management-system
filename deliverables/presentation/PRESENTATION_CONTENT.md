# Presentation Content

## Slide 01
GYM MANAGEMENT.
REIMAGINED.

One Platform. Three Experiences. Complete Control.

Gym & Fitness Club Management System
Software Engineering Project  •  Team 1

MEMBER

TRAINER

ADMIN


## Slide 02
A GYM IS MORE THAN MEMBERSHIPS.

Fitness operations require coordination between people, payments, schedules and operations.

01  Membership Complexity
Subscription and payment tracking

02  Scheduling Conflicts
Availability and overlapping sessions

03  Fragmented Operations
Responsibilities need coordination

04  Access & Control
Sensitive data for authorized users only

DISCONNECTED
GYM
OPERATIONS

The challenge is not just managing data. It is keeping every operation connected and consistent.


## Slide 03
ONE PLATFORM. THREE EXPERIENCES.

Specified product capabilities; not a claim of completed implementation.

MEMBER

Personal membership
Subscription tracking
Session discovery
Booking
Personal records

TRAINER

Availability management
Assigned sessions
Training-related responsibilities

ADMIN

Member & trainer management
Subscription oversight
Payment confirmation
Gym operations
Booking oversight

Different responsibilities. Connected workflows. One management system.


## Slide 04
DESIGNED AROUND REAL USER JOURNEYS.

Illustrative journeys; not verified prototype interactions.

MEMBER

Access account

Explore membership

View sessions

Request booking

Track information

TRAINER

Access account

Manage availability

View assigned sessions

Manage permitted session info

ADMIN

Access dashboard

Manage users

Review payments

Confirm payment

Oversee operations


## Slide 05
EVERY CORE OPERATION. IN ONE PLACE.

Illustrative UI Concept

Admin overview

Members
Manage  →

Trainers
Manage  →

Payments
Manage  →

Bookings
Manage  →

Payment awaiting Admin review

Membership
Subscription tracking • Status • Historical records

Training
Trainer availability • Assigned sessions • Booking

Administration
Members • Trainers • Payment confirmation • Oversight

Governance
Role-based access • Business rules • Protected records


## Slide 06
ENGINEERED IN LAYERS. CONNECTED BY DESIGN.

PROPOSED system architecture

Presentation • Flutter, Dart, Material 3, go_router

Displays UI and handles interaction

ViewModels • Provider / ChangeNotifier

Coordinates actions and screen state

Data • Repositories + Supabase Client

Encapsulates reading and writing data

Backend • Supabase Auth, PostgreSQL, RLS, RPC / Edge Functions

Identity, storage, authorization, controlled operations

Feature-First

MVVM

Separation of concerns

Backend authorization


## Slide 07
STRUCTURED DATA. CONNECTED OPERATIONS.

CONCEPTUAL DATA MODEL — ILLUSTRATIVE  |  SRS: 9 core tables; names, schema and cardinalities not supplied.

User identity & roles

Members

Trainers

Subscriptions

Bookings

Training sessions

Trainer availability

Payments

Gym hours & closures

Referential integrity keeps relationships consistent.
Payment & subscription history is preserved.
Access is controlled.


## Slide 08
BEHIND EVERY ACTION. A SET OF RULES.

SUBSCRIPTION & PAYMENT

Member initiates payment

Payment recorded

Admin reviews

Admin confirms Paid

Subscription Active

Only one Active or Pending subscription per member. Only Admin confirms payments. History is preserved.
Failed (proposed): attempt = Failed, subscription stays Pending, member may retry.

BOOKING VALIDATION

Session request

Eligibility*

Trainer availability

Gym hours

No overlap

Accept / Reject

* Active membership before booking: proposed, pending confirmation.
Also to confirm: Africa/Cairo timezone, inclusive end date, EGP (configurable), profile editing, closure date ranges.


## Slide 09
WHAT HAPPENS WHEN TWO USERS BOOK THE SAME SLOT?

Proposed approach; not yet claimed as implemented or tested.

Request A

A checks slot

A sees “available”

A tries to book

Request B

B checks slot

B sees “available”

B tries to book

ONE SLOT
Risk: double booking

Backend validation

Recheck availability

Database transaction

Database constraint

Conflict-safe result

Frontend validation improves experience. Backend enforcement protects data integrity.


## Slide 10
ACCESS IS A RULE. NOT JUST A BUTTON.

Security design requirements and proposed principles.

Data / operation | Member | Trainer | Admin

Own records & subscription | ✓ | — | Oversight

Own bookings | ✓ | — | Oversight

Own availability | — | ✓ | Oversight

Assigned sessions | — | ✓ | Oversight

Confirm payment | ✕ | ✕ | ✓

Manage members & trainers | ✕ | ✕ | ✓

Authentication
Who are you?

Authorization
What may you do?

RLS
Which rows?

Protect sensitive operations on the backend. Never put the service-role key in the Flutter client.


## Slide 11
A CONSISTENT EXPERIENCE. ACROSS THREE ROLES.

Illustrative UI Concepts, not Figma screenshots. Individual prototype connections are not fully machine-verified.

Member

My membership
Pending

Explore sessions

Home • List • Profile

Trainer

My availability

Assigned sessions

Home • List • Profile

Admin

Payment review

Confirm payment

Home • List • Profile

#234334

#14271F

#C8F169

#F5F7F3

#FFFFFF

#17211D

#748078

Inter  •  Spacing 4 / 8 / 16 / 24 / 32
Buttons, inputs, status badges, navigation and app bars, cards, search, chips, dialogs, feedback states

94 mobile screens • 96 top-level frames
7 user flows • 3 role navigation bars


## Slide 12
MORE THAN A UI. AN ENGINEERING PROCESS.

Testing categories are planned; no completion or coverage is claimed.

38

Functional
Requirements

12

Business
Rules

8

Detailed
Use Cases

6

Activity
Diagrams

6

Sequence
Diagrams

9

Core DB
Tables

Requirements

Analysis

Design

Architecture

Database modeling

Implementation

Testing

Traceability

Maintainability
& separation

Data integrity
& authorization

Planned: unit, widget, integration, security tests


## Slide 13
ONE GYM. ONE SYSTEM.
THREE CONNECTED EXPERIENCES.

Built to bring membership, training, payments, and operations into one structured management experience.

TEAM 1

Farid Elsayed Ahmed Gharib
250101686

Abdelrhman Mahmoud Mohamed Selim
250100818

THANK YOU.

