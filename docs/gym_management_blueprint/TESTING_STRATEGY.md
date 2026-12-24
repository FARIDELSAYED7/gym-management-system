# Testing Strategy

## 1. Testing objectives

Prove behavior, authorization, data integrity, concurrency safety, UI state correctness, and Figma parity. A successful build alone does not prove the system works.

## 2. Test layers

### Unit tests

- Date/end-date calculation and gym timezone conversion.
- Form validators and normalization.
- Domain status transitions.
- Availability containment and overlap calculations.
- Repository response/error mapping.
- ViewModel loading/data/empty/error/submitting states.

### Widget tests

- Sign-in/register field validation and submission state.
- Role-specific navigation visibility.
- Plan list/detail loading, empty, and error states.
- Subscription/Pending payment display.
- Payment confirmation controls Admin-only.
- Booking conflict/error state and refreshed availability.
- Trainer own-availability editor and assigned session list.
- Admin CRUD forms and confirmation dialogs.
- Gym schedule closed-day and exception display.

### Repository tests

Use fakes/mocks to verify query parameters, RPC calls, DTO parsing, and mapped errors. No widget should know Supabase query syntax.

### Database/RLS/RPC tests

Use separate authenticated test users for Member A, Member B, Trainer A, Trainer B, and Admin. Test policies by attempting both allowed and forbidden reads/writes through authenticated sessions.

### Integration tests

Run end-to-end workflows against a dedicated test Supabase project or local Supabase environment:

1. Member signup/sign-in.
2. Browse plans and request subscription.
3. Member cannot request a second Active/Pending subscription.
4. Admin confirms payment and Member sees Active subscription.
5. Member sees only own history.
6. Trainer publishes availability.
7. Member books a valid session.
8. Another overlapping booking is rejected.
9. Trainer cannot edit another trainer's window.
10. Admin updates gym hours and all authenticated roles see the result.

## 3. Critical negative and boundary tests

| Area | Test case | Expected result |
|---|---|---|
| Registration | Duplicate normalized email | Rejected server-side. |
| Role | Public signup submits `role=admin` | Stored role is Member; attempt ignored/rejected. |
| Subscription | Existing Active subscription | New request rejected. |
| Subscription | Existing Pending subscription | New request rejected. |
| Subscription | Two simultaneous subscription requests | At most one open subscription persists. |
| Plan | Plan deactivated after user opened its detail | Request rejected and plan refreshed. |
| Payment | Member calls finalize payment | Authorization denied. |
| Payment | Admin finalizes same payment twice | Second attempt rejected; no date/status corruption. |
| Payment | Transaction fails between payment and subscription update | Entire transaction rolls back. |
| Booking | No Active subscription when BR-007 applies | Rejected. |
| Booking | Requested slot partly outside availability | Rejected. |
| Booking | Slot outside gym hours/closure exception | Rejected. |
| Booking | Two members book same trainer time concurrently | Exactly one booking succeeds. |
| Booking | One member books two overlapping trainers concurrently | Exactly one booking succeeds. |
| Trainer | Trainer A queries Trainer B's sessions | No rows / authorization denied. |
| Availability | Trainer removes a window used by a booked session | Update rejected. |
| Admin | Plan with history is deleted | Physical delete blocked; deactivate instead. |
| UI | Network fails during create | No success state; retry-safe error shown. |

## 4. Concurrency tests

The most important concurrency test must use two independent authenticated database sessions started at nearly the same time. A client-side pre-check is not sufficient.

- Same trainer + same interval → one success.
- Same member + overlapping intervals with different trainers → one success.
- Two subscription requests for the same member → one succeeds.
- Payment finalized twice concurrently → one finalization succeeds.

Verify the database constraint/function is the final arbiter.

## 5. Performance checks

Use the SRS targets in the agreed academic test environment:

- Up to 30 concurrent active users.
- 95% of ordinary list/detail reads should finish within 3 seconds, excluding user wait and external-network delays.
- Successful create/update for membership requests, payment records, availability, and bookings should return within 4 seconds under normal conditions.
- Trainer/plan searches should return results within 3 seconds on the demo dataset.

Record test environment, dataset size, concurrency, median, p95, and failures. Do not claim these targets passed without measurement.

## 6. Security tests

Use the exact matrix in `SECURITY_SPECIFICATION.md`. Include cross-user and cross-role direct backend attempts, not just UI checks.

## 7. Visual and accessibility tests

After Figma audit:

- Compare each implemented screen with the matching frame at identical viewport dimensions.
- Compare the normal, loading, empty, error, and disabled states.
- Validate readable text, accessible contrast, focus order, labels, and touch target sizes.
- Check Android small/large screens, keyboard interactions, safe areas, and scrolling.
- Capture screenshots for the final report/demo evidence if allowed.

## 8. Release verification commands

Run and save actual output for:

```bash
flutter pub get
flutter analyze
flutter test
flutter test integration_test
flutter build apk --debug
```

Run database migrations from a clean database and execute the database/RLS/RPC test suite. Add release-build commands only after signing/environment details are configured. If a command cannot run because credentials or a device are unavailable, record it as **NOT RUN**—never report it as passed.

## 9. Test evidence

Create `docs/test-results/` with:

- test command and date;
- environment and app/backend commit;
- passed/failed/skipped counts;
- known defects;
- performance results;
- security/RLS results;
- build artifact location.
