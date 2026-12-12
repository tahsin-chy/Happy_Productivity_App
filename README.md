# Happy Productivity

**An ADHD-focused habit tracking and productivity application built with Flutter.**

Happy Productivity is a mobile and web application designed to help users organize daily activities, build routines, track productivity, and maintain personal journals. It also includes a community section where users can share ideas and productivity methods.

The project is being developed as part of the Mobile App Development Lab.

## Application Overview

The application brings several productivity tools together in one interface:

- **Today:** View daily tasks and stay organized.
- **Routine:** Create and manage recurring activities and personal routines.
- **Journal:** Record thoughts and daily reflections.
- **Mood:** Track daily productivity ratings.
- **Maps:** Explore locations using OpenStreetMap.
- **Community:** Share posts and interact with other users.
- **AI Support:** An interface for planned AI-assisted productivity support.
- **Profile:** Manage account information and profile pictures.

## Screenshots

Screenshots of the application will be added here as development progresses.

<!-- Add screenshots inside the screenshots/ directory and link them here. -->

## Technology Stack

| Area | Technologies |
|---|---|
| Frontend | Flutter, Dart |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Backend | Node.js, Express.js |
| API | REST API, GraphQL |
| Image Hosting | Cloudinary |
| Maps | Flutter Map, OpenStreetMap |
| Version Control | Git, GitHub |

## Project Architecture

The application follows a frontend-backend architecture.

```text
Happy Productivity
│
├── Flutter Application
│   ├── User Interface
│   ├── Authentication
│   ├── Task Management
│   ├── Journal and Mood
│   ├── Community
│   └── API Integration
│
└── Backend
    ├── Node.js
    ├── Express.js
    ├── REST API
    ├── GraphQL
    ├── Firebase / Firestore
    └── Cloudinary Integration
```

The Flutter application communicates with the backend through REST and GraphQL APIs. Firebase Authentication is used for user authentication, while the backend handles application data and related services.

## Project Structure

The Flutter application is organized into separate directories to keep the code maintainable.

```text
lib/
├── models/
├── pages/
├── services/
├── widgets/
├── providers/
├── utils/
└── main.dart
```

The backend is maintained separately from the Flutter application.

## Getting Started

### Prerequisites

Install the following tools before running the application:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Phone (for app develoment)
- Google Chrome (for web development)
- Node.js and npm (for backend development)

### 1. Clone the repository

```bash
git clone https://github.com/tahsin-chy/Happy_Productivity_App.git
```

### 2. Open the Flutter project

Navigate to the Flutter application directory:

```bash
cd Happy_Productivity_App
```

If the Flutter project is inside a subdirectory, navigate to the directory containing `pubspec.yaml`.

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Create a Firebase project and configure Firebase for your development environment.

Generate the Flutter Firebase configuration using the FlutterFire CLI:

```bash
flutterfire configure
```

The generated configuration file should remain local unless you intentionally decide to include it in version control.

### 5. Run the application

For Chrome:

```bash
flutter run -d chrome
```

For an available Android device:

```bash
flutter run
```

## Development Status

Happy Productivity is an ongoing development project. Features and integrations are being implemented and tested incrementally.

Some planned features may not yet be fully integrated.

## Future Improvements

- Further development of AI-assisted productivity features
- Improvements to habit tracking and routine management
- Expanded community interactions
- Additional productivity reports and insights
- UI and performance improvements

## Author

**Developer:** Tahsin Aktar Chy

**GitHub:** [tahsin-chy](https://github.com/tahsin-chy)

**Repository:** [Happy Productivity](https://github.com/tahsin-chy/Happy_Productivity_App)

---

*This project is developed for educational and practical learning purposes as part of the Mobile App Development Lab.*
