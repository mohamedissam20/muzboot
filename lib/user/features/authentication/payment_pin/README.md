# Payment PIN feature

The feature creates a six-digit payment PIN and passes the resulting user data
to the host application's home route. Choosing **Skip** keeps the PIN unset and
does not make a network request.

## Host integration

Register `DioHelper`, then call
`registerPaymentPinFeatureDependencies(serviceLocator: getIt)`. The host router
provides a fresh `PaymentPinCubit` and passes a `UserDataEntity` with a non-empty
user ID to `PaymentPinScreen`. The screen uses the shared authentication design
components and routes successful completion to `Routes.homeScreen`.

Hosts can replace the remote transport with `remoteDataSource`, or replace the
feature repository with `repositoryAbstraction`; a repository override takes
precedence. The public entry point is `feature.dart`.

## Provider and security boundary

The current remote implementation uses the shared `DioHelper` and the existing
Firestore REST document endpoint. The repository writes the PIN to the
`user_pin` field and the feature updates the in-memory `UserDataEntity` after a
successful response. No live service is contacted by the feature tests.

The current client flow stores the payment PIN as a readable Firestore string.
There is no trusted server endpoint in this project to hash, protect, or verify
the PIN. Client-side hashing would not make verification authoritative. Treat
server-side storage and payment verification, with rules that prevent direct
client reads/writes of the credential, as an open security requirement before
using this flow for real payments. The replaceable repository/data-source seam
allows a future trusted server adapter without changing the screen or use case.
