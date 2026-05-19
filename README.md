# LinkedIn Clone Mobile

A Flutter mobile app for a LinkedIn-style professional networking platform. The app is built as the frontend for a separate Node.js/TypeScript backend and covers professional profiles, posts, connections, messaging, notifications, jobs, company pages, premium payments, and admin workflows.

## Features

- Authentication: email signup/login, email confirmation, password reset, Google sign-in flow, account settings.
- Feed and posts: create, edit, view, comment, save, and browse professional updates.
- Profiles: user profile, profile editing, education, experience, skills, activity, analytics, and blocking.
- Network: connection requests, accepted connections, sent requests, following, blocking, and message entry points.
- Messaging: conversations, chat, message requests, unread counts, read status, typing status, and media/document attachment flow.
- Jobs: browse jobs, job details, apply, save jobs, employer posting, employer dashboard, and application review/status flows.
- Companies: company registration, company profile, updates, followers, and company job postings.
- Notifications: notification center, unread counts, local notification support, and connection/post notification flows.
- Premium/admin: Stripe payment sheet flow, premium settings, cancellation entry, and admin moderation screens.

## Tech Stack

- Flutter and Dart
- Riverpod and Bloc
- HTTP APIs and Socket.IO
- Flutter Secure Storage
- Stripe Flutter SDK
- Local notifications
- Image/file pickers

## Project Structure

```text
lib/
  config/                 Runtime app configuration
  core/                   Shared services, constants, utilities, widgets
  features/               Feature-first modules such as auth, posts, search, messaging
  jobs_hiring/            Jobs and employer workflows
  presentation/           Profile, company, and network screens
  provider/               Riverpod state providers
  routes/                 Named route registry
  widgets/                Shared UI widgets
```

## Backend

This repository is frontend-only. The backend is maintained separately in:

```text
../Back-End-main/Back-End-main
```

The mobile app expects that backend to expose auth, posts, profiles, connections, messaging, notifications, jobs, company, payment, and admin endpoints under `API_URL`.

## Environment

Create a local `.env` from `.env.example`:

```text
API_URL=http://localhost:3000
STRIPE_PUBLISHABLE_KEY=pk_test_replace_with_your_publishable_key
```

Do not commit real `.env` files. Server-only secrets such as database URLs, JWT secrets, Cloudinary secrets, email passwords, and Stripe secret keys must stay in the backend environment only.

## Setup

```sh
flutter pub get
flutter run
```

For Android emulator development, `API_URL=http://10.0.2.2:3000` points to a backend running on the host machine.

## Verification

```sh
dart format .
flutter analyze
flutter test
```

## Portfolio Notes

This project was cleaned from an older team workspace into a frontend-focused portfolio repository. Generated files, backend artifacts, vendored Node dependencies, local editor settings, and secrets are excluded from source control.
