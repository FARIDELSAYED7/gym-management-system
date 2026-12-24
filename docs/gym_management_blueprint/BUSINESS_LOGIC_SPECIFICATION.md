# Business Logic Specification

## 1. Shared invariants

1. A user has exactly one role: Member, Trainer, or Admin.
2. Email is unique across all accounts.
3. Public self-registration creates Members only.
4. Only active plans may be selected for new subscriptions.
5. A member can have at most one Active or Pending subscription.
6. A subscription becomes Active only after an authorized Admin marks its associated payment Paid.
7. Subscription activation date and end date are assigned during payment confirmation.
8. A booking requires an Active subscription if BR-007 is confirmed by the instructor/team.
9. A session must be completely contained in a published availability window and within gym operating hours.
10. A trainer and member may not have overlapping booked sessions.
11. Trainers modify only their own availability and see only their assigned sessions.
12. Deactivate historical entities instead of deleting records required by subscriptions, payments, or sessions.
13. Success is displayed only after the backend confirms the operation.

## 2. Status models

### Account

`active ↔ inactive` (Admin-controlled). Inactive users cannot use protected workflows. Avoid hard deletion when history exists.

### Subscription

Proposed V1 states:

- `pending` — created with a pending payment; no start/end date.
- `active` — payment has been confirmed Paid; start/end dates exist.
- `failed` — associated payment failed and the request has been closed (proposed default; confirm this behavior).
- `expired` — activation period has passed; can be computed or materialized by a scheduled/triggered process.

Allowed transitions:

```text
pending ── Admin marks payment Paid ──> active ── end date passes ──> expired
   └────── Admin marks payment Failed ──> failed
```

Do not allow arbitrary client-side status updates.

### Payment

`pending → paid` or `pending → failed`. Final states cannot be confirmed twice or silently changed. Payment state changes require Admin. `paid_at` exists only for Paid.

### Trainer availability

`published ↔ unpublished` (Trainer can modify only own windows). Do not accept an update if it conflicts with an existing booked session.

### Training session

V1 creates `booked` sessions. Cancellation/rescheduling and trainer completion actions are not included in the SRS baseline; do not expose actions for them unless approved.

## 3. Workflow specifications

### UC-01 — Register and sign in

**Actor:** Member for public signup; Member/Trainer/Admin for sign-in.  
**Preconditions:** Member does not already exist; Trainer/Admin account was provisioned by Admin.

**Register flow:**
1. Validate full name, email, phone, and password client-side for immediate feedback.
2. Submit to Supabase Auth signup.
3. Auth trigger creates `public.users` and `member_profiles` with role Member. Ignore any client-supplied role metadata.
4. Enforce normalized unique email and required values server-side.
5. On success, show confirmation and follow the project's auth session policy.

**Sign-in flow:**
1. Submit email/password to Supabase Auth.
2. Retrieve trusted application role and status from `public.users`.
3. Reject inactive accounts without leaking sensitive account-existence details.
4. Route to the correct role dashboard.

**Failures:** duplicate/invalid email, missing fields, bad credentials, inactive account, network timeout. Never claim success when Auth/profile provisioning failed.

### UC-02 — Browse plans

1. Load active membership plans only.
2. Show name, duration, price/currency, description, and facilities.
3. On selection, show complete plan detail.
4. Show Subscribe only when the viewer is an authenticated Member.
5. If a plan is deactivated between display and request, the server rejects the stale request and the UI refreshes the catalogue.

### UC-03 — Request subscription

**Preconditions:** authenticated active Member; plan active; no Active/Pending subscription.

1. Member selects Subscribe.
2. UI may perform a pre-check for user feedback, but RPC is authoritative.
3. `request_subscription` revalidates role, account, plan status, and open-subscription uniqueness.
4. It inserts Pending subscription and Pending payment in one database transaction.
5. It returns subscription/payment IDs, amount/currency, and approved offline payment instructions.
6. UI shows Pending status and tells the member the payment requires Admin confirmation.

**Failure behavior:**
- Existing Active/Pending subscription → reject and display existing status.
- Deactivated plan → reject and reload plan.
- Unique-index race → same friendly eligibility message.
- Any database failure → neither record remains; no partial pair.

### UC-04 — View subscription/payment history

