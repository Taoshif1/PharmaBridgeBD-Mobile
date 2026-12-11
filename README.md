# PharmaBridge BD

PharmaBridge BD is an academic Flutter medicine e-commerce prototype developed for the CSE489 Android Development course at East West University.

The application follows a single-store model with **two primary roles**:

- **Admin** manages the medicine catalogue, inventory details and customer orders.
- **Buyer** browses medicines, adds products to a cart, checks out and tracks orders.

It is an academic prototype, not a production online pharmacy or payment platform.

## Current application workflows

### Buyer
- Enter an 11-digit demo mobile number and use demo OTP `1234`.
- Browse the medicines published by Admin.
- Search by medicine name, generic name or category.
- Add products to the cart and change quantities.
- Proceed to checkout with a name, mobile number and delivery address.
- Choose Cash on Delivery and place an order in Firestore.
- View order history and the latest order status.
- Sign out and return to the role entry screen.

Buyer sessions use Firebase Anonymous Authentication. The demo OTP is checked locally and is not a real SMS or phone-ownership verification method.

### Admin
- Sign in using a Firebase Authentication Email/Password account.
- Admin authorization is checked against `admins/{uid}`, which must contain the string field `role: "admin"`.
- Add, edit and hide medicines.
- View all medicines, including hidden items.
- Review buyer orders and update order status.
- Manage the delivery lifecycle through order statuses: Placed, Confirmed, Preparing, Out for Delivery, Delivered and Cancelled.

### Medicine catalogue fields
Each medicine record contains:
- Name and generic name
- Category, manufacturer and strength/form
- Price in BDT and available stock
- Description
- Prescription-required flag
- Active/hidden flag

The catalogue uses the Firestore `medicines` collection. Buyer carts are stored in `carts/{buyerUid}` and are cleared in the same transaction that creates an order. Orders are saved in `orders`. Admin confirmation recalculates the final total from current published medicine prices and stores the confirmed medicine names, prices and quantities.

## Firebase setup

The project uses Firebase Core, Firebase Authentication and Cloud Firestore.

Enable these Firebase Authentication providers:
1. **Anonymous** for Buyer sessions.
2. **Email/Password** for Admin accounts.

To configure the Admin:
1. Create an Email/Password user in Firebase Authentication.
2. Copy the user's Firebase UID.
3. Create a Firestore document at `admins/{uid}`.
4. Add a string field named `role` with value `admin`.

The client cannot create or modify Admin documents. Create them through the Firebase Console.

The repository includes `firebase.json`, `.firebaserc` and `firestore.rules`. From the project root, sign in to Firebase CLI and deploy the rules:

```powershell
firebase deploy --only firestore:rules
```

The rules restrict medicine writes and order-status updates to Admin accounts. Buyers can read the catalogue, read/write only their own cart at `carts/{uid}`, and create/read only their own orders. Legacy pharmacy application documents are denied access by the current rules and are retained only as historical data.

## Demo limitations and safety

- The OTP `1234` is a local demo check only. No SMS is sent.
- Prescription handling is currently a demonstration checkbox; actual prescription file upload and pharmacist review are not implemented.
- Checkout re-reads current medicine records in a Firestore transaction to validate active status, current prices and available stock before creating the order. Stock is deducted only when Admin confirms the order, using a second transaction that rechecks availability and updates all affected medicine records and the order status atomically. If there is insufficient stock, confirmation fails without partially deducting inventory. This is still an academic prototype and has not had a production security review.
- Only Cash on Delivery is modelled; no online payment gateway or refund flow is implemented. Production identity verification, licensed pharmacy verification, GPS tracking and live delivery-agent accounts are also out of scope.
- Delivery progress is managed by Admin through the order status field. Existing Delivery Agent source files remain in the repository but are not part of the current two-role navigation.
- Use fictional training data only. Do not enter real patient information, prescriptions, licence numbers or payment details.

This prototype has not undergone a production security, legal or clinical review. It must not be used to dispense medicines or process real orders.

## Technology

- Flutter / Dart
- Material 3
- Firebase Authentication
- Cloud Firestore
- Git and GitHub

The project was developed with Flutter 3.47.5 and Dart 3.13.4.

## Project structure

```text
lib/
  main.dart
  models/
    medicine.dart
    pharmacy_application.dart
  screens/
    splash_screen.dart
    sign_in_screen.dart
    buyer_home_screen.dart
    admin_login_screen.dart
    admin_dashboard_screen.dart
    delivery_screens.dart          # legacy source, not in current navigation
    pharmacy_registration_screen.dart # legacy source, not in current navigation
  services/
    store_service.dart
    firestore_service.dart         # legacy pharmacy application service
  theme/
    app_theme.dart
firestore.rules
firebase.json
.firebaserc
test/
  widget_test.dart
  medicine_model_test.dart
```

## Run and verify

From the project root:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Repository

[PharmaBridge BD Mobile](https://github.com/Taoshif1/PharmaBridgeBD-Mobile)
