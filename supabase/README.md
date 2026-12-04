# Supabase Auth REST flow

Authentication stays in Supabase Auth. The Flutter app calls its REST API
through the existing Dio networking layer with the public `apikey`; it does not
use the Supabase SDK or a custom signup Edge Function. Never ship a secret or
service-role key in the app.

## Registration

### Email and password

Send:

```http
POST /auth/v1/signup
apikey: <publishable-key>
Content-Type: application/json
```

```json
{
  "email": "person@example.com",
  "password": "user-entered-password"
}
```

Keep email confirmation enabled. Auth sends the confirmation OTP using the
configured Send Email hook. When the user submits the code, verify it with:

```http
POST /auth/v1/verify
```

```json
{
  "type": "signup",
  "email": "person@example.com",
  "token": "user-entered-code"
}
```

Successful verification returns the Auth session. If the email is already
registered, do not inspect `identities` or return an account-exists message.
Show neutral guidance to check email, sign in, or recover the password instead.

### Passwordless phone registration

Request an OTP with:

```http
POST /auth/v1/otp
apikey: <publishable-key>
Content-Type: application/json
```

```json
{
  "phone": "+15551234567",
  "create_user": true
}
```

After the user enters the code, verify it through `/auth/v1/verify` with
`{"type":"sms","phone":"+15551234567","token":"user-entered-code"}`.

## Sign in and resend

- Email/password sign-in: `POST /auth/v1/token?grant_type=password` with email
  and password.
- Phone OTP sign-in: `POST /auth/v1/otp` with the phone and
  `"create_user": false` so sign-in cannot register a new identity.
- Resend an email signup code: `POST /auth/v1/resend` with
  `{"type":"signup","email":"..."}`.
- Resend a phone code: `POST /auth/v1/resend` with
  `{"type":"sms","phone":"..."}`.

Supabase Auth owns OTP generation, delivery initiation, expiry, verification,
single-use behavior, resend restrictions, and rate limits. The existing
Supabase Send Email and Send SMS hooks remain responsible for delivering Auth's
OTP through EmailJS and YCloud; this repository change does not modify their
hosted configuration.

No app profile is created here. Profile completion and post-auth routing stay
with the app's other layers.