1. Require authenticated Member.
2. Query subscriptions filtered by the current user's own member ID (also protected by RLS).
3. Query payments through those subscriptions.
4. Show current and historical records with plan, state, dates, amount, method, payment state, and paid date when available.
5. Empty result → empty state; network failure → error state, not stale-as-current information.

### UC-05 — Browse trainers and book

1. List active trainers and profile/specialization information.
2. On trainer selection, retrieve only published availability windows that remain eligible for booking.
3. Member selects a date and start/end time.
4. Submit to `create_training_booking`.
5. The backend checks account, approved BR-007 rule, trainer active status, published window containment, gym hours/closures, and overlap constraints.
6. Insert booking transactionally; return confirmed session.
7. Show success only after the server confirms insertion.

**Conflict behavior:** If another request books the same trainer or member window concurrently, PostgreSQL exclusion constraints allow only one to commit. Refresh the availability and show a specific conflict message.

### UC-06 — Trainer availability and assigned sessions

**Availability update:**
1. Trainer opens own availability.
2. Add/edit an interval with `end_at > start_at`.
3. Server derives trainer identity from `auth.uid()`.
4. Check update ownership and conflicts with booked sessions.
5. Save and refresh the schedule.

**Assigned sessions:**
1. Query sessions for the authenticated trainer ID only.
2. Show only the member information required to conduct the session.
3. Do not expose full unrelated member/payment/profile history.

### UC-07 — Admin management

Admin may create, view, update, and deactivate member/trainer records and plans. Before destructive-looking actions, show a confirmation dialog. Deactivate records with historical references; do not cascade-delete them. Validate email uniqueness, plan duration, non-negative price, required specialization, and relationships. Staff Auth account creation uses a trusted Edge Function with Admin authorization. Record actor/time for privileged changes.

### UC-08 — Payment and gym schedule

**Payment:**
1. Admin opens pending-payment queue.
2. Admin reviews member, plan, requested amount, payment method/reference, and linked subscription.
3. Admin chooses Paid or Failed.
4. Backend locks both payment and subscription rows and verifies both are still in a valid pending state.
5. Paid: update payment actor/time and activate subscription with the agreed date calculation.
6. Failed: mark payment failed and apply the confirmed subscription-failure policy.
7. Write audit event in the same transaction.
8. Reject repeated or invalid transitions.

**Gym schedule:**
1. Admin edits a weekday row or date-range exception.
2. Validate opening/closing times and exception dates.
3. A closed day must have `is_closed=true`; no open interval should be inferred.
4. Date-range exceptions override the regular weekday schedule.
5. Before applying changes, prevent a change that would make an already booked session invalid; reject it or require an explicitly approved operational resolution.
6. All authenticated roles may read the published schedule.

## 4. Date and time policy

- Store instants as `timestamptz` (UTC); render in the gym's configured local timezone.
- Store weekly opening/closing values as `time` plus weekday and effective date range.
- Document whether a booking ending exactly at closing time is allowed; recommended: yes, if `end_at <= close_at`.
- Use half-open booking intervals `[start_at, end_at)`; adjacent sessions may touch but not overlap.
- Choose and document an inclusive end-date rule for memberships. Proposed default: `end_date = activation_local_date + duration_days - 1`; membership remains active through that local date and expires after it ends.
- Do not rely on the phone clock for eligibility or activation dates; database/server time and gym timezone are authoritative.

## 5. Open business decisions

| Decision | Recommended default | Why it must be confirmed |
|---|---|---|
| BR-007: active membership required to book? | Yes | The SRS explicitly marks this as an assumption/TBD. |
| Failed payment closes subscription? | Yes: subscription becomes Failed | Prevents a failed request from blocking future subscriptions indefinitely; SRS does not fully specify this transition. |
| Membership end date | Inclusive local calendar date | Must match the instructor's expected duration calculation. |
| Timezone | One configured gym timezone | SRS specifies gym-local display but not an identifier. |
| Currency | Configure once for the gym, likely EGP only if team confirms | SRS leaves currency open. |
| Booking cancellation/rescheduling | Not in V1 | Explicitly listed as TBD/out of scope. |
| Trainer marks session complete? | Not in V1 | Explicitly listed as out of scope/TBD. |
