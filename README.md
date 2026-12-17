# KindKonnect

**Connecting people, organizations and causes to create positive social impact.**

KindKonnect is a Flutter mobile app that brings NGOs and individuals together on one platform for **donations** and **volunteering**. Individuals can discover NGOs, submit donation requests and apply to volunteer for events. NGOs can manage their profile, publish events with custom application forms, and accept or reject incoming donations and volunteer applications.

> **Project status:** final-year academic project, not publicly deployed.

## Table of Contents

- [Features](#features)
- [Technology Stack](#technology-stack)
- [How It Works](#how-it-works)
- [Getting Started](#getting-started)
- [Firebase Setup](#firebase-setup)
- [Project Structure](#project-structure)
- [Security Design](#security-design)
- [Known Limitations](#known-limitations)
- [Future Enhancements](#future-enhancements)

## Features

### Individuals
- Register, log in and reset the password (Firebase Authentication), with input validation and friendly error messages.
- Browse NGO cards and open an NGO's profile with its contact details and accepted donation types.
- **Search** NGOs and volunteer events by name, location, donation type or description, with quick category icons.
- Submit a **donation request** (items, delivery or pickup, date and time, ID type and number) to a specific NGO.
- **My Donations:** track every donation as *Pending*, *Accepted* or *Rejected*, with filters.
- **Volunteer Connect:** browse events, see how many volunteer spots are filled, and apply using the event's own application form. Each person can apply once per event, and full events are closed automatically.
- In-app **notifications** when an NGO accepts or rejects a donation or application.
- View and edit the personal profile.

### NGOs and organizations
- Three-step registration (organization details, contact details, account and bank details). Registration requires a valid **NGO Unique ID** from an approved list, and each ID can be used only once.
- **Dashboard** with this NGO's events, donations and supporters, plus platform totals.
- **Create events** with a custom, dynamic application form (text, dropdown, radio and checkbox fields).
- **Notifications** for incoming donations and volunteer applications, with *All / Pending / Accepted / Rejected* filters. Accepting an application is blocked when the event already has all the volunteers it needs.
- Search other NGOs and volunteer events.
- Edit the organization profile.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter and Dart | Cross-platform mobile app and UI |
| Firebase Authentication | Registration, login, password reset |
| Cloud Firestore | All application data (users, NGOs, events, donations, applications, notifications) |
| Firestore Security Rules | Per-user and per-NGO access control (`firestore.rules`) |
| Android Studio | Development, emulator, debugging |
| Figma, StarUML | UI design and UML diagrams |
| Git and GitHub | Version control |

Images (NGO and event photos) are stored as **links** (any HTTPS image URL or a Google Drive link shared as "Anyone with the link"), so no paid storage service is needed.

## How It Works

**Individual:** register or log in, then browse NGOs, donate or volunteer, and follow the status in *My Donations* and *Notifications*.

**NGO:** register with an approved Unique ID, log in, create events and application forms, then review donations and applications and accept or reject them. The person is notified of the decision.

Data flow in short: a donation or application is saved with the NGO's id, the NGO sees only items addressed to it, and the decision updates the same record and notifies the person.

## Getting Started

### Prerequisites
- Flutter SDK (stable) and Dart
- Android Studio with the Android SDK, or a device with USB debugging
- Git
- A Firebase project (see below)

```bash
git clone https://github.com/neharakeshpatil/KindKonnect.git
cd KindKonnect
flutter pub get
flutter run
```

The app starts from `lib/main.dart`. To build an APK for testing: `flutter build apk`.

## Firebase Setup

1. Create a Firebase project and register the Android app (the package name in `android/app/build.gradle`).
2. Add `google-services.json` to `android/app/` and configure `lib/firebase_options.dart` (FlutterFire CLI: `flutterfire configure`).
3. Enable **Authentication → Email/Password**.
4. Create a **Cloud Firestore** database.
5. In **Firestore → Rules**, paste the contents of [`firestore.rules`](firestore.rules) and click *Publish*.
6. Create the list of approved NGO IDs: a collection named **`allowedNgoIds`**, one document per ID. The **document ID** is the NGO ID in capitals with `/` replaced by `_` (for example `MH_2021_0297231`), with a boolean field `claimed` set to `false`. The app marks an ID as claimed when an NGO finishes registering.
7. Firestore may ask you to create an index the first time some screens load. Open the link shown in the Run console error and click *Create*.

## Project Structure

All screens live in `lib/`. The main groups are:

```text
lib/
├── main.dart                     # Entry point (Firebase init)
├── loadScreen.dart               # Splash screen and login routing
├── auth_errors.dart              # Friendly Firebase error messages
├── validators.dart               # Email, phone and pincode checks
├── ngo_helper.dart               # Finds the logged-in NGO's profile id
├── image_utils.dart              # Image link handling (Google Drive links)
│
├── Individual side
│   ├── peopleRegistration.dart, loginPeople.dart, forgotPasswordPeople.dart
│   ├── homePage.dart, donatePage.dart, ngoInfo.dart, donationForm.dart
│   ├── myDonations.dart          # Donation status tracking
│   ├── searchPage.dart           # NGO and event search
│   ├── Volunteer_connect.dart, EventInfo.dart, applicationForm.dart
│   └── notificationPeople.dart, profileScreen.dart, editProfile.dart, morePage.dart
│
└── NGO side
    ├── ngoDetails.dart, ngoContactDetails.dart, ngoAccountDetails.dart  # 3-step registration
    ├── loginNGO.dart, forgotPasswordNGO.dart
    ├── homePage_NGO.dart         # Dashboard
    ├── eventCreationForm.dart, DynamicForm.dart, manageEventPage.dart, EventInfoScreen.dart
    ├── notificationNGO.dart      # Donations and applications with filters
    ├── searchPage_NGO.dart
    └── profileScreen_NGO.dart, EditNGOProfile.dart, morePage_NGO.dart
```

## Security Design

- **Firestore rules** restrict every collection: users read and write only their own profile, an NGO reads only donations and applications addressed to it, and only the owning NGO can change their status.
- **Bank details** are stored only in the private `NGO_Auth` document, never in the public NGO profile.
- **ID numbers:** donors' Aadhaar/PAN numbers are validated but only the last 4 digits are stored.
- **NGO eligibility** is checked against the `allowedNgoIds` collection in Firestore (not hardcoded in the app), and each ID can register only once.
- Registration is rolled back if any step fails, so no half-created accounts remain.

## Known Limitations

- Event and NGO images are added as links rather than uploaded from the phone.
- There are no push notifications: updates appear inside the app's Notifications screens.
- NGO registration writes the organization profile before the login account exists, so unfinished profiles can appear in the database. The app hides them from users.
- Monetary donations are not processed in the app. Donations are item donations coordinated with the NGO.
- The Android package name is still the default `com.example.kindkonnect`.

## Future Enhancements

- Push notifications (Firebase Cloud Messaging with a small backend).
- Photo upload from the phone to cloud storage.
- Online payments for monetary donations with server-side verification.
- Event reminders and calendar integration.
- Multilingual support and accessibility improvements.
- NGO analytics and donation reports.

---

*KindKonnect: small acts of kindness can create meaningful change.*