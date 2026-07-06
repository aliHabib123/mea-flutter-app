# Auth / Session Persistence Fix — Runbook

**Problem:** Users are forced to log in again when they reopen the app after it
has been in the background for a while.

This document explains the root cause, the code changes made in the Flutter app,
the backend `.env` changes, and — most importantly — **the order in which to
deploy them** so nothing breaks.

---

## 1. Root cause

Two independent problems combined:

### a) Inverted JWT lifetimes on the backend
`config/jwt.php` (fed by `.env`):

| Setting            | Value                       | Meaning                                              |
| ------------------ | --------------------------- | ---------------------------------------------------- |
| `JWT_TTL`          | `1051200` min = **730 days** | how long an access token stays valid                 |
| `JWT_REFRESH_TTL`  | *(unset → default 20160)* = **14 days** | window in which an *expired* token can still be refreshed |

In `php-open-source-saver/jwt-auth`, `refresh_ttl` is measured **from the
original login (`iat`)** and does **not** reset on each refresh — it is an
absolute maximum session length.

### b) The app refreshed too aggressively (old behaviour)
The deployed app called `refreshToken()` on **every** startup and resume. Once a
token was older than 14 days (`refresh_ttl`), that refresh failed and the app
logged the user out — even though the token itself was still "valid" for 730
days. A double-refresh race on cold start could also blacklist the token and log
the user out even within the 14 days.

Additionally, the deployed app treats a **locally-expired** token as "logged
out" (it redirects to the landing screen **without attempting a refresh**) on
both cold start and resume.

---

## 2. Flutter code changes (already applied, not yet committed)

### `lib/services/auth/auth_service.dart`
- Added `ensureValidSession()`: keeps a still-valid token as-is, transparently
  refreshes an expired-but-refreshable one, and returns `false` **only** when
  the session genuinely cannot be recovered.

### `lib/screens/auth_check_screen.dart`
- Cold start now calls `ensureValidSession()` instead of `isTokenValid()`, so a
  returning user is only sent to the landing screen when their session truly
  cannot be recovered.

### `lib/services/app_lifecycle_manager.dart`
- Removed the validate/refresh/navigate logic from `_runStartupLogic()` — cold
  start auth is now owned solely by `AuthCheckScreen` (this removes the
  double-refresh race).
- Resume path now uses `ensureValidSession()` and no longer force-logs-out on a
  transient error (e.g. a network blip).

### `lib/services/api/api_service.dart` — global 401 handling
- 401 is now handled in an `onResponse` interceptor (a 401 never reached the old
  `onError` handler because `validateStatus` treats anything `< 500` as
  success).
- On a 401 for an authenticated **user** request it: refreshes once
  (single-flight, so concurrent 401s share one refresh), retries the original
  request, and **only if refresh genuinely fails** clears local auth and
  redirects to the landing screen.
- Safely ignores 401s for vendor mode (different token key), for login/register
  (no token yet), and for the refresh/logout endpoints.

**Verify locally:** `flutter analyze` → no issues. Ideally drive a forced-401 to
confirm refresh-and-retry, then confirm a genuinely dead token logs out cleanly.

---

## 3. Backend `.env` changes

File: `/Users/alihabib/Desktop/mea-backend/.env`

| Key                          | Current                       | Target                | Meaning                          |
| ---------------------------- | ----------------------------- | --------------------- | -------------------------------- |
| `JWT_TTL`                    | `1051200` (730 days)          | `10080` (7 days)      | access token lifetime → rotates  |
| `JWT_REFRESH_TTL`            | *(unset → 20160 / 14 days)*   | `525600` (365 days)   | max "stay logged in" window      |
| `JWT_BLACKLIST_GRACE_PERIOD` | *(0)*                         | `30`                  | cushions the refresh/rotate race |

After **any** `.env` change, run on the server:
```bash
php artisan config:clear
```

---

## 4. Deployment order (IMPORTANT — do not skip)

Lowering `JWT_TTL` while the **old** app is still installed makes the bug
**worse**: new tokens would expire locally in 7 days, and the old app logs users
out on local expiry without refreshing → ~7-day forced logouts instead of
~14-day. So split the rollout:

### Phase 1 — backend only, deploy now (no app release required)
Safe, backward-compatible, and fixes most forced logouts for users on the
**current** app:
```env
JWT_REFRESH_TTL=525600
JWT_BLACKLIST_GRACE_PERIOD=30
# JWT_TTL stays at 1051200 for now
```
Then `php artisan config:clear`.

Why safe: existing tokens are unaffected (their `exp` is baked in), and widening
the refresh window lets the old app's proactive refresh succeed for up to a year
instead of failing at 14 days.

### Phase 2 — ship the new Flutter app
Commit + release the code changes in section 2. Wait for adoption (or enforce a
minimum version via the in-app updater).

### Phase 3 — lower `JWT_TTL`, only after Phase 2 is adopted
```env
JWT_TTL=10080
```
Then `php artisan config:clear`. Safe now because the new app refreshes on local
expiry instead of logging out.

> ⚠️ Because `refresh_ttl` is absolute from the original `iat`, any user whose
> token is already older than the new 365-day window is logged out once. Given
> the old 730-day `JWT_TTL`, a few very old sessions may be affected — they just
> log in again.

---

## 5. Quick checklist

- [ ] Phase 1: set `JWT_REFRESH_TTL=525600` + `JWT_BLACKLIST_GRACE_PERIOD=30`, `php artisan config:clear`
- [ ] Verify forced-logout reports drop for current app users
- [ ] Phase 2: commit Flutter changes on a branch, release the app
- [ ] Confirm new app adoption (or enforce minimum version)
- [ ] Phase 3: set `JWT_TTL=10080`, `php artisan config:clear`
- [ ] Monitor logs for auth/refresh errors after each phase
