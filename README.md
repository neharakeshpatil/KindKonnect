# KindKonnect

**Connecting people, organizations, and causes to create positive social
impact.**

KindKonnect is a mobile application designed to bring NGOs,
organizations, and individuals together through a common platform for
donations and volunteering. It helps individuals discover organizations
and social initiatives, contribute resources, make monetary donations,
and participate in events. NGOs can manage their profiles, publish
events, collect volunteer applications, and review donation and
volunteering requests.

> **Project status:** Under development. KindKonnect has not yet been
> deployed publicly.

## Table of Contents

-   [Overview](#overview)
-   [Key Features](#key-features)
-   [User Roles](#user-roles)
-   [Technology Stack](#technology-stack)
-   [Application Workflow](#application-workflow)
-   [Getting Started](#getting-started)
-   [Configuration](#configuration)
-   [Project Structure](#project-structure)
-   [Development Notes](#development-notes)
-   [Future Enhancements](#future-enhancements)
-   [Contributing](#contributing)
-   [Team](#team)

## Overview

Finding trustworthy organizations to support and discovering suitable
volunteering opportunities can be difficult. At the same time, NGOs may
find it challenging to reach potential donors and volunteers and
coordinate their activities efficiently.

KindKonnect aims to address this gap by providing a shared digital
platform. Individuals can explore NGOs, view the types of donations they
accept, submit donation requests, discover events, and apply to
volunteer. NGOs can create and manage events, design event-specific
application forms, and respond to submissions. The application also
provides profile management, history, and notifications to support
communication between both sides.

## Key Features

### Individual

-   **Registration and login:** Create an individual account and sign in
    using email and password.
-   **Password reset:** Reset account passwords through Firebase
    Authentication.
-   **Home page:** View a home screen containing social-impact content,
    images, and inspirational quotes.
-   **Discover NGOs:** Browse NGO profiles presented in cards with
    organization details, descriptions, and accepted donation
    categories.
-   **Donation details:** Open an NGO's detail page to view further
    information such as its location and contact details.
-   **Donation submission:** Complete a donation form by specifying the
    donation type and relevant details. Users can indicate whether they
    will deliver the items or request a pickup, where that option is
    available.
-   **Online monetary donations:** Monetary donations are handled
    through Razorpay integration.
-   **Search:** Find NGOs by organization name and donation type.
-   **Volunteer Connect:** Browse events created by NGOs and open
    detailed event information.
-   **Event enrollment:** Submit the event-specific application form
    created by the organizing NGO.
-   **History:** View a record of event-related activity.
-   **Notifications:** Receive updates when an NGO accepts or rejects a
    donation or volunteering submission.
-   **Profile management:** View and update personal profile details.
-   **More section:** Access app information, privacy policy,
    notifications, help and support, profile, and logout options.

### NGO / Organization

-   **Multi-step registration:** Register through NGO Details, Contact
    Details, and Account Details.
-   **Organization type:** Select the applicable role, such as NGO,
    organization, or both.
-   **Registration eligibility:** NGO registration uses a custom
    verification package/process intended to restrict registration to
    eligible, registered organizations.
-   **Login and password reset:** Access the NGO account and reset its
    password when required.
-   **Dashboard:** View summary information such as the number of users,
    NGOs, donations, ongoing events, and total donation amount.
-   **NGO search:** Search for other NGOs by organization name.
-   **Event creation:** Create events such as blood donation camps and
    other social initiatives.
-   **Dynamic application forms:** Build event-specific forms by adding
    the questions and fields needed for each event.
-   **Submission management:** View incoming donation and volunteering
    submissions and accept or reject them.
-   **Notifications:** Receive alerts when individuals submit donation
    or volunteer forms.
-   **NGO profile management:** View and edit organization information.
-   **More section:** Access app information, privacy policy,
    notifications, help and support, profile, and logout options.

## User Roles

  -----------------------------------------------------------------------
  Role                                Main responsibilities
  ----------------------------------- -----------------------------------
  Individual                          Discover NGOs, submit donations,
                                      make monetary contributions,
                                      explore events, apply to volunteer,
                                      and track updates.

  NGO / Organization                  Maintain an organization profile,
                                      publish events, create application
                                      forms, review submissions, and
                                      manage responses.

  NGO and Individual (where enabled)  Use the applicable individual and
                                      organization capabilities according
                                      to the selected account role.
  -----------------------------------------------------------------------

## Technology Stack

  -----------------------------------------------------------------------
  Technology                          Purpose
  ----------------------------------- -----------------------------------
  Flutter                             Cross-platform mobile application
                                      development and user interface.

  Dart                                Primary programming language used
                                      with Flutter.

  Firebase Authentication             User registration, login, and
                                      password-reset functionality.

  Cloud Firestore                     Storage and retrieval of
                                      application data, including user,
                                      NGO, event, and submission
                                      information.

  Firebase Storage                    Storage of uploaded images and
                                      other supported media, where
                                      configured.

  Razorpay                            Payment gateway integration for
                                      monetary donations.

  Android Studio                      Development environment, Android
                                      SDK tools, emulator, and debugging.

  Figma                               UI/UX design and prototyping.

  Git and GitHub                      Source-code version control and
                                      collaboration.

  StarUML                             UML diagrams and application design
                                      documentation.
  -----------------------------------------------------------------------

## Application Workflow

### Individual workflow

1.  Register or log in to KindKonnect.
2.  Browse the home page and navigate to the donation, search,
    volunteer, or more sections.
3.  Explore NGO cards and open an organization profile for further
    details.
4.  Submit a donation form. For monetary donations, proceed through the
    Razorpay payment flow.
5.  Browse volunteering events, open an event's information page, and
    complete the application form provided by the NGO.
6.  Check notifications for the NGO's decision and use the history and
    profile sections as needed.

### NGO workflow

1.  Complete the multi-step NGO registration process and provide the
    required organization, contact, and account details.
2.  Log in to the NGO account and view the dashboard.
3.  Create an event and configure its event-specific application form.
4.  Make the event available for individuals to discover and apply.
5.  Review incoming donation and volunteer submissions.
6.  Accept or reject submissions and send the resulting status to the
    individual's notification section.

## Getting Started

### Prerequisites

Install the following before running the project:

-   Flutter SDK (compatible version used by the project)
-   Dart SDK (included with Flutter)
-   Android Studio
-   Android SDK and platform tools
-   Git
-   A configured Firebase project
-   A Razorpay account and API credentials for payment testing

Check your Flutter installation:

``` bash
flutter doctor
```

### Clone the repository

Replace the placeholder URL with the actual GitHub repository URL:

``` bash
git clone <YOUR_REPOSITORY_URL>
cd <YOUR_PROJECT_DIRECTORY>
```

### Install dependencies

``` bash
flutter pub get
```

### Configure Firebase

1.  Create or select a Firebase project in the Firebase Console.
2.  Register the Android application using the package name configured
    in the Flutter project.
3.  Add the Firebase configuration file (`google-services.json`) to the
    Android app configuration as required by the project's Firebase
    setup.
4.  Enable Firebase Authentication providers used by the application.
5.  Create and configure the Cloud Firestore database.
6.  Configure Firebase Storage if the application uses it for images or
    other uploaded files.
7.  If the project uses FlutterFire CLI, configure the Firebase options
    for the required platforms using the project's established setup.

Do not commit private credentials, service-account files, or production
secrets to a public repository.

### Configure Razorpay

Add the Razorpay configuration required by the project. Use test
credentials during development and follow Razorpay's recommended
integration practices. Do not expose secret keys in client-side source
code or commit them to GitHub. Payment verification should be performed
through a trusted backend where applicable.

### Run the application

Connect an Android device with USB debugging enabled or start an Android
emulator, then run:

``` bash
flutter run
```

To build an Android APK for local testing:

``` bash
flutter build apk
```

The exact setup may vary depending on the Flutter version, Firebase
configuration, package dependencies, and project structure.

## Configuration

The following items must be supplied by the project maintainers before
the app can run in a new environment:

-   Firebase project configuration and enabled services.
-   Android application package name and signing configuration, where
    needed.
-   Razorpay test credentials and payment integration configuration.
-   Any required API endpoints or environment-specific settings.
-   Any custom NGO verification package configuration and eligibility
    data required by that implementation.

Keep environment-specific values outside publicly shared source code
wherever possible. Never publish passwords, private API keys, signing
keys, or Firebase service-account credentials.

## Project Structure

The exact directory layout depends on the current repository. A typical
Flutter project includes:

``` text
kindkonnect/
├── android/                 # Android-specific project files
├── assets/                  # Images, icons, and other local assets
├── lib/                     # Main Flutter application source
│   ├── main.dart            # Application entry point
│   ├── screens/             # Application screens
│   ├── widgets/             # Reusable UI components
│   ├── models/              # Data models
│   └── services/            # Firebase and payment-related services
├── test/                    # Automated tests
├── pubspec.yaml             # Flutter dependencies and asset declarations
└── README.md
```

This is an illustrative structure. Update it to match the actual folders
and files in the repository.

## Development Notes

-   KindKonnect is currently a development project and has not been
    publicly deployed.
-   Features and integrations may change as development and testing
    continue.
-   Firebase collections, security rules, and access permissions should
    be reviewed before production use.
-   Payment flows should be tested using the payment gateway's test
    environment before any live release.
-   NGO eligibility checks and organization details should be validated
    carefully to reduce fraudulent registrations.
-   Test both individual and NGO workflows on supported Android devices
    and screen sizes.

## Future Enhancements

Potential improvements include:

-   Multilingual support for users from different regions.
-   In-app communication between individuals and NGOs.
-   More advanced NGO analytics and donation reporting.
-   Event reminders and calendar integration.
-   Accessibility improvements and better support for users with
    different needs.
-   Personalized NGO and volunteering recommendations.
-   Partnerships with corporate CSR programs and other social-impact
    stakeholders.

## Contributing

Contributions and suggestions are welcome as the project evolves.

1.  Fork the repository.
2.  Create a feature branch.
3.  Make and test your changes.
4.  Commit your work with a clear commit message.
5.  Open a pull request describing the changes.

## Team

**KindKonnect Project Team**

Add the project team members, mentor details, institution, and contact
information here.

------------------------------------------------------------------------

*KindKonnect --- Small acts of kindness can create meaningful change.*
