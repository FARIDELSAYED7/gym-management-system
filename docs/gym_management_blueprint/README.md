# Gym & Fitness Club Management System
## Implementation Blueprint — Team 1

**Prepared for:** Software Engineering Project  
**Project:** Gym & Fitness Club Management System  
**SRS baseline:** Version 1.0 — 24 December 2026 (Draft for team review)  
**Implementation target:** Flutter mobile application  
**Backend recommendation:** Supabase Auth + PostgreSQL + Row-Level Security + PostgreSQL RPC / Supabase Edge Functions

### Team

| Name | Student ID |
|---|---:|
| Farid Elsayed Ahmed Gharib | 250101686 |
| Abdelrhman Mahmoud Mohamed Selim | 250100818 |

---

## Blueprint status

<aside>
**Important — Figma audit is pending.** The supplied Figma link is recorded below, but this planning pass could not open the design file directly. The Figma connector has been offered for connection in ChatGPT. Therefore, this package is fully grounded in the available SRS and course deliverables, but its exact screen-by-screen mapping, component measurements, design tokens, prototype links, and error-state inventory are intentionally marked **PENDING FIGMA ACCESS**. Do not treat guessed screen names or styling as verified Figma facts.
</aside>

Figma file: https://www.figma.com/design/YIUfkS7G6mRuC59jtj8goJ

The team previously discussed a large prototype; that prior count is not treated as a verified inventory in this blueprint. Once Figma is connected, complete `FIGMA_TO_FLUTTER_MAPPING.md` and `FIGMA_AUDIT_CHECKLIST.md` using the actual file.

## Reading order

1. `MASTER_IMPLEMENTATION_PLAN.md` — the authoritative execution plan.
2. `SYSTEM_ARCHITECTURE.md` — architecture and selected technology.
3. `REQUIREMENTS_TRACEABILITY.md` — all FR-001 through FR-038 mapped to implementation and tests.
4. `DATABASE_IMPLEMENTATION.md` — schema, constraints, indexes, transactions, and migrations.
5. `BUSINESS_LOGIC_SPECIFICATION.md` — exact workflows and state transitions.
6. `SECURITY_SPECIFICATION.md` — authentication, authorization, RLS, and threat mitigations.
7. `FIGMA_TO_FLUTTER_MAPPING.md` and `FIGMA_AUDIT_CHECKLIST.md` — design handoff and UI parity rules.
8. `TESTING_STRATEGY.md` — testing levels and release gates.
9. `IMPLEMENTATION_ROADMAP.md` — phases, dependencies, and acceptance criteria.
10. `ARCHITECTURAL_DECISIONS.md` — decisions and open questions.
11. `OPENCODE_AUTONOMOUS_INSTRUCTIONS.md` — one-run autonomous implementation prompt.

## Non-negotiable scope baseline

The first version serves **one gym** and has exactly three application roles: **Member, Trainer, Admin**. It supports member registration and authentication, membership plans, subscription requests and payment records, trainer discovery, trainer availability, personal-training bookings, trainer assigned-session viewing, administrative management, and gym operating hours.

Out of scope unless the instructor approves a change: multiple branches, payroll, equipment inventory, workout-program prescription, diet planning, biometric access, real payment gateway/card processing, recurring billing, email/SMS/push notifications, attendance tracking, booking cancellation/rescheduling, and trainer session-completion workflows.

## Baseline facts read from the SRS

- 38 functional requirements (FR-001–FR-038).
- 12 business rules (BR-001–BR-012).
- 8 detailed use cases (UC-01–UC-08).
- 9 core relational entities/tables in Appendix D.
- 6 Activity Diagrams and 6 Sequence Diagrams in the SRS analysis appendix.
- 3 roles: Member, Trainer, Admin.
- Offline payment confirmation by an Admin; no real payment gateway in Version 1.0.
- The Flutter client is planned; the original SRS does not mandate a backend/database vendor.

## Source hierarchy

When documents conflict, use this order and record the discrepancy:

1. Instructor/course requirements and explicit instructor decisions.
2. Latest team-approved SRS and its requirement IDs/business rules.
3. Latest approved ERD/class/UML artifacts.
4. Actual Figma screens and prototype flows.
5. This implementation blueprint.

Figma describes presentation and navigation; it does not silently override business rules. A discrepancy must be recorded and resolved, not guessed.
