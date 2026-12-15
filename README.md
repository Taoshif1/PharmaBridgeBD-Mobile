# PharmaBridge BD

PharmaBridge BD is a Flutter medicine e-commerce academic prototype developed for the CSE489 Android Development course at East West University.

The app follows a single-store model with two primary roles:

- **Admin** manages the catalogue, stock, orders and delivery progress.
- **Buyer** searches medicines, manages a private cart and places orders.

This is an academic prototype. It is not a production online pharmacy or payment platform.

## Buyer workflow

1. Enter an 11-digit demo mobile number.
2. Enter demo OTP `1234`.
3. Browse medicines published by Admin.
4. Search by medicine name, generic name or category.
5. Add medicines to the Firestore-backed cart and change quantities.
6. Proceed to checkout with name, mobile number and delivery address.
7. Attach a prescription image when a selected medicine requires one.
8. Each order supports up to 20 different medicines. Unavailable saved cart items must be removed before checkout.
9. Place the order using Cash on Delivery.
10. Track order status in My Orders.

Buyer sessions use Firebase Anonymous Authentication. The local demo OTP is checked on-device and is not real SMS or phone-ownership verification. Returning to role selection keeps the current Buyer session, which preserves the cart on the same app installation.

## Admin workflow

1. Sign in using a Firebase Authentication Email/Password account.
2. Admin authorization is checked against `admins/{uid}`, which must contain `role: "admin"`.
3. Add and edit medicines, including catalogue details and an optional product photo.
4. Publish or hide medicines from the Buyer catalogue.
5. Review placed orders and view uploaded prescription images.
6. Confirm orders, move them through preparation and delivery, or cancel them where allowed.

When Admin confirms an order, the app rechecks current prices and available stock in a Firestore transaction, recalculates the order total, and deducts stock atomically. If stock is insufficient, the transaction fails without partial deductions. Cancelling an order before dispatch restores the deducted stock in the same transaction.

## Medicine record

Each medicine stores its name, generic name, category, manufacturer, strength/form, price, available stock, description, prescription-required flag, active/hidden flag and optional product image URL.

Catalogue records are stored in Firestore collection `medicines`. Buyer carts are stored privately in `carts/{buyerUid}`. Orders are stored in `orders`, with a snapshot of the confirmed product names, prices and quantities.

## Firebase setup

The app uses Firebase Authentication, Cloud Firestore and Cloud Storage.

Enable these Authentication providers:
- **Anonymous** for Buyer sessions.
- **Email/Password** for Admin accounts.

Configure the Admin:
1. Create an Email/Password user in Firebase Authentication.
2. Copy the user's Firebase UID.
3. Create a Firestore document at `admins/{uid}`.
4. Add a string field `role` with value `admin`.

The client cannot create or modify Admin documents. Create them using Firebase Console.

Enable Firebase Storage and create the project's default bucket. The Android Firebase configuration points to `pharmabridge-bd.firebasestorage.app`.

The repository includes:
- `firestore.rules` for medicine, cart and order access.
- `storage.rules` for product image and private prescription uploads.
- `firebase.json` and `.firebaserc` for deployment.

From the project root, authenticate with Firebase CLI and deploy:

```powershell
firebase deploy --only firestore:rules,storage
```

Storage rules use Firestore Admin documents to authorize Admin uploads and prescription reads. Firebase CLI may ask to enable the cross-service permission needed for Storage Rules to read Admin roles from Firestore. Approve that integration for these rules to work.

## File upload limits

- Medicine photos: JPG, PNG or WEBP, maximum 5 MB.
- Prescription images: JPG, PNG or WEBP, maximum 5 MB.
- Prescription files are stored under the Buyer UID and read only by that Buyer or an authorized Admin through Storage Security Rules.
- Product photos are readable by signed-in app users.

## Demo and production limitations

- The OTP `1234` is a local demo check only. No SMS is sent. Replace it with Firebase Phone Authentication before production.
- Prescription upload is implemented, but this prototype does not include pharmacist review, prescription validity checks or clinical decision support.
- Only Cash on Delivery is implemented. No online payment gateway, payment reconciliation or refund flow exists.
- Delivery progress is managed by Admin through order statuses. Existing Delivery Agent source files are retained but are not part of the current two-role navigation.
- Production identity verification, licensing verification, GPS tracking and delivery-agent accounts are out of scope.
- Use fictional training data only. Do not upload real patient prescriptions or private medical information to the academic Firebase project.

This project has not had a production security, legal or clinical review. Do not use it to dispense medicines or process real orders.

## Technology

- Flutter and Dart
- Material 3
- Firebase Authentication
- Cloud Firestore
- Firebase Cloud Storage
- image_picker
- GitHub Actions

The project was developed with Flutter 3.47.5 and Dart 3.13.4.

## Run locally

```powershell
git pull origin main
flutter pub get
firebase deploy --only firestore:rules,storage
flutter analyze
flutter test
flutter run
```

## Repository

[PharmaBridge BD Mobile](https://github.com/Taoshif1/PharmaBridgeBD-Mobile)
