# Mobile Onboarding and Verification User Stories

## Scope

This document describes first-time mobile onboarding, verification, and login security behavior implemented for Genbo.

## User Stories

### 1) First-time login entry

- As a new mobile user, I want to see a login screen first so I can sign in if I already have an account.
- As a new mobile user, I want a clear registration link from login so I can create an account without confusion.

### 2) Registration form

- As a user, I want to provide:
  - full name
  - email
  - confirm email
  - phone (Ethiopian format)
  - role selection: `client`, `driver`, `distributor`
  - if `client`, choose `shop` or `individual`
  - terms and conditions acceptance
- As a user, I want to choose confirmation type:
  - `email`
  - `phone`

### 3) Email verification

- As a user choosing email verification, I should receive an email confirmation token.
- Email confirmation token should expire in **15 minutes**.
- I can still log in, but verification endpoint is available and confirmation is tracked.

### 4) Phone verification (OTP)

- As a user choosing phone verification, I should receive a **6-digit OTP**.
- OTP should expire in **3 minutes**.
- I should see a verification screen with:
  - six-digit input
  - countdown timer
  - confirm button
- If OTP is correct, user lands in dashboard.

### 5) Login security

- As the system, after **3 failed login attempts**, I should temporarily block further attempts.
- Block duration: **15 minutes**.

### 6) Profile and account baseline

- As the system, I must track:
  - `is_active` account status
  - confirmation type and verification metadata
  - role and client subtype where relevant

---

## Backend Implementation Notes

### Users table model fields

- `name`
- `email`
- `phone`
- `password`
- `is_active` (boolean)
- `role` (`client` | `driver` | `distributor`)
- `client_type` (`shop` | `individual`, nullable)
- `confirmation_type` (`email` | `phone`)
- `email_verified_at`
- `email_verification_token`
- `email_verification_expires_at`
- `phone_otp`
- `phone_otp_expires_at`
- `phone_verified_at`

### API endpoints

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/verify-email`
- `POST /api/auth/verify-phone`
- `POST /api/auth/resend-confirmation`
- `POST /api/auth/logout`
- `GET /api/auth/me`
- `PUT /api/auth/profile`

### Validation highlights

- Ethiopian phone regex: `^(\+2519\d{8}|09\d{8})$`
- Registration enforces terms acceptance.
- Role and client subtype validation are enforced.

### Login attempt control

- Throttled with RateLimiter per `email + IP`.
- Lock applied after 3 failed attempts.

---

## User Help Guide (Mobile)

### A) Registering a new account

1. Open app, tap **Register here**.
2. Fill full name, email, confirm email, phone.
3. Choose role:
   - Client (then choose Shop/Individual)
   - Driver
   - Distributor
4. Choose confirmation method:
   - Email
   - Phone OTP
5. Accept terms and submit.

### B) If you selected phone verification

1. Enter the 6-digit code received.
2. Confirm before 3-minute timer expires.
3. Tap resend if code expires.
4. On success, continue to dashboard.

### C) If you selected email verification

1. Open your email and get the verification token.
2. Enter token in email verification screen.
3. Confirm before 15-minute timer expires.
4. Tap resend if token expires.

### D) Login issues

- After 3 failed attempts, login is temporarily blocked for 15 minutes.
- Wait for timeout and try again with correct credentials.

---

## Notes for Product/Engineering

- Email and SMS sending currently use placeholder-compatible behavior (email send + OTP logging path) and should be connected to production providers (SMTP/Mail service + SMS gateway) before release.
