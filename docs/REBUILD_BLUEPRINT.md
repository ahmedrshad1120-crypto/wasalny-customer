# Wasalny rebuild blueprint

## Safety rules
- This rebuild starts on `rebuild/foundation`; never overwrite `main` during the rebuild.
- Preserve the existing Supabase production project and all user/business data.
- Never place a Supabase service-role/secret key in Flutter or browser code.
- Do not claim DNS is fixed by retries. Validate the real endpoint from multiple networks and devices.
- Database changes must be reviewed, migrated, and verified before production rollout.

## Product decisions
- One Flutter Android app serves both customers and drivers; role is assigned during registration and enforced server-side.
- Admin dashboard remains a separate private Next.js/Vercel project.
- Wasalny commission: 10% per completed eligible trip.
- Minimum tuk-tuk city fare: EGP 15.
- City fare uses the admin-configured per-kilometre tariff.
- Outside-city driver-set pricing remains a pending product rule: customer acceptance and commission basis must be specified before implementing settlement.

## Target architecture
- `lib/core`: configuration, theme, errors, networking.
- `lib/features/auth`: sign-in, sign-up, session and role routing.
- `lib/features/customer`: request and track trips, history, wallet.
- `lib/features/driver`: approval, availability, offers, trip lifecycle, location.
- `lib/features/trips`: shared trip domain and state transitions.
- `lib/features/wallet`: ledger and commission views.
- `lib/data`: Supabase repositories and DTOs.
- `lib/routing`: authenticated role-aware navigation.

## Delivery phases
1. Foundation and environment validation.
2. Authentication, profile creation and role authorization.
3. Secure database/RLS and server-side trip operations.
4. Customer trip request and driver offer/accept flow.
5. Trip lifecycle, pricing, commission, payments and wallet ledger.
6. Admin dashboard integration.
7. CI APK build, smoke tests and real-device/network verification.

## Acceptance gates
- No production data deletion.
- RLS and role authorization tested for customer, driver and admin.
- Fare and commission computed on trusted server-side logic.
- APK build succeeds from a clean CI run.
- Registration/login tested on Wi-Fi and mobile data; DNS claims require measured tests on multiple carriers.
