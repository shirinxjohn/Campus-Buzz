# CampusBuzz

A full-stack campus event management platform built with Flutter and Firebase to streamline event discovery, registration, attendance tracking, and role-based administration.

---

## Overview

CampusBuzz was developed to address common challenges in managing college events, including fragmented communication, manual attendance tracking, and inefficient registration workflows. The platform provides a centralized solution for students, organizers, and faculty through secure authentication, real-time data synchronization, and QR-based attendance verification.

---

## Features

- Secure role-based access control (Student, Organizer, Teacher/Admin)
- Event creation, discovery, and registration
- QR code-based attendance system
- Duplicate attendance prevention
- Real-time event updates using Firebase
- User profile management
- Firestore transaction-based registration handling
- Concurrent-safe participant limit enforcement

---

## Tech Stack

**Frontend**
- Flutter
- Dart

**Backend & Cloud**
- Firebase Authentication
- Cloud Firestore
- Firebase Storage

**Architecture**
- REST APIs
- Firestore Transactions
- Real-time Database Synchronization

---

## System Design Highlights

- Implemented role-based authorization across multiple user types.
- Used Firestore transactions to ensure data consistency during concurrent registrations.
- Designed a QR attendance workflow with server-side validation to prevent duplicate check-ins.
- Leveraged Firebase's real-time capabilities to synchronize event and registration data across multiple users.

---

## Project Structure

```
lib/
├── screens/
├── widgets/
├── services/
├── models/
├── providers/
└── main.dart
```
---

## Future Improvements

- Push notifications for event reminders
- Calendar integration
- Event analytics dashboard
- AI-powered event recommendations
- Multi-college support
- Admin reporting dashboard

---

## Learning Outcomes

This project strengthened my understanding of:

- Full-stack mobile application development
- Cloud-based backend services with Firebase
- Authentication and authorization
- Database transactions and concurrency
- State management
- Real-time application architecture
- REST API integration

---

## How to Run

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio or VS Code
- Firebase Project
- Android Emulator or Physical Device

### Installation

1. Clone the repository

```bash
git clone https://github.com/<your-username>/CampusBuzz.git
```

2. Navigate to the project directory

```bash
cd CampusBuzz
```

3. Install dependencies

```bash
flutter pub get
```

4. Configure Firebase

- Create a Firebase project.
- Enable **Firebase Authentication**.
- Enable **Cloud Firestore**.
- (Optional) Enable **Firebase Storage**.
- Add the generated `google-services.json` (Android) and/or `GoogleService-Info.plist` (iOS) to the project.

5. Run the application

```bash
flutter run
```

## Firebase Configuration

The application uses:

- Firebase Authentication
- Cloud Firestore
- Firebase Storage (if enabled)

Ensure your Firebase configuration files are added before running the application.

## Build Release

Android

```bash
flutter build apk --release
```

iOS

```bash
flutter build ios --release
```