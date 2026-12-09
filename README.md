# PharmaBridge BD — Flutter Mobile Application

PharmaBridge BD is a **B2B pharmacy supply and delivery mobile-app prototype** developed with Flutter for the CSE489 Android Development course at East West University.

The prototype demonstrates how a registered pharmacy could browse a distributor's sample catalogue, prepare a wholesale cart, review order activity, and how a delivery agent could process assigned delivery jobs.

> **Project status: Academic front-end prototype.** The app uses fictional training data and local in-memory state. It is not connected to a production backend and must not be used for real medicine orders, payments, pharmacy verification, or deliveries.

---

## Table of contents

- [Project overview](#project-overview)
- [Implemented features](#implemented-features)
- [Demo access](#demo-access)
- [Screens and navigation](#screens-and-navigation)
- [Technology stack](#technology-stack)
- [Project structure](#project-structure)
- [Design system](#design-system)
- [Getting started](#getting-started)
- [Run the application](#run-the-application)
- [Static analysis and tests](#static-analysis-and-tests)
- [Current limitations](#current-limitations)
- [Planned improvements](#planned-improvements)
- [Reference project](#reference-project)

---

## Project overview

PharmaBridge BD is designed around two mobile user roles:

| Role | Intended purpose | Current prototype |
|---|---|---|
| Pharmacy Buyer | Browse wholesale products, prepare orders, review order records and pharmacy information | Partially demonstrated with local sample data |
| Delivery Agent | View assigned jobs, update delivery progress and record a handoff | Demonstrated with local sample jobs |

A separate distributor administration portal is outside the scope of this Flutter mobile application.

### Main workflow

**Pharmacy Buyer**

`Splash → Sign In → Demo OTP → Buyer Dashboard → Catalogue / Cart / Orders / Account`

New pharmacies can open a multi-step registration form, review their information and view a simulated pending-verification state.

**Delivery Agent**

`Splash → Sign In → Select Delivery Agent → Demo OTP → Assigned Jobs → Job Details → Status Updates → Handoff`

The two role flows share the same demo sign-in screen. Selecting a role only determines which local prototype screen is opened; it is not a real authentication or authorization system.

---

## Implemented features

### 1. App entry and sign-in

- PharmaBridge-branded splash screen.
- Automatic transition from splash to sign-in.
- Role selection for Pharmacy Buyer and Delivery Agent.
- Mobile-number input with basic length validation.
- Fixed test OTP verification.
- No SMS is sent and no user account is created.

### 2. Pharmacy registration

The registration screen contains four stages:

1. **Business information:** pharmacy name, owner or manager, and mobile number.
2. **Licence information:** fictional drug licence and trade licence references.
3. **Shop location:** area and sample shop address, with a map placeholder.
4. **Review application:** review the entered information before submission.

After submission, the app displays a simulated **Verification Pending** screen. There is no document upload, real licence verification, administrator approval, or backend record creation.

### 3. Pharmacy Buyer dashboard

- Demo pharmacy name and account tier.
- Static sample due-balance card.
- Active sample order summary.
- Product-category chips.
- Popular-products section.
- Bottom navigation for Home, Catalogue, Cart, Orders and Account.

### 4. Product catalogue

- Four fictional sample catalogue entries.
- Search by sample product name or description.
- Separate wholesale price and MRP display.
- Add and remove quantity controls.
- No live stock, batch, expiry or manufacturer data is retrieved.

### 5. Cart

- Cart quantities are stored locally while the app is running.
- Estimated total is calculated from sample wholesale prices.
- Quantity can be increased or decreased.
- The checkout button displays a demo-only message. It does not create or submit an order.

### 6. Orders and account

- Fixed sample order history.
- Sample order references and delivery statuses.
- Demo pharmacy profile and sample address.
- Sign-out returns to the sign-in screen.

The order history and due-balance figures are display data. They are not generated from actual orders or a financial ledger.

### 7. Delivery Agent workflow

- Assigned-jobs dashboard with sample job counts.
- Job details include order reference, pharmacy, area, sealed-box count and line-item count.
- Sequential status progression:

  `Assigned → Picked up → In transit → Arrived → Handed over`

- Handoff requires the receiver's name and confirmation that sealed boxes were handed over intact.
- A cash-confirmation checkbox is required for a sample job with a cash-to-collect amount.
- Completed jobs appear in the completed-jobs section.

The handoff action updates local demo state only. It does not collect money, reconcile a ledger, upload delivery evidence or notify a distributor.

---

## Demo access

The sign-in form is prefilled with a sample mobile number for convenience.

| Item | Demo value |
|---|---|
| Sample mobile number | `01700000000` |
| Test OTP | `1234` |
| Pharmacy Buyer role | Select **Pharmacy Buyer** |
| Delivery Agent role | Select **Delivery Agent** |

The OTP is hard-coded for the academic demonstration. Any real authentication, SMS delivery, account lookup, role verification and session management are outside the current implementation.

### Sample records

The app uses fictional training records such as:

- Pharmacy: `Demo Shapla Pharmacy`
- Orders: `PB-DEMO-1042`, `PB-DEMO-1031`, `PB-DEMO-1017`
- Delivery jobs: `J-201`, `J-202`
- Products: `Demo Product A` through `Demo Product D`

These values are not real pharmacies, orders, medicines, prices or delivery assignments.

---

## Screens and navigation

| Screen / area | Source file |
|---|---|
| Application entry point and MaterialApp | `lib/main.dart` |
| Shared theme and colour constants | `lib/theme/app_theme.dart` |
| Splash screen | `lib/screens/splash_screen.dart` |
| Sign-in, role selection and demo OTP | `lib/screens/sign_in_screen.dart` |
| Pharmacy registration and pending status | `lib/screens/pharmacy_registration_screen.dart` |
| Buyer dashboard, catalogue, cart, orders and account | `lib/screens/buyer_home_screen.dart` |
| Delivery jobs, job details, status updates and handoff | `lib/screens/delivery_screens.dart` |
| Widget tests | `test/widget_test.dart` |

The current implementation uses Flutter's built-in Navigator for screen navigation and `setState` for local UI state. No state-management package is installed.

---

## Technology stack

| Technology | Use |
|---|---|
| Flutter | Cross-platform UI framework |
| Dart | Application programming language |
| Material 3 | UI components and theme |
| Android Studio | Development environment and Android emulator |
| Flutter Test | Widget-level automated tests |
| Git and GitHub | Version control and source hosting |

### Dependencies

The app uses Flutter's SDK libraries and the generated project dependencies:

- `flutter`
- `cupertino_icons`
- Development dependencies: `flutter_test` and `flutter_lints`

No external authentication, database, payment, mapping, networking or state-management package is currently required.

---

## Project structure

```text
pharmabridge_mobile/
├── android/                         # Android runner and configuration
├── ios/                             # iOS runner and configuration
├── lib/
│   ├── main.dart                    # Application entry point
│   ├── theme/
│   │   └── app_theme.dart           # Shared colours and Material theme
│   └── screens/
│       ├── splash_screen.dart
│       ├── sign_in_screen.dart
│       ├── pharmacy_registration_screen.dart
│       ├── buyer_home_screen.dart
│       └── delivery_screens.dart
├── test/
│   └── widget_test.dart             # Widget tests
├── web/                             # Flutter web runner
├── windows/                         # Windows runner
├── pubspec.yaml                     # Package and SDK configuration
├── pubspec.lock                     # Resolved package versions
└── README.md
```

---

## Design system

The mobile screens follow the visual direction of the PharmaBridge reference prototype.

| Token | Hex value | Usage |
|---|---|---|
| Brand Navy | `#142A3A` | Main headings and dark header surfaces |
| Brand Teal | `#0E817B` | Primary actions and active states |
| Brand Mint | `#DDF3F0` | Soft backgrounds and supporting surfaces |
| App Canvas | `#F5F8F9` | Main screen background |
| Muted Text | `#637782` | Secondary labels and descriptions |
| Border | `#DCE5E8` | Input and card borders |

The theme is configured centrally in `lib/theme/app_theme.dart`. Screens reuse the same colour constants to keep the interface consistent.

---

## Getting started

### Prerequisites

Install and configure:

- Flutter SDK.
- Dart SDK compatible with the constraint in `pubspec.yaml`.
- Android Studio with Android SDK tools.
- An Android emulator or a physical Android device.
- Git.

The project was created and developed with Flutter **3.47.5** and Dart **3.13.4**.

Check the local environment:

```powershell
flutter --version
dart --version
flutter doctor
```

### Clone the repository

```powershell
git clone https://github.com/Taoshif1/PharmaBridgeBD-Mobile.git
cd PharmaBridgeBD-Mobile
```

### Install packages

```powershell
flutter pub get
```

---

## Run the application

### Android emulator

1. Open Android Studio.
2. Start an emulator from **Device Manager**.
3. Wait until Android finishes booting.
4. Check that Flutter can detect the device.

```powershell
flutter devices
```

Run using the device ID shown in the output:

```powershell
flutter run -d <device-id>
```

For example, when the emulator ID is `emulator-5554`:

```powershell
flutter run -d emulator-5554
```

### Chrome

Chrome can be used for a quick UI preview without starting an Android emulator:

```powershell
flutter run -d chrome
```

---

## Static analysis and tests

Run the Dart and Flutter analyzer:

```powershell
flutter analyze
```

Run the widget tests:

```powershell
flutter test
```

The current widget-test suite covers:

- Splash-to-sign-in navigation.
- Opening the pharmacy registration screen.
- Buyer sign-in with the demo OTP.
- Delivery-agent sign-in and assigned jobs.
- Delivery status progression and handoff confirmation requirements.

Run both commands after pulling new changes. A successful analyzer result does not replace testing the app on an emulator or physical device.

---

## Current limitations

This repository contains a UI prototype and local interaction logic, not a deployed B2B pharmacy platform.

- **No backend connection:** no Spring Boot service, REST API or database is connected.
- **No persistence:** cart, registration progress and delivery status are stored in memory and reset when the app is restarted.
- **Demo authentication only:** the OTP is fixed at `1234`; phone numbers are not verified.
- **No real permissions:** role selection is local UI navigation. It does not provide server-side access control.
- **No real pharmacy approval:** the pending-verification state is simulated.
- **No real catalogue or inventory:** products, wholesale prices, MRP values and due balance are fictional sample values.
- **No real order placement:** checkout does not submit an order.
- **No real payment processing:** cash confirmation is a local checkbox and does not move money or reconcile a ledger.
- **No live delivery services:** there is no GPS, route navigation, push notification, photo capture or signature capture.
- **No administrator portal:** distributor-side user, product, order, approval and finance management are outside this mobile app.
- **No production security review:** the prototype is not suitable for storing sensitive business information.

Do not use real pharmacy licences, private business records, customer information, patient data or payment details in this prototype.

---

## Planned improvements

The following items are future development work and are **not implemented yet**:

1. Connect a backend service built with Spring Boot and Java.
2. Add PostgreSQL persistence for pharmacies, products, orders, delivery jobs and financial records.
3. Replace the fixed OTP with a secure authentication and session flow.
4. Enforce pharmacy approval and role permissions on the backend.
5. Load catalogue prices and stock from the backend.
6. Implement order checkout, order tracking and invoice data.
7. Connect delivery assignments and status updates to backend records.
8. Add evidence capture and a distributor-side reconciliation workflow.
9. Expand widget and integration tests for validation, error handling and role permissions.

The backend technology choices above are planned architecture, not dependencies of the current Flutter application.

---

## Reference project

The interface and workflow direction are based on the PharmaBridge reference prototype:

- [PharmaBridge reference project in Lovable](https://lovable.dev/projects/139b6f7e-f933-4ea6-9749-0a225a519fc2)
- [PharmaBridge BD Mobile GitHub repository](https://github.com/Taoshif1/PharmaBridgeBD-Mobile)

---

## Academic use

This project is an academic prototype for learning and demonstrating Flutter mobile development. Before submission, review the source code, run the application and tests locally, and follow the course's requirements for acknowledging tools or assistance used during development.
