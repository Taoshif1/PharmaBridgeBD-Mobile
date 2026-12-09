# PharmaBridge BD

PharmaBridge BD is an academic Flutter prototype for a B2B pharmacy supply workflow, developed for the CSE489 Android Development course at East West University.

The current implementation combines Firebase-backed pharmacy registration and Admin review with local sample catalogue, cart, order and delivery demonstrations. It is not a production medicine marketplace.

## Current workflows

### Pharmacy Owner
- Register a pharmacy through a four-step form.
- Submit pharmacy details to the Firestore \`pharmacyApplications\` collection.
- Sign in with the academic demo OTP \`1234\`.
- View the registration status: Pending, Approved or Rejected.
- Receive status changes on the status screen while the same app session remains active.
- Open the Pharmacy Owner dashboard after Admin approval.
- View the registered pharmacy name, owner and address in the account area.

The owner identity is tied to a Firebase Anonymous Authentication UID for this academic prototype. The same app installation/session is required to retrieve the application. The fixed OTP is not real phone verification and must not be used as production authentication.

### Distributor Admin
- Sign in with an Email/Password account created in Firebase Authentication.
- Admin authorization is checked against \`admins/{uid}\` in Firestore, where the document must contain \`role: "admin"\`.
- Review pharmacy applications.
- Filter applications by status and view summary counts.
- Approve or reject pending applications.
- Sign out to return to the sign-in screen.

### Pharmacy Buyer dashboard
- The preset sample mobile number is \`01700000000\`; its OTP is \`1234\`.
- Browse four fictional catalogue entries.
- Search products and adjust cart quantities.
- View sample orders and account details.
- Catalogue, cart totals, order history and due balance remain local demonstration data. Checkout does not submit an order.

### Delivery Agent demonstration
The existing Delivery Agent screens remain in the repository as a local UI demonstration. Their job records and handoff updates are not connected to a live delivery backend.

## Firebase setup

The Flutter project uses Firebase Core, Firebase Authentication and Cloud Firestore.

Enable **Anonymous** and **Email/Password** sign-in providers in Firebase Authentication.

To configure the Distributor Admin:
1. Create an Admin user in Firebase Authentication using Email/Password.
2. Copy that user's Firebase UID.
3. In Firestore, create a document at \`admins/{uid}\`.
4. Add a string field \`role\` with value \`admin\`.

Deploy the rules in \`firestore.rules\`. The included \`firebase.json\` and \`.firebaserc\` point Firebase CLI to the rules file and project. From the project root, authenticate with Firebase CLI and run:

\`\`\`powershell
firebase deploy --only firestore:rules
\`\`\`

The rules allow anonymous owners to create and read only their own application. Admins can read all applications and change a pending application's status. Client writes to the \`admins\` collection are blocked.

## Demo access

| Item | Demo value |
|---|---|
| Sample buyer mobile number | \`01700000000\` |
| Test OTP | \`1234\` |
| Admin login | Use the account created in Firebase Authentication |

No SMS is sent. No real phone verification, payment, inventory, licensing verification, order submission, GPS tracking or delivery notification is implemented.

## Technology

- Flutter / Dart
- Material 3
- Firebase Authentication
- Cloud Firestore
- Navigator and \`setState\`
- Git and GitHub

The project was developed with Flutter 3.47.5 and Dart 3.13.4.

## Project structure

\`\`\`text
lib/
  main.dart
  models/
    pharmacy_application.dart
  screens/
    splash_screen.dart
    sign_in_screen.dart
    pharmacy_registration_screen.dart
    pharmacy_application_status_screen.dart
    buyer_home_screen.dart
    admin_login_screen.dart
    admin_dashboard_screen.dart
    delivery_screens.dart
  services/
    firestore_service.dart
  theme/
    app_theme.dart
firestore.rules
firebase.json
.firebaserc
test/
  widget_test.dart
\`\`\`

## Run and verify

From the project root:

\`\`\`powershell
flutter pub get
flutter analyze
flutter test
flutter run
\`\`\`

Use fictional training data only. Do not submit real pharmacy licence numbers, patient information, private business records or payment details. This prototype has not undergone a production security review.

## Reference

- [PharmaBridge reference project](https://lovable.dev/projects/139b6f7e-f933-4ea6-9749-0a225a519fc2)
- [PharmaBridge BD Mobile repository](https://github.com/Taoshif1/PharmaBridgeBD-Mobile)
