# Supabase Auth/Profile Test Matrix

This matrix separates deterministic test evidence from live provider and
physical-device evidence. A passing fake test does not prove that Supabase,
EmailJS, YCloud, or a real device delivered the same outcome.

## Automated deterministic coverage

| ID | Area | Scenarios and expected result | Evidence |
| --- | --- | --- | --- |
| AUT-01 | Email signup | Invalid email and password under 8 characters stop before repository I/O; valid input is normalized and returns an email-signup challenge; the REST response for an existing identity and the typed duplicate failure are checked. | Use-case, repository, and recording REST-adapter tests |
| AUT-02 | Email login | Invalid credentials remain a failure; success loads the signed-in user's profile and persists the session in order; profile failure revokes the unpersisted session; persistence failure is returned. | Use-case and failure-mapping tests |
| AUT-03 | Phone OTP request | Invalid E.164 input stops before I/O; signup and login REST payloads differ correctly; a typed existing-phone response retries once as login; unrelated failures do not retry. | Use-case, repository, and recording REST-adapter tests |
| AUT-04 | OTP verification | Invalid code shape stops before I/O; signup, SMS, and recovery purposes map to their Auth payloads; invalid/expired OTP maps to a typed failure; success loads profile then persists session. | REST-adapter, failure-mapping, and use-case tests |
| AUT-05 | OTP resend | Signup email, phone SMS, and password recovery select the correct REST endpoint and payload. | Recording REST-adapter tests; cooldown and duplicate UI actions remain open |
| AUT-06 | Password recovery | Wrong-purpose challenge, malformed code, short password, and OAuth-only identities are rejected; the temporary session is revoked after an unsupported identity or update failure; success updates password then loads profile and persists session. | Use-case workflow tests |
| AUT-07 | Remembered email | Missing, present, malformed, normalized-save, and remove behavior are checked using mocked SharedPreferences. | Local-source tests; storage write failure and UI continuation remain open |
| AUT-08 | OAuth callback mechanics | PKCE transaction is stored before URI creation and consumed after exchange; mismatched state rejects the callback and prevents exchange. Provider sign-in is not live-tested in this run. | Repository, REST payload, and use-case tests; missing/duplicate callback and browser cancellation remain open |
| AUT-09 | Session lifecycle | Successful refresh rotates token; invalid refresh clears it; temporary network failure retains it; storage read/write/remove and logout remote/local failures are covered. | Session repository tests; secure-storage plugin boundary remains fake-only |
| AUT-10 | Profile lookup | Missing and complete profiles, malformed/duplicate rows, owner mismatch, wrong Home owner, and expired-session mapping are checked. | Recording REST-adapter and repository tests |
| AUT-11 | Profile completion | Empty name and invalid coordinates stop before I/O; photo is optional; unsupported, missing, empty, and oversized photo fails; upload precedes RPC; upload failure prevents RPC; definitive rejection cleans up, timeout does not; malformed and owner-mismatched results fail. | Use-case, temporary-file, REST-adapter, and repository tests |
| AUT-12 | UI and lifecycle | Login/Create account toggle, field behavior, toast outcomes, cooldown display, duplicate taps, navigation, and Cubit disposal. | Not covered by deterministic widget/Cubit tests yet; requires additional coverage and Stage 3 |

## Known deterministic-test gaps

- The suite now exercises `AccountAccessCubit` mode switching, remembered-email loading, and disposal, but does not instantiate the full login/profile widgets. Toast rendering, remember-me failure continuation, duplicate taps, resend countdown, and navigation are still not proven by Stage 2.
- Missing or duplicate OAuth callback query parameters, cancelled browser launch, and secure-storage plugin failures are not covered by focused handler/plugin-boundary tests.
- The service-level matrix includes provider outage, expired real OTP, and all device lifecycle cases; these remain simulated or deferred rather than destructively induced in Supabase.

## Live staging and Android Stage 3

| ID | Flow | Live check | Message budget |
| --- | --- | --- | --- |
| LIVE-01 | Email signup | Receive and enter signup OTP; verify resulting session and profile-required route. | Up to 2 email sends including one resend if needed |
| LIVE-02 | Email duplicate/login | Re-submit a confirmed test email, verify the form switches to Login, then sign in; wrong password stays on Login. | No extra email sends |
| LIVE-03 | Email recovery | Receive recovery OTP, reject one incorrect code without leaving the challenge, then complete with a new password and verify the new password can log in. | Up to 2 email sends |
| LIVE-04 | Phone signup/existing phone | Request OTP for a new test identity, verify profile setup, then request another OTP for the now-existing number and sign in. | Up to 2 SMS sends |
| LIVE-05 | Phone wrong code/resend | Reject an incorrect code; exercise the local cooldown and one resend if the budget allows. | Up to 2 SMS sends |
| LIVE-06 | Profile on device | Complete Home coordinates with and without an optional photo; verify the app reaches the account screen and that data reloads after restart. | No Auth messages |
| LIVE-07 | Device conditions | Background/resume; interrupt connectivity before a request, observe failure, restore the prior connectivity state, then retry. | No extra messages unless explicitly re-authorized |

## Not in this run

- Google and Apple provider credentials and live OAuth are deferred by user
  decision. Fake-only callback tests do not count as provider verification.
- iOS physical-device testing is deferred; Stage 3 evidence will be Android only.
- Rate limits, malformed upstream payloads, storage failures, and uncertain
  network outcomes are tested with fakes. The live project will not be damaged
  deliberately to manufacture these errors.
- Real OTP expiry may exceed the test window. Expiry mapping is covered with a
  deterministic provider response unless the staging project's current expiry
  makes a live expired-code check practical within the approved message cap.

## Execution log

2026-12-04: `flutter test test/supabase_auth_profile` completed successfully with
83 passing tests. `flutter analyze test/supabase_auth_profile` reported no
issues. All external Supabase REST calls in that suite use a recording fake HTTP
adapter; no Auth account, profile, message, secret, or live endpoint was touched.
One physical Android device is detected, and the user-flavor APK built and
launched with the local project configuration. At launch, Android secure storage
logged a decryption failure for a previously stored value; the user observed the
Login / Create account screen. No sign-up was submitted and no message was sent
at the time of the initial entry. The deterministic gaps above remain open.

2026-12-04 live follow-up: The user submitted email signup on the physical Android
device and saw `internal server error`. Supabase Auth logs showed Hook rejection;
the deployed `send-email` function returned HTTP 400 twice, and EmailJS History
showed no corresponding send. Dashboard configuration showed email OTP length 8,
while the function accepted only exactly 6 digits. The function validation was
changed to accept 4–10 digits, matching the current verification screen's input
range, and the updated function was deployed to the authorized Production project.
No email was sent during the failed attempt. The post-fix live signup, email
delivery, OTP verification, session, and profile setup are still pending; perform
one controlled retry before continuing the live matrix. A rate-limit response was
also present after the repeated failed submissions, so avoid additional retries
until the controlled attempt.
