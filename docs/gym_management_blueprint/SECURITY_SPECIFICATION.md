# Security Specification

## 1. Security principles

- Authentication is not authorization.
- Role-specific buttons/routes are usability controls, not security controls.
- PostgreSQL RLS and trusted server-side functions enforce access.
- A Member may access only their own personal records.
- A Trainer may manage only their own availability and view only assigned sessions.
- Only Admin may manage other users/plans, confirm/fail payments, or edit gym hours.
- Client-supplied user IDs, role fields, payment states, amount, and ownership fields are untrusted.

## 2. Authentication and account provisioning

- Use Supabase Auth for password handling and token lifecycle.
- Public signup creates Member only.
- Ignore any user-controlled role metadata. Do not accept `role` from a registration form.
- Trainer/Admin Auth accounts are provisioned through a trusted Admin-only Edge Function or controlled bootstrap process.
- The Edge Function validates the caller's JWT and checks Admin role from the trusted database before using the server-only Auth Admin API.
- Use synthetic demo accounts; do not place real user data in the academic environment.

## 3. Authorization model

| Resource / operation | Member | Trainer | Admin |
|---|---|---|---|
| Read own profile | Own only | Own only | All for management |
| Update own basic profile | Own permitted fields only | Own permitted fields only | All permitted fields |
| Read member subscription/payment | Own only | No | All operational records |
| Request subscription | Own account only | No | No member impersonation by default |
| Read active plan catalogue | Yes | Yes if required by UI | Yes |
| Manage plans | No | No | Yes |
| Read trainer directory | Active public profile fields | Own/public fields | All |
| Manage trainer availability | No | Own only | Admin override only if explicitly implemented |
| Read training sessions | Own member bookings | Assigned sessions only | Operationally all |
| Create booking | Own booking | No | No by default |
| Confirm/fail payment | No | No | Yes |
| Update gym schedule | No | No | Yes |
| Read gym schedule | Authenticated roles | Authenticated roles | Yes |

Do not grant broad table access merely because a screen needs a joined summary. Use views/RPCs that expose only the necessary fields.

## 4. Row-Level Security baseline

Enable RLS on every exposed application table. The final policies must be implemented and tested in migrations, not only described here.

- `users`: a user may read their own row; Admin may read/manage all. User cannot update own `role` or `status`.
- `member_profiles`: Member may read own profile; Admin manages all.
- `trainer_profiles`: Trainer may read/update permitted own profile fields; Members may read active directory fields; Admin manages all.
- `membership_plans`: authenticated users may read active plans; Admin manages all.
- `subscriptions`: Member reads own; Admin reads all. Member insert must go through `request_subscription`, not a direct unrestricted insert. Member cannot update status/date/plan/member IDs.
- `payments`: Member reads payments linked to own subscription; Admin reads/updates through trusted workflow only. Member cannot mark Paid/Failed or alter amount.
- `trainer_availability`: Member reads published windows; Trainer manages own; Admin read/manage as specified.
- `training_sessions`: Member reads own; Trainer reads assigned; Admin operational access. Inserts only through booking RPC. No arbitrary member/trainer ID updates from client.
- `gym_schedule`: all authenticated roles read; Admin writes.
- `audit_logs` (if included): Admin-only read; inserts from trusted functions/triggers, not directly from client.

### Helper functions

If creating helper functions such as `current_app_role()` or `is_admin()`, prevent RLS recursion. Use `SECURITY DEFINER` only when justified, fix `search_path`, fully qualify schema names, and restrict execute grants. Review policies against actual Supabase/Postgres semantics.

## 5. Critical operation security

### Subscription request

- Derive `member_id` from `auth.uid()`.
- Read plan price/duration from database, not client payload.
- Enforce active plan and one-open-subscription rule.
- Insert subscription/payment atomically.

### Payment confirmation

- Require Admin from trusted database role.
- Lock payment/subscription rows.
- Derive `recorded_by_user_id` and timestamp server-side.
- Do not trust client-sent status, amount, or actor ID.
- Prevent duplicate finalization.
- Write audit event atomically.

### Booking

- Derive member ID from `auth.uid()`.
- Validate Active subscription server-side if BR-007 confirmed.
- Verify trainer is active and the selected window is published.
- Check the full interval against gym hours and exceptions.
- Enforce trainer/member non-overlap with database constraints, not a client pre-check.

### Staff creation

- Only Admin may call the Edge Function.
- Server-only service-role credential stays in function secrets.
- Never return or log temporary passwords, auth tokens, or service-role keys.
- Use secure invitation/password setup supported by the selected Auth flow.

## 6. Secrets and transport

- HTTPS in deployed environments.
- Flutter may contain only the Supabase project URL and public anon/publishable key.
- The Supabase service-role key must never be included in Flutter, committed to Git, or printed in logs.
- Keep local configuration out of version control; commit `.env.example` with placeholders.
- Rotate secrets if accidentally exposed and document the incident/remediation.

## 7. Validation and privacy

- Validate all user-provided fields again on the server.
- Use typed SQL parameters and Supabase query builders; never concatenate untrusted strings into SQL.
- Store no card number, CVV, authentication password, or sensitive payment credential.
- Limit trainer's member-summary response to the session-relevant information.
- Avoid exposing whether a particular email exists during sign-in errors.
- Avoid writing tokens, passwords, card data, or unnecessary personal data into analytics/audit metadata.

## 8. Threats mapped from the SRS Misuse Case

| Threat | Mitigation |
|---|---|
| Credential guessing/account takeover | Supabase Auth controls, secure password handling, generic error messages, rate limiting/configuration supported by Auth. |
| Unauthorized access to another member's records | RLS ownership checks; negative tests using two Member accounts. |
| Fake/altered payment status | Admin-only RPC; client cannot write payment status; row locks and audit event. |
| Double booking / slot manipulation | Server-side availability validation + Postgres exclusion constraints. |
| Unauthorized plan/schedule changes | Admin-only RLS/RPC and audit trail. |
| Role escalation via manipulated metadata | Public signup hardcodes Member; role stored and controlled server-side. |

## 9. Security verification checklist

- [ ] Member A cannot read/update Member B's profile, subscriptions, payments, or bookings.
- [ ] Trainer A cannot read Trainer B's sessions or update Trainer B's availability.
- [ ] Member/Trainer direct payment-finalization RPC call is denied.
- [ ] Member cannot set their own role to Admin/Trainer.
- [ ] Client cannot insert a subscription with Active status.
- [ ] Client cannot insert/alter a booking by bypassing validation RPC.
- [ ] Inactive account cannot use protected workflows.
- [ ] RLS is enabled on every public table.
- [ ] Service-role key is absent from Flutter source, assets, build artifacts, and Git history.
- [ ] All high-risk administrative operations have actor/time audit evidence.
