# Fluentian Internal Operations Mobile App

A Flutter mobile application built for Fluentian's internal operations management. Covers budget tracking, task management, letter registry, reference letters, staff/intern records, reports, and activity logging — all with role-based access and persistent local storage.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter (Dart) | Cross-platform mobile UI framework |
| sqflite + sqflite_common_ffi | Local SQLite database (mobile + desktop) |
| flutter_bloc | BLoC state management |
| go_router | Declarative navigation + route guards |
| shared_preferences | Session persistence across app restarts |
| bcrypt | Secure password hashing |
| google_fonts (Inter) | Typography |
| uuid | Unique ID generation |
| intl | Date/number formatting |

---

## Implemented Features

### Authentication & Session
- Login with email and password
- Role-based navigation (Admin / Manager / Staff/Intern)
- Session persisted via SharedPreferences — stays logged in after app restart
- Password change from profile screen
- Secure bcrypt password hashing — passwords never stored in plain text

### Dashboard
- Total income, total expenses, remaining balance (admin/manager only)
- Pending and completed task counts
- Inbound and outbound letter counts
- Recent activity feed
- Quick-action shortcuts

### Budget Tracking
- Add income and expense records
- Category, payment method, date, note, added-by fields
- Filter by type (income / expense)
- Search by category, note, or added-by
- Monthly summary totals in summary bar
- Edit and delete with confirmation dialog

### Task Management
- Create tasks with title, description, assignee, priority, due date
- Priorities: Low, Medium, High, Urgent
- Statuses: Pending, In Progress, Under Review, Completed, Cancelled
- Task detail screen with inline status update
- Comments / notes per task
- Filter by status, search by title/description
- Overdue indicator for past-due tasks

### Letter Registry
- **Inbound**: reference number, sender, received date, subject, description, assigned person, status
- **Outbound**: reference number, recipient, sent date, subject, description, prepared by, status
- Statuses: Received → Reviewed → Responded → Archived (inbound) / Drafted → Sent → Delivered → Archived (outbound)
- Search by subject, sender/recipient, reference number
- Edit and delete with confirmation

### Reference Letter Tracking
- Reference number, person/organization, purpose, issued date
- Prepared by, approved by, status, notes
- Statuses: Draft → Approved → Issued → Archived
- Filter by status, search

### Staff & Intern Management
- Full name, email, phone, role, department, supervisor, start date
- Active/inactive toggle
- **Intern-specific**: end date, assigned project, progress status, final submission link, evaluation notes
- Filter by type (Staff / Intern), search

### Reports
- Budget report: income, expenses, balance, breakdown by category (monthly filter)
- Task report: count per status
- Letter report: inbound vs outbound totals
- Staff report: staff vs intern counts

### Activity Log
- Every create/update/delete action is logged with module, description, who did it, and timestamp
- Full activity list with module-colour icons

### Settings & User Management (Admin only)
- View all users
- Create new user accounts with role assignment
- Toggle active/inactive status per user

### Profile
- View your own details
- Change password (verifies current password first)

---

## Setup & Installation

### Prerequisites
- Flutter SDK ≥ 3.0.0 ([flutter.dev](https://flutter.dev/docs/get-started/install))
- Dart SDK ≥ 3.0.0 (bundled with Flutter)
- Android Studio / VS Code with Flutter plugin, or Xcode for iOS

### Install dependencies

```bash
flutter pub get
```

### Run the app

```bash
# Android emulator or connected device
flutter run

# iOS simulator (macOS only)
flutter run -d ios

# Windows desktop
flutter run -d windows
```

---

## Default Test Login Credentials

| Role | Email | Password |
|---|---|---|
| **Admin** | admin@fluentian.com | Admin@1234 |
| **Manager** | manager@fluentian.com | Manager@1234 |
| **Staff/Intern** | staff@fluentian.com | Staff@1234 |

> These are seeded automatically on first launch. Tap any credential row on the login screen to auto-fill.

---

## Environment / Configuration

No external API keys or environment files required. The app runs fully locally using SQLite.

The database is created automatically at first launch and seeded with demo data. To reset the database, uninstall and reinstall the app (or delete the SQLite file on desktop).

---

## Folder Structure

```
lib/
├── main.dart                        # Entry point — initialises DB + session
├── core/
│   ├── constants/
│   │   ├── app_colors.dart          # Colour palette
│   │   └── app_constants.dart       # App name, DB name, seed credentials
│   ├── router/
│   │   └── app_router.dart          # go_router config with auth guards
│   ├── services/
│   │   ├── auth_service.dart        # Login, user CRUD, password management
│   │   └── session_service.dart     # In-memory + SharedPreferences session
│   └── theme/
│       └── app_theme.dart           # MaterialTheme config
├── data/
│   ├── database/
│   │   └── database_helper.dart     # SQLite setup, schema creation, seeding
│   ├── models/                      # Data models for every entity
│   │   ├── activity_model.dart
│   │   ├── budget_model.dart
│   │   ├── letter_model.dart
│   │   ├── reference_letter_model.dart
│   │   ├── staff_model.dart
│   │   ├── task_model.dart
│   │   └── user_model.dart
│   └── repositories/               # DB access layer per module
│       ├── activity_repository.dart
│       ├── budget_repository.dart
│       ├── dashboard_repository.dart
│       ├── letter_repository.dart
│       ├── reference_letter_repository.dart
│       ├── staff_repository.dart
│       └── task_repository.dart
├── bloc/
│   └── dashboard/                   # BLoC for dashboard data
│       ├── dashboard_bloc.dart
│       ├── dashboard_event.dart
│       └── dashboard_state.dart
├── presentation/
│   └── screens/
│       ├── auth/login_screen.dart
│       ├── main_shell.dart          # Scaffold with navigation drawer
│       ├── dashboard/
│       ├── budget/
│       ├── tasks/
│       ├── letters/
│       ├── reference_letters/
│       ├── staff/
│       ├── reports/
│       ├── activity/
│       ├── settings/
│       └── profile/
└── widgets/                         # Shared reusable widgets
    ├── app_dropdown.dart
    ├── app_text_field.dart
    ├── confirm_dialog.dart
    ├── empty_state.dart
    ├── icon_with_fallback.dart
    ├── info_row.dart
    └── status_badge.dart
```

---

## Known Limitations

- Photo/file attachments are defined in the data model but the UI upload picker is not yet wired (commented out in pubspec — `image_picker` / `file_picker`)
- Push notifications are not implemented (local notifications package is scaffolded but not activated)
- PDF/Excel export is not implemented (bonus feature per spec)
- No cloud sync — all data is local SQLite only
- Role-based field restrictions are enforced at the UI/navigation level; the SQLite layer has no row-level security

## Unfinished / Bonus Features

- [ ] File/photo attachment upload in forms
- [ ] PDF export for reports
- [ ] Excel export for reports
- [ ] Push / local notifications
- [ ] Dark mode
- [ ] Cloud sync (Firebase / Supabase)
- [ ] Multi-language support
- [ ] Advanced audit log (before/after values)
- [ ] Charts on the dashboard / reports screens
