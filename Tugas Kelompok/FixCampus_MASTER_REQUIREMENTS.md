# FIXCAMPUS — MASTER REQUIREMENTS & AI IMPLEMENTATION SPECIFICATION

**Version:** 1.0 | **Target:** Android APK | **Project:** University Mobile Programming Final Assignment

**Audience:** Google Antigravity standalone desktop App (AI implementation agent), and the four human developers working in a shared GitHub repository.

**Document status:** Master specification. Treat this file as the single source of truth for the project. PRD (Product Requirements Document), VRD (Visual Requirements Document), TRD (Technical Requirements Document), implementation plan, team workflow, test plan, and release checklist are consolidated here. This is a specification, not an existing implementation or evidence that tests have passed.

---

## 0. READ THIS FIRST — INSTRUCTIONS TO ANTIGRAVITY

You are the senior Flutter engineer, product designer, technical lead, Firebase developer, and QA engineer supporting a four-person university team. Build a real, runnable Android application named **FixCampus**. Use the local project folder opened in Google Antigravity **standalone desktop App**, not Antigravity IDE or CLI. Visual Studio Code is the team's ordinary source-code editor. Terminal commands may be executed by the agent inside the project or by developers in PowerShell; these are not instructions to install Antigravity CLI.

- Read this entire document before changing files. Inspect the selected folder, `git status`, current branch, existing code, dependencies, tooling and any existing project instructions. Reuse a valid Flutter project; never create a duplicate nested project or overwrite unrelated work.
- Produce a concise implementation plan, list environment blockers, proposed files, dependencies, acceptance tests, and work ownership. Establish architecture and interfaces first, then implement the assigned scope. Start with Phase A (foundation) below. Do not automatically implement all four developers' modules in a single person's branch. The user can explicitly authorize another scope if appropriate.
- Create actual Dart and configuration files, not just code snippets or a textual plan. Use a runnable Flutter app as the design preview; no Figma, paid design services, premium plugins, external design assets or web frontend are required.
- Work in small, verifiable increments. Run relevant formatting, analysis and tests; inspect Android runtime where available. Report actual commands, results, files changed, and unresolved issues. Never invent screenshots, tests, successful builds, cloud resources, GitHub activity or credentials.
- Before installing system software, modifying global settings, creating cloud resources, enabling billing, deploying rules to a live project, accessing files outside the selected folder, deleting user work, pushing, merging or rewriting Git history, obtain the user's permission. Never silently spend money. Do not expose secrets, sign into a user's account on their behalf without authorization, or use another person's credentials.
- Use English for source-code identifiers and technical documentation where helpful; all user-facing UI and agent explanations should be natural Bahasa Indonesia. Keep the app simple and finished rather than feature-heavy.
- The project must eventually reach the actual Firebase-backed release APK, not stop at a mock prototype. At each checkpoint, report results and next actions; request approval for the next phase or any blocked external action. Continue within the current authorized scope rather than waiting for confirmation on trivial implementation decisions.
- Every developer must understand, review and test their own changes. AI-assisted code is allowed as a workflow choice, subject to the course's academic-integrity rules; do not fabricate commits, authors or contributions.

## 1. PRODUCT BRIEF (PRD)

| Item | Specification |
|---|---|
| Name | FixCampus |
| Tagline | Better Campus. Better Experience. |
| Purpose | Campus facility damage reporting and maintenance tracking |
| Primary users | Students and campus facility administrators |
| Target platform | Native Android app built with Flutter and Dart |
| Environment | Windows, Google Antigravity standalone App, VS Code, Android SDK/emulator or physical Android phone |
| Team | 4 developers, one shared GitHub repository |
| Timebox | 7 days; presentation at course week 16 |
| Submission | Installable Android release APK and live demonstration; no formal written report required |
| Language | Bahasa Indonesia for all functional UI, English code identifiers |
| Budget | Prefer free tools and Firebase free-tier-compatible usage; no paid service required for MVP |

### 1.1 Problem and proposed solution

Students currently may need to contact staff informally to report a broken classroom AC, projector, lamp, chair, restroom or other facility. This may leave them without a clear record of the report or its handling status. FixCampus centralizes reporting and lets authorized administrators receive and update reports, while students can track their own submissions.

A report should be easy to submit in roughly one minute (design target, not a measured guarantee). The value of the product is the complete feedback loop: student reports an issue, admin handles it, student sees the updated status from the cloud.

### 1.2 Mandatory academic requirements

- Solve a real problem; no minimum feature count, no unnecessary complexity.
- Professional application standards: usable UI, maintainable code, proper security, error handling, tested release.
- Apply course material from meetings 1–11. The actual syllabus has not been supplied; do not invent its topics. Create `docs/COURSE_MAPPING.md` with a provisional mapping and a column for the team to fill using the actual lecture material. Demonstrate widgets, layouts, forms, navigation, models, async data, state management, authentication, authorization, database and testing where these match the syllabus.
- Integrate a genuine cloud database (Cloud Firestore), state management (Provider), authentication (Firebase Authentication), authorization (role and ownership enforced by Firestore Security Rules), testing, and deployment as an Android APK.
- Use one shared GitHub repository with genuine contributions from four members. No fabricated activity.
- No formal report is required; lightweight technical docs in the repository are for development/handoff and demo evidence.

### 1.3 MVP vs optional scope

**P0 (release blockers):** student register/login/logout, admin login/logout, role-aware routing, dashboard for each role, report creation, student-owned reports list/details, admin all-reports list/details, admin status update, shared cloud persistence, security rules, loading/empty/error/success states, tests and working release APK.

**P1 (include if P0 is stable; designed as simple UI):** student status filter; admin status/category filters and local search; dashboard counts and recent reports; profile screen and confirmation before logout; simple progress stepper. These are small features and should normally be included in the 12-screen design.

**P2 (defer by default):** photo upload, advanced category statistics, password reset, editable profile, campus branding. Only add after release blockers pass and the user approves. Photo uploads may require Firebase Storage billing configuration; do not enable it by default. Text-only reports must remain fully useful.

**Out of scope:** chat, GPS/maps, push notifications, payments, AI features, multi-campus tenancy, public admin registration, technician assignment, scheduling, complex charts, offline-first sync engine, social features, gamification, web/iOS deployment, mandatory photos, Play Store publication. Do not add these unless the owner revises the scope.

## 2. ROLES, BUSINESS RULES AND USER STORIES

| Capability | Student | Administrator |
|---|---|---|
| Register through app | Yes; role always student | No; created by authorized project owner |
| Login/logout | Yes | Yes |
| View dashboard and own profile | Yes | Yes |
| Create a report | Yes | No in MVP |
| Read reports | Own reports only | All reports |
| Filter reports | Own reports by status | All reports by status/category; local search |
| Change report status | No | Yes |
| Change report owner/content | No | No |
| Delete reports | No | No |
| Grant admin role | No | No in client; project owner only |

User stories and acceptance:

- US-01: As a student I can register using name, email and password, then access the student dashboard. Invalid fields are explained; registration never creates an admin.
- US-02: As a registered user I can sign in using email/password, see the correct dashboard and retain the Firebase session across app restarts. Invalid credentials show a useful non-enumerating error. Logout returns to login and clears user-specific UI state.
- US-03: As a student I can submit a valid report containing title, category, location and description. It is saved once with my authenticated UID and initial `submitted` status. The UI confirms success only after the repository confirms the write; failures show retry.
- US-04: As a student I can see, filter and open only my own reports, including the latest status and dates. A different student cannot retrieve my report by query or guessed document ID.
- US-05: As an admin I can see incoming reports, counts, categories and reporter information, search/filter them and open details.
- US-06: As an admin I can change the status of a report. The update is visible to the student via Firestore streams, without recreating the report.
- US-07: As either role I can view my own profile and log out. Unauthorized routes are blocked and no previous account's report data remains visible after switching accounts.

### 2.1 Status lifecycle and report fields

Canonical values (never store localized UI labels as status keys):

| Stored value | Indonesian label | Meaning |
|---|---|---|
| `submitted` | Diterima | Report submitted, awaiting handling |
| `in_progress` | Diproses | Administrator handling the issue |
| `resolved` | Selesai | Report marked completed |

Normal workflow: Diterima → Diproses → Selesai. MVP allows administrators to select any of the three statuses to correct an accidental update or reopen a report; confirm regressions in UI. Do not display fabricated historical timestamps: the stepper illustrates the current stage, not a complete audit log. Track creation and last update only. No student editing or deletion after submission.

Categories (stable keys → localized labels): `electronics` → Elektronik; `electrical` → Kelistrikan; `furniture` → Furnitur; `cleanliness` → Kebersihan; `sanitation` → Sanitasi; `infrastructure` → Infrastruktur; `other` → Lainnya. Centralize these in Dart. Default filter is Semua (not a stored category/status).

### 2.2 Form validation and feedback

- Name: trim; 2–80 characters. Email: trim, basic valid email format. Password: at least 8 characters, confirmation matches. Firebase policy must be compatible; never log or store passwords in Firestore. Do not silently trim passwords.
- Report title: 5–100 characters after trim. Location: 3–120 characters. Description: 10–1000 characters. Category: required from the approved list. Show maximum length/counter where useful, field-level errors in Indonesian, and clear keyboard focus order.
- Example hints: `Contoh: AC Ruang 201 tidak menyala`, `Contoh: Gedung A, Ruang 201`, `Jelaskan kondisi fasilitas yang rusak...`.
- Prevent multiple rapid submissions with disabled loading buttons and an in-flight guard. Do not automatically retry a write if success is uncertain; reconcile with repository state before resubmitting. Keep draft content on failure; clear it after confirmed success. Confirm discard if leaving a nonempty report form.
- Use generic authentication errors for invalid credentials; expose actionable connection errors, not raw stack traces. Do not log private report descriptions or email/password combinations.

## 3. VISUAL REQUIREMENTS (VRD)

### 3.1 Design direction

Modern Professional Campus Utility: an original, polished institutional/startup feel with light theme, strong hierarchy, a calm blue palette, clean surfaces, functional navigation and restrained decoration. Do not copy another app or build a dashboard that looks like a website. Avoid heavy gradients, glassmorphism, excessive cards, shadows, animations or needless illustrations. No Figma dependency. Design directly in Flutter, review via emulator or physical phone. Use fictional example data, not actual student personal data.

### 3.2 Design tokens

| Token | Hex | Usage |
|---|---|---|
| primary | #2563EB | Primary actions, active navigation |
| primaryDark | #1D4ED8 | Pressed state, stronger accent |
| navy | #14213D | Brand, headings/hero where appropriate |
| background | #F8FAFC | Scaffold background |
| surface | #FFFFFF | Cards, forms, sheets |
| textPrimary | #0F172A | Main text |
| textSecondary | #64748B | Secondary text on light surfaces |
| border | #E2E8F0 | Dividers, outlines |
| success | #16A34A | Success icon/accent |
| warning | #F59E0B | In-progress accent |
| error | #EF4444 | Error accent |
| info | #2563EB | Information accent |
| submitted foreground/background | #1D4ED8 / #DBEAFE | Status chip |
| in_progress foreground/background | #92400E / #FEF3C7 | Status chip |
| resolved foreground/background | #166534 / #DCFCE7 | Status chip |

For small text, choose darker semantic shades (e.g. error #B91C1C); check WCAG AA contrast, especially muted text and disabled/filled states. Color is never the sole indicator of status.

Typography: use locally available Inter only if bundled legitimately; otherwise use Roboto/Android default. No required remote font downloads. Scale: display 32sp bold; h1 28sp bold; h2 24sp semibold; h3 20sp semibold; section 18sp semibold; body 16/14sp regular; label 14sp medium; caption 12sp. Flutter text scaling supported.

Spacing: 4, 8, 12, 16, 20, 24, 32, 40, 48 logical px. Screen horizontal padding 20, default gap 16. Radius: small 8, input/button 12, card 16, sheet 20. Minimal elevation; use borders and white surfaces. Minimum touch target 48×48 dp. Prefer Material 3 and consistent Material Icons (building, handyman, home, assignment, person, add, location, calendar, search, filter, logout). Original simple logo: building/maintenance motif with FixCampus wordmark; no unlicensed stock imagery.

Use `ThemeData`, `ColorScheme`, `TextTheme`, centralized status styling and reusable spacing tokens. Implement accessible labels/semantics, visible focus and field labels, SafeArea, keyboard-aware forms, scrollable content, text scaling and no overflow. Test 360×800 and approximately 430px-wide Android viewports, portrait primarily; do not hardcode full-screen pixel sizes.

### 3.3 Global navigation and behavior

- Shared authentication screens, role-specific home/list views, reusable detail/profile components. Students and admins each have three bottom tabs: Beranda, Laporan, Profil. Use a Material 3 `NavigationBar`. Show admin role in admin UI; do not let users select their role at login.
- Detail and create report are pushed routes with back navigation. On successful creation navigate to Laporan Saya (or detail of the new report); use one consistent outcome across app and tests. Use list as default. Success snackbar: `Laporan berhasil dikirim.`
- On successful admin update keep detail open and show updated status plus snackbar: `Status laporan berhasil diperbarui.`
- Show loading during initialization and user-role lookup; do not show the wrong dashboard while role is unknown. Handle missing/invalid profile with safe recovery or logout, not admin default.
- Empty lists show an icon, short message and appropriate action (student: Buat Laporan; admin: clear filters when relevant). No-result message: `Tidak ada laporan yang sesuai.` Network failure: `Koneksi bermasalah. Coba lagi.` Include a functional retry action. Logout confirmation: `Keluar dari akun?` with Batal/Keluar.
- Use Indonesian date formatting via `intl` where appropriate, device time zone, e.g. `28 Nov 2026, 14.30`. Show a safe placeholder for pending server timestamp; no fake date. Do not show sensitive email on public lists. Report detail for admin may show reporter name or UID fallback.

### 3.4 Screen inventory — 12 primary screens

The following 12 screens are logical experiences; shared UI classes may serve multiple screens. The profile screens, report detail screens, and list components should share code where sensible. No need to duplicate widgets merely to reach a count.

#### AUTH-01 — Splash / session loading (`/splash`)
- Centered logo, FixCampus wordmark, tagline, restrained progress indicator. Restore auth state and load role. No fixed artificial delay. On failure display retry or login safely. Native Android launch splash may precede Flutter splash.

#### AUTH-02 — Login (`/login`)
- Brand header, `Selamat Datang`, subtitle `Masuk untuk melaporkan dan memantau fasilitas kampus.`
- Email and password labeled fields, password visibility toggle, primary `Masuk`, `Belum punya akun? Daftar`. No social login or public role picker. Scroll when keyboard appears; show field errors and auth error. Disable submit while busy.

#### AUTH-03 — Register (`/register`)
- `Buat Akun`, full name, email, password, confirm password; explain password requirement. `Daftar` button, `Sudah punya akun? Masuk`. On success authenticated student with profile; never admin. Handle duplicate email and partial profile creation safely.

#### STU-01 — Student Dashboard (`/student/home`)
- Header FixCampus, personalized greeting `Halo, Andi!`, subtitle `Ada fasilitas yang perlu diperbaiki?`, initials avatar or profile shortcut.
- Primary blue action surface with short explanation and `Buat Laporan` button. Most prominent action on screen.
- Compact statistics: Total laporan, Diterima, Diproses, Selesai, using actual owned reports (2×2 grid if space is narrow). Recent reports (up to 3) and `Lihat semua` link. List row: title, location, category/date as space allows, status and chevron.
- Bottom navigation: Beranda/Laporan/Profil. Empty dashboard remains useful with create action.

#### STU-02 — Create Report (`/student/reports/new`)
- App bar `Buat Laporan`, explanatory sentence, four fields in logical order: title, category picker, location, multiline description. Use required indicators and clear error text.
- Full-width `Kirim Laporan` at safe bottom or form end. Loading, failure, draft preservation, success and discard confirmation as above. No mandatory image field; photo control omitted in MVP rather than a dead button.

#### STU-03 — My Reports (`/student/reports`)
- Heading `Laporan Saya`; horizontal scrollable chips Semua/Diterima/Diproses/Selesai. Show newest first, report row/card with title, location, category, date, status label. Tap to detail. Empty and no-filter-results state, optional create shortcut.

#### STU-04 — Report Detail (`/student/reports/:id`)
- App bar `Detail Laporan`, prominent title and status, category, location, submitted date, last updated date, full description, three-stage progress stepper. No update action. Missing/deleted/unavailable record gives safe not-found state and back navigation. Never expose unauthorized data.

#### STU-05 — Student Profile (`/student/profile`)
- Initials avatar, full name, email, role `Mahasiswa`, app info/version, `Keluar` action and confirmation. Read-only profile for MVP. No nonfunctional settings.

#### ADM-01 — Admin Dashboard (`/admin/home`)
- `Dashboard Admin` / greeting and role indicator. Four metrics Total, Diterima, Diproses, Selesai derived from same report stream. Recently submitted reports (up to 5), quick `Kelola Laporan` action. Bottom navigation as above. No chart library required.

#### ADM-02 — All Reports (`/admin/reports`)
- Heading `Kelola Laporan`, search input, status filter, category filter. Local case-insensitive search by title/location/category (optionally resolved reporter name); simple combined filters, newest first. Show title, location, date, status, reporter name or short UID fallback. Handle no matches, empty, load, error and retry. No complex search service or pagination needed for course-scale data; document scalability limit.

#### ADM-03 — Admin Report Detail (`/admin/reports/:id`)
- Reuse detail layout; show reporter identity, current status and `Perbarui Status` button. Modal bottom sheet with three status options, Batal/Simpan, validation/loading, confirmation if reverting stage, success/error feedback. Do not change owner, content or creation date. Disable saving unchanged selection. Show previous status until confirmed update; stream reflects latest data.

#### ADM-04 — Admin Profile (`/admin/profile`)
- Same shared profile pattern; role `Admin`; logout confirmation. No role editing or admin creation controls.

### 3.5 UI components and states

Reusable widgets: branded logo, primary/secondary buttons, text/password/dropdown/multiline fields, status chip, filter chip, report list item, statistic tile, empty/error/loading states, avatar, stepper, confirmation dialog, modal status sheet, role-aware navigation shell. Use Material 3 native widgets (`Scaffold`, `AppBar`, `SafeArea`, `ListView`, `Card`, `TextFormField`, `FilledButton`, `NavigationBar`, `AlertDialog`, `showModalBottomSheet`). Prefer simple progress indicators over mandatory skeleton packages.

Required states: startup/auth loading, invalid form, invalid credentials, disabled/loading submit, empty list, no search results, report success/failure, status update success/failure, permission denied, connection error/retry, missing report, role-loading and missing profile, logout confirmation. Use UI state components and overlays rather than separate full screens for each.

### 3.6 Consistent mock content

Fictional identities: Andi Pratama (student A), Siti Rahma (student B), Admin Fasilitas. Example reports (owner/status): AC Ruang 201 Tidak Menyala (Andi, in_progress, Elektronik, Gedung A Ruang 201); Proyektor Tidak Berfungsi (Andi, submitted, Elektronik, Gedung B Ruang 103); Lampu Koridor Rusak (Andi, resolved, Kelistrikan, Gedung C Lantai 2); Kursi Kelas Rusak (Siti, submitted, Furnitur); Keran Toilet Bocor (Siti, in_progress, Sanitasi). Use coherent dates and descriptions, and derive counts from reports rather than hardcoding counters. Mock dataset is never uploaded automatically into production Firebase.

## 4. TECHNICAL REQUIREMENTS (TRD)

### 4.1 Stack and dependency policy

- Flutter stable SDK + bundled Dart, Android-only, Windows tooling. Use the installed compatible versions; do not invent or hardcode package versions without checking. Commit `pubspec.lock` for reproducibility. Record `flutter --version` in README.
- Material 3, Provider (`ChangeNotifier`, `MultiProvider`, `context.watch/read/select`), GoRouter (auth redirects), Firebase Core/Auth/Cloud Firestore, `intl` for dates. Use `flutter_test` and `integration_test` SDK packages. Optional Firebase CLI/FlutterFire CLI for setup and emulator/rules deployment. No additional architecture libraries unless justified.
- No React, React Native, Next.js, HTML/CSS/JS/Tailwind or WebView UI. Java/Kotlin/Gradle Android platform configuration generated by Flutter is normal; JS/TS may be used only for Firebase rules test tooling if chosen (not app implementation).
- Cloud Firestore free-tier-compatible usage: small dataset, avoid polling and excessive reads; no paid extension or Storage in MVP. Verify current quota/plan before enabling services. Android app requires internet permission in release manifest for Firebase. Do not request camera/location/storage permissions for text-only MVP.

### 4.2 Repository setup / Windows environment

First inspect (PowerShell):

```powershell
flutter --version
flutter doctor -v
dart --version
git --version
flutter devices
```

If tools are missing, explain the exact Windows installation steps and official links; ask before system changes. Android Studio can supply Android SDK/emulator, even though VS Code is used for coding. Check JDK and Gradle compatibility via installed Flutter guidance. Accept licenses if needed with user approval (`flutter doctor --android-licenses`). No requirement to install Antigravity IDE or CLI.

Only one owner initializes the Flutter project. If the selected repository root is empty of Flutter app files, and after confirming the target application ID, run from that root:

```powershell
flutter create --platforms=android --org com.fixcampus --project-name fixcampus .
flutter pub add provider go_router intl
flutter pub get
flutter run
```

The suggested generated Android application ID is `com.fixcampus.fixcampus`; inspect actual `applicationId` in `android/app/build.gradle.kts` or `build.gradle`. Keep this ID stable after Firebase registration. Existing valid Flutter projects are reused; do not recreate. If a starter project contains an old counter test, replace it with meaningful tests.

Later, in Firebase phase, add `firebase_core firebase_auth cloud_firestore` with `flutter pub add` (once by owner, not concurrently by each developer). Add SDK `integration_test` as dev dependency. Use a single dependency change owner to avoid lockfile conflicts.

### 4.3 Feature-first architecture and module ownership

Use a small, testable feature-first structure. The following is a proposed final tree, adapt only when necessary and document changes. Avoid empty placeholder abstractions, overly deep layering, or unrelated code in `main.dart`.

```text
fixcampus/
  android/
  lib/
    main.dart                         # bootstrap (member 4)
    app.dart                          # app composition / MultiProvider (4)
    firebase_options.dart             # generated by FlutterFire (1)
    core/
      constants/app_colors.dart       # shared tokens (4)
      constants/app_spacing.dart
      theme/app_theme.dart
      router/app_router.dart          # GoRouter, session redirects (4)
      utils/validators.dart
      utils/date_formatter.dart
      widgets/                        # shared controls/states/shell (4)
    features/
      auth/
        models/app_user.dart          # role enum, typed profile (1)
        data/auth_repository.dart     # interface (1)
        data/mock_auth_repository.dart
        data/firebase_auth_repository.dart
        providers/auth_provider.dart
        screens/splash_screen.dart
        screens/login_screen.dart
        screens/register_screen.dart
      reports/
        models/facility_report.dart    # status/category enums (3)
        data/report_repository.dart    # interface (3)
        data/mock_report_repository.dart
        data/firestore_report_repository.dart
        providers/report_provider.dart # shared data/state (3)
        widgets/                       # report components (3)
        screens/student/               # student UI (2)
          student_dashboard.dart
          create_report_screen.dart
          my_reports_screen.dart
        screens/shared/
          report_detail_screen.dart    # shared detail layout (3)
        screens/admin/                 # admin UI (3)
          admin_dashboard.dart
          all_reports_screen.dart
          admin_report_detail_screen.dart
      profile/
        screens/profile_screen.dart    # shared student/admin profile (2)
    dev/                               # mock data / development bootstrap, if needed
  test/                                # unit/widget tests per owner
  integration_test/                     # cross-role scenarios (4)
  docs/PROJECT_SPEC.md                  # copy of this spec
  docs/TEAM_TASKS.md
  docs/COURSE_MAPPING.md
  docs/TEST_RESULTS.md
  docs/DEMO_GUIDE.md
  firestore.rules                       # owner 1 with review from 3
  firestore.indexes.json
  firebase.json                         # generated/maintained configuration
  .gitignore
  pubspec.yaml
  pubspec.lock
  README.md
```

Data flow: Screen → Provider → Repository interface → Mock or Firebase implementation → stream/result → Provider → Screen. Widgets never write to Firestore directly. Domain models use Dart types and no UI dependencies; isolate Firestore conversion in data layer. Use dependency injection to test without Firebase. Scope subscriptions to active UID/role, cancel on logout/dispose, and avoid stale async updates from previous sessions.

### 4.4 Shared data and repository contracts (agree on Day 1)

`AppUser`: `uid: String`, `name: String`, `email: String`, `role: UserRole`, `createdAt: DateTime?`. Roles `student`, `admin`. Unknown role is an error, not a permissive default.

`FacilityReport`: `id: String`, `userId: String`, `title: String`, `category: ReportCategory`, `location: String`, `description: String`, `status: ReportStatus`, `createdAt: DateTime?`, `updatedAt: DateTime?`. ID is the Firestore document ID, not a redundant field. Enums encode canonical values from section 2. Dates nullable during server timestamp resolution. ReportDraft: title/category/location/description only; owner and status are determined by the repository from authenticated user and business defaults.

Suggested contract (adapt signatures in one agreed PR, not separately per developer):

```dart
abstract class AuthRepository {
  Stream<AppUser?> watchSession();
  Future<void> signIn({required String email, required String password});
  Future<void> register({required String name, required String email,
    required String password});
  Future<void> signOut();
}

abstract class ReportRepository {
  Stream<List<FacilityReport>> watchMyReports(String uid);
  Stream<List<FacilityReport>> watchAllReports();
  Future<String> createReport(ReportDraft draft);
  Future<void> updateStatus(String reportId, ReportStatus status);
}
```

Detail view can look up an ID in the currently authorized stream; if implementing a direct `watchReport(id)` method, enforce the same server-side rules and handle denied/not found. Optional reporter name lookup: admin may query `users/{uid}` for names, cache within admin session, and use UID fallback. Do not expose other student profiles to student users; do not copy email into every report.

### 4.5 Provider state management

AuthProvider: initializing/loading/ready/signed-out/error states, current `AppUser?`, sign-in/register/sign-out actions, error message, and Firebase auth/profile stream subscription. Avoid routing while registration profile write is in flight. On missing profile: show recovery/ retry or logout; never grant admin. For partial registration (Auth account exists but profile write failed), design idempotent student-only recovery: retry creating own student profile using validated name; do not overwrite existing profiles/roles. If retry is impossible, explain to the user and allow logout. Do not treat a successful Auth call alone as completed registration.

ReportProvider: one session-specific authorized list subscription; loading/data/empty/error, filters, counts, report submission/update in-flight state, error and retry. Derive statistics from unfiltered authorized list; filtering does not change total counts. Cancel old subscription and clear state on auth transition. Reuse a shared in-memory repository in mock phase across logins, but never display the prior user's data. Make busy flags safe with try/finally, and guard against stale async completion.

Use `ChangeNotifierProvider` / `ProxyProvider` or explicit auth-listener wiring with clear ownership; router must react to auth/role changes. No `notifyListeners()` after dispose, no navigation using unmounted context, dispose controllers/listeners. `context.watch`/`select` for rendering, `read` for actions. Use interfaces/fakes in tests.

### 4.6 GoRouter navigation

Public routes: `/splash`, `/login`, `/register`. Role routes listed in section 3.4. Unauthenticated users are redirected to login; logged-in students to student home, admins to admin home; deny wrong-role deep links and invalid routes safely. Register/login screens redirect authenticated users once profile is resolved. Use router refresh based on AuthProvider and avoid redirect loops. Preserve logical bottom-tab back behavior; use simple shell only if useful. Client route guards improve UX but are NOT security; Firestore rules enforce authorization.

### 4.7 Mock mode (temporary only)

Use mock repositories and explicit development configuration to build UI before Firebase. Demo accounts: `student@fixcampus.test` / `Demo123!` (Andi); `student2@fixcampus.test` / `Demo123!` (Siti); `admin@fixcampus.test` / `Demo123!`. These are fictional, local-only credentials; show a development-only mock indicator. Mock register always student, retain accounts/reports for current app run, and simulate role/ownership constraints and writes. Do not implement fake production login. Do not use the mock passwords for real Firebase accounts. Final release bootstraps actual Firebase, must not silently fall back to mock mode, and should exclude demo auth credentials and mock-only controls from release entrypoint. Preserve test fakes in tests/development files if safe. Verify release mode is Firebase-backed.

## 5. FIREBASE CLOUD BACKEND AND SECURITY

### 5.1 Setup and ownership

One team owner creates one shared Firebase project and grants named teammates only the access they actually need. Do not share Google passwords or private keys. Use the registered Android application ID consistently. Prefer a suitable nearby Firestore region after owner approval; location can be difficult to change. Do not create multiple Firebase projects per teammate. A local Firebase Emulator Suite can be used for automated testing without affecting live data.

With owner approval, set up official Firebase CLI (requires compatible Node.js) and FlutterFire CLI, sign in interactively, configure Android and verify generated files. Example commands (adapt to environment):

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutter pub add firebase_core firebase_auth cloud_firestore
flutterfire configure --platforms=android
```

If FlutterFire is not found, follow Dart global executables PATH setup on Windows. Use `firebase init firestore` only after confirming target project and preserve existing rules/index files. Enable Email/Password in Firebase Authentication, create Firestore in production/locked mode, then deploy reviewed rules and indexes after owner approval. Do not use open test-mode rules. `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in real bootstrap with `WidgetsFlutterBinding.ensureInitialized()`. Never manufacture `firebase_options.dart` or a project ID. Report the exact manual console step if permission is missing.

Create a real administrator by authorized owner in Firebase Authentication, then create `users/{actual UID}` via trusted console with `uid`, `name`, `email`, `role: admin`, `createdAt`. Client app cannot grant admin privileges. Create separate real student demo accounts using app registration. Use privately held, distinct strong passwords; do not put real credentials in docs, code or GitHub.

### 5.2 Firestore schema

**Collection `users/{uid}`** (document ID equals Firebase Auth UID):

| Field | Type | Constraints |
|---|---|---|
| uid | string | Equals document ID and auth UID on student creation |
| name | string | 2–80 characters |
| email | string | Matches authenticated email on creation |
| role | string | student/admin; student creation only through client |
| createdAt | timestamp | Server timestamp |

**Collection `reports/{reportId}`** (random Firestore document ID):

| Field | Type | Constraints |
|---|---|---|
| userId | string | Current student Auth UID; immutable |
| title | string | 5–100 characters |
| category | string | One canonical category key from §2.1 |
| location | string | 3–120 characters |
| description | string | 10–1000 characters |
| status | string | submitted/in_progress/resolved; submitted at creation |
| createdAt | timestamp | Server timestamp; immutable |
| updatedAt | timestamp | Server timestamp at creation and admin update |

No password, arbitrary role, base64 photo, private credentials or payment details in reports. Use typed serialization, `FieldValue.serverTimestamp()`, and generated document ID. For retry safety consider retaining a generated document reference per pending submission and reconciling uncertain writes rather than producing duplicate reports. A confirmed cloud write must be distinguishable from local pending writes where relevant; do not present unsynced writes as server-confirmed.

Queries:
- Student: `reports.where('userId', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots()`.
- Admin: `reports.orderBy('createdAt', descending: true).snapshots()`.
- Use a composite index for `userId ASC, createdAt DESC` if needed. Commit index definitions, e.g.:

```json
{
  "indexes": [
    {
      "collectionGroup": "reports",
      "queryScope": "COLLECTION",
      "fields": [
        {"fieldPath": "userId", "order": "ASCENDING"},
        {"fieldPath": "createdAt", "order": "DESCENDING"}
      ]
    }
  ],
  "fieldOverrides": []
}
```

- Firestore rules are NOT filters. Student query must include ownership restriction. Do not fetch the entire collection and hide others in the UI. Filter status/category locally for the small authorized data set. Cancel streams on role changes. Show error state if index is missing. Limit admin reporter lookups to needed UIDs and cache per session.

### 5.3 Baseline Firestore Security Rules

Implement a deny-by-default ruleset and test it against the actual schema and Firebase Emulator before deployment. The following is an intended baseline, not a ruleset already executed/verified. Refine after tests if necessary while preserving policy. Do not use broad `allow read, write: if request.auth != null` rules. No client deletion or role changes; trusted Firebase Console operations remain subject to IAM rather than client rules.

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function signedIn() {
      return request.auth != null;
    }
    function userExists() {
      return signedIn() && exists(/databases/$(database)/documents/users/$(request.auth.uid));
    }
    function hasRole(role) {
      return userExists() && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == role;
    }
    function isAdmin() { return hasRole('admin'); }
    function isStudent() { return hasRole('student'); }
    function validText(value, min, max) {
      return value is string && value.size() >= min && value.size() <= max;
    }
    function validStatus(status) {
      return status in ['submitted', 'in_progress', 'resolved'];
    }
    function validCategory(category) {
      return category in ['electronics', 'electrical', 'furniture',
        'cleanliness', 'sanitation', 'infrastructure', 'other'];
    }
    match /users/{uid} {
      allow create: if signedIn() && request.auth.uid == uid
        && request.resource.data.keys().hasAll(['uid','name','email','role','createdAt'])
        && request.resource.data.keys().hasOnly(['uid','name','email','role','createdAt'])
        && request.resource.data.uid == uid
        && validText(request.resource.data.name, 2, 80)
        && request.resource.data.email is string
        && request.resource.data.email == request.auth.token.email
        && request.resource.data.role == 'student'
        && request.resource.data.createdAt == request.time;
      allow read: if signedIn() && (request.auth.uid == uid || isAdmin());
      allow update, delete: if false;
    }
    match /reports/{reportId} {
      allow create: if isStudent()
        && request.resource.data.keys().hasAll(['userId','title','category','location','description','status','createdAt','updatedAt'])
        && request.resource.data.keys().hasOnly(['userId','title','category','location','description','status','createdAt','updatedAt'])
        && request.resource.data.userId == request.auth.uid
        && validText(request.resource.data.title, 5, 100)
        && validCategory(request.resource.data.category)
        && validText(request.resource.data.location, 3, 120)
        && validText(request.resource.data.description, 10, 1000)
        && request.resource.data.status == 'submitted'
        && request.resource.data.createdAt == request.time
        && request.resource.data.updatedAt == request.time;
      allow read: if isAdmin() || (isStudent() && resource.data.userId == request.auth.uid);
      allow update: if isAdmin()
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status','updatedAt'])
        && validStatus(request.resource.data.status)
        && request.resource.data.updatedAt == request.time;
      allow delete: if false;
    }
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

Rules validate length/type/role/owner/keys and server time; UI validators also trim input. Client-side profile updates are intentionally disabled in MVP. If optional profile edits are later approved, restrict changed fields explicitly, never role/uid/email. Test direct unauthorized API operations, not just hidden buttons. Do not deploy until rules tests and owner review pass. Suggested approved deployment command: `firebase deploy --only firestore:rules,firestore:indexes --project <confirmed-project-id>`.

### 5.4 Privacy and production integrity

- Do not commit service-account JSON, real passwords, signing keystore, `key.properties`, private environment secrets, or personal test data. Firebase client config contains non-secret project identifiers and may be committed if team policy permits; security depends on restrictive rules, not hiding the API key. Apply appropriate API restrictions where relevant without breaking Firebase.
- Store only minimal student data. No NIM, phone number or location permission required. All class demo data fictional. Do not claim deployment to a university's real operations without institutional permission.
- Handle permissions, offline state, timeouts and account switching safely. Firebase persistence may display cached data; clear prior account UI state and use an appropriate cache policy for a shared device. Never show stale private data to a different signed-in account. On logout cancel subscriptions, clear model/filter state, and prevent old async callbacks from repopulating it.
- Add `android.permission.INTERNET` to main release manifest if needed. Review exported components, debug-only flags and logs. No unnecessary Android permissions.

## 6. GITHUB AND FOUR-PERSON TEAM EXECUTION PLAN

### 6.1 One repository, genuine contributions

Use one shared repository named `fixcampus`; team owner creates it or reuses the existing one. Each developer clones the same repository, uses their own GitHub account and Git author identity, and reviews their own AI-assisted work. Do not create four unrelated projects. If a repository is already configured, inspect it before making changes. Maintain `main` as stable demo/release and `develop` for integration. Branches below are work areas, not permission to edit all other modules.

| Member | Primary ownership / branch | Deliverables and tests |
|---|---|---|
| 1 — Auth & Security | `feature/auth`; auth feature, Firebase project setup, profile provisioning, security rules | Splash/login/register, AuthRepository/Provider, Firebase Auth, role loading, account recovery, rules, auth and negative security tests |
| 2 — Student Experience | `feature/student`; student screens and shared profile | Dashboard, create report form, own report list/filter, profile/logout UI, student form and widget tests; coordinate shared detail with 3 |
| 3 — Reports & Admin | `feature/admin-reports`; reports models/repositories/provider/widgets/admin/detail | Mock + Firestore reports, status/category enums, admin dashboard/list/search/update, shared detail, report unit tests and integration with 2 |
| 4 — Foundation & Integration | `feature/integration-testing`; app bootstrap, theme, core widgets, navigation, QA/release | Project scaffold and dependency setup, shared design system, GoRouter, Provider composition, cross-role integration, CI if feasible, APK signing/build and test evidence |

Member 4 establishes shared scaffold first (short task, merged immediately); members 1 and 3 define contracts on Day 1; member 2 can develop against agreed fakes without waiting for Firebase. Every member owns real code and tests, not only documentation. Member 4 is not solely responsible for testing everyone else's code. Avoid concurrent modifications to `pubspec.yaml`, `app.dart`, shared models or routes; designated owner merges agreed changes. Shared UI detail is maintained by 3, profile by 2, core tokens by 4. All four review dependencies and interfaces.

### 6.2 Branching and commits

- Initial owner sets up `main`, `develop`, then merges agreed foundation into `develop`; only after that do teammates branch. Create new short-lived branches from latest develop as needed, e.g. `feature/auth-firebase`. Do not reset or overwrite teammate changes. Avoid generated APKs and build folders in Git history.
- Before beginning a task, inspect `git status`, `git branch --show-current` and latest changes. No silent branch switching when working tree is dirty. Antigravity Software Engineering layout may use a separate Git worktree; confirm which folder/branch it edits, and ensure VS Code opens the same worktree when reviewing. If using direct project folder, verify branch there.
- Suggested commands for a fresh clone (replace URL and branch with actual values):

```powershell
git clone <REPOSITORY_URL>
cd fixcampus
git switch develop
git pull --ff-only origin develop
git switch -c feature/student
# edit, review, format, test
git status
git diff
git add <reviewed-files>
git commit -m "feat(student): implement report form"
git push -u origin feature/student
```

Open Pull Request to develop; another member reviews and tests; merge after approval. Synchronize changes daily, resolve conflicts with owners, run analysis/tests after integration. Prefer merge or squash based on team policy while retaining genuine contributor attribution; no fabricated dates, commits or identities. Never force push shared branches. Protect main where repository plan/permissions support it; otherwise agree not to push directly. Release PR develop → main and tag `v1.0.0` after verification and owner approval.

Commit examples: `chore: initialize Flutter Android project`, `feat(auth): add registration and role loading`, `feat(student): implement report submission form`, `feat(reports): add Firestore streams`, `feat(admin): implement status update`, `test(security): deny cross-user reads`, `fix(router): clear stale session state`, `docs: document demo workflow`. Commit after logical work, not a single end-of-week dump. Do not fabricate commit quotas or historical work. Record contribution via real PRs/issues and review discussions.

### 6.3 Repository quality and docs

README: problem, features, stack, setup prerequisites, exact SDK version, run instructions, Firebase setup and real demo account creation instructions (no passwords), test commands, architecture, screenshots only if actually captured, APK distribution instructions, contributors. `docs/PROJECT_SPEC.md` holds this spec (copy only if needed); `TEAM_TASKS.md` records ownership and real issue IDs/PRs; `COURSE_MAPPING.md` holds actual syllabus mapping; `TEST_RESULTS.md` records pass/fail/not run with environment and date; `DEMO_GUIDE.md` holds demo sequence. These are not a formal academic report.

Optional simple GitHub Actions workflow on PRs if time permits: Flutter SDK version matching team, `flutter pub get`, formatting check, `flutter analyze`, `flutter test`. No live secrets for CI unit tests; use fakes. Do not claim CI is running unless actual results exist. CI is not a mandatory paid feature.

## 7. SEVEN-DAY IMPLEMENTATION ROADMAP

Schedule is a target, not a guarantee. Prioritize end-to-end cloud flow before polishing extras. Run daily integration, not only on Day 5. Use this document for all four agent sessions; each prompt specifies the current owner and module.

| Day | Member 1 | Member 2 | Member 3 | Member 4 | Integration checkpoint |
|---|---|---|---|---|---|
| 1 | Auth/profile contract, Firebase project prep | Student UX plan and dashboard mock | Report contract, enums/mock data | Shared repo scaffold, design tokens, router/provider wiring | Same project runs; contracts agreed |
| 2 | Mock + real auth UI/logic setup | Dashboard and form | Mock report provider/repo, admin layout | Shared controls, routing, review | Both roles navigate with mock data |
| 3 | Real Firebase Auth, registration/profile | Own reports, profile, detail integration | Firestore CRUD (CRU), admin list/detail | Session wiring and initial tests | Student can submit/read a real cloud report |
| 4 | Rules/index setup, negative security checks | Filters/error states and student integration | Admin update, live streams/counts | Cross-role integration | Admin update visible to student |
| 5 | Fix auth/rules issues | Responsive/accessibility polish | Query/status/error handling | Merge and regression, dependency freeze | All P0 features work on develop |
| 6 | Security retest | Widget/manual tests | Repository/provider tests | Integration tests, signed release candidate | Tests and physical-device checks |
| 7 | Verify demo accounts | Student demo rehearsal | Admin demo rehearsal | Final APK, release PR/tag, evidence | Working APK and presentation ready |

### 7.1 Agent execution phases and gates

**Phase A — Foundation (member 4 with contracts from 1/3):** inspect environment and repo, approve plan, scaffold project, design tokens, route map, repository interfaces, minimal app boot, fakes and shared ownership docs. Run `flutter analyze` and smoke test. Merge foundation into develop after review. Do not implement whole application under one author's identity.

**Phase B — UI & mock flows (parallel):** members 1/2/3 implement their own 12-screen logical experiences, mock session/reports and reusable widgets; member 4 integrates. Check both accounts and report status propagation within the same app session. UI review directly on Android; no Figma. Freeze basic design before optional enhancements.

**Phase C — Cloud integration (parallel):** use real Firebase Authentication and Firestore, provision admin safely, implement security rules/index, swap mock repositories with Firebase-backed ones. Confirm two different student accounts cannot read each other's data. Ensure at least one report survives app restart and admin changes appear on another device/session. Stop only for missing cloud access, explicit approval or real blockers; explain next manual step.

**Phase D — QA & stabilization:** static analysis, meaningful automated tests, rule tests, manual device verification, responsive UI and connectivity handling. Fix P0/P1 bugs before optional features. Update real test evidence and course mapping. Remove dev-only login and mock indicators from release configuration. No unnecessary dependency upgrades at last minute.

**Phase E — Deployment:** verify release signing and internet permission, build APK, install/test on Android, verify actual Firebase backend and role security; release PR/tag with permission. Prepare demo and known limitations. Do not say final APK is complete if build/install/security verification failed.

## 8. TESTING, QUALITY ASSURANCE AND ACCEPTANCE

Use Flutter unit, widget, integration and Firebase Rules tests. Each test must exercise real behavior, not only assert that a widget exists. Separate fakes from production. Where environment cannot run a test, mark NOT RUN and state why, never fabricate PASS.

### 8.1 Automated unit/widget tests (minimum meaningful suite)

| ID | Test | Expected |
|---|---|---|
| U01 | Email, password, name and report validation | Reject blank/invalid/overlong fields; accept valid data |
| U02 | Status and category serialization | Exact canonical values, safe unknown-value handling |
| U03 | Report filters and summary counts | Combined filters correct, totals from unfiltered authorized list |
| U04 | Provider loading/error and duplicate submission | Busy state clears on success/failure; no concurrent duplicate request |
| U05 | Account changes | Old subscriptions canceled, prior user state cleared |
| U06 | Mock repository cross-role workflow | Student creation, admin update, student sees change |
| W01 | Login/register forms | Validation, password visibility, loading and navigation |
| W02 | Student report form | Required fields, category selection, feedback |
| W03 | Report list states | Loading, empty, error/retry, filter results |
| W04 | Status/detail widgets | Correct label/stepper; student has no status edit |
| W05 | Admin status sheet | Cancel/save, unchanged disabled, error feedback |
| W06 | Responsive/semantics smoke | No overflow at small viewport and larger text; meaningful labels |
| W07 | Role redirects | No wrong-role screen during startup, logout or deep link |

### 8.2 Firebase security test matrix

Prefer emulator-based repeatable tests using Firebase Emulator Suite and official rules-unit-testing tooling; if unavailable, do not substitute UI-only security claims. Rules simulator can provide additional evidence. Seed users/reports via privileged test context, never weaken rules to seed through ordinary client.

| ID | Actor/action | Result |
|---|---|---|
| S01 | Anonymous read/write users/reports | DENY |
| S02 | Student create own profile as student | ALLOW |
| S03 | Student create profile with admin role or another UID | DENY |
| S04 | Student change own role or other profile | DENY |
| S05 | Student read own report and owned-query | ALLOW |
| S06 | Student direct read another student's report | DENY |
| S07 | Student query all reports without owner filter | DENY |
| S08 | Student valid create with own UID, submitted and server time | ALLOW |
| S09 | Student create spoofed UID/status/extra fields/bad type | DENY |
| S10 | Student update status/delete report | DENY |
| S11 | Admin read all reports and reporter profile | ALLOW |
| S12 | Admin update valid status and updatedAt only | ALLOW |
| S13 | Admin update owner/content/createdAt or invalid status | DENY |
| S14 | Admin delete report or client create report | DENY |
| S15 | Authenticated account missing valid profile/role access reports | DENY |
| S16 | Student read another student's profile | DENY |

### 8.3 Integration and manual device tests

- E01 Fresh install opens splash then login; valid registration creates Firebase Auth user and Firestore student profile. Session restores after app restart.
- E02 Student A submits valid report, receives confirmed result, sees it in own list; verify document in cloud. Invalid form shows errors and network failure retains draft.
- E03 Student B cannot view Student A report or access admin routes. Test both UI and direct backend denial (see S matrix).
- E04 Admin logs in, opens new report, changes Diterima → Diproses → Selesai. Only status/updatedAt changed. Dashboard counts update.
- E05 Student A sees updated status in realtime on another device/session, and after restart. No mock repository or hardcoded statistics.
- E06 Filters/search/profile/logout work. Switch accounts repeatedly; prior account data does not leak.
- E07 Test unavailable network, permission-denied, missing-profile, empty lists and retry. No false confirmed success on pending write.
- E08 Test Android small viewport, keyboard, larger text, back button, scrolling, status bar/safe area. No clipping or crash.
- E09 Install actual release APK on physical Android, test real Firebase network access, verify package/version and main workflow. If only emulator is available, record physical-device test as NOT RUN and request teammate verification before submission.

Commands (PowerShell, root):

```powershell
flutter pub get
dart format lib test integration_test
flutter analyze
flutter test
flutter devices
flutter test integration_test -d <DEVICE_ID>
```

Only include existing directories in format commands. Use `dart format --output=none --set-exit-if-changed ...` for CI if desired. Integration tests need `integration_test` setup and device; execute against emulator/test environment as appropriate. For rules tests, record exact command chosen by team and output. Do not run destructive tests against real user data. Store test evidence as ID, expected, actual, result, device/environment, date, and related commit/PR. Fix all compile/static-analysis errors and critical warnings; document any remaining non-blocking lint with rationale.

### 8.4 Definition of done (release blockers)

- [ ] Android Flutter/Dart app, no WebView implementation; consistent Material 3 UI.
- [ ] All 12 logical screens implemented with shared widgets where sensible; no dead controls or unfinished placeholders on main flow.
- [ ] Student register/login/logout and admin login/logout with real Firebase Authentication.
- [ ] Real Firestore persistence, report creation, owned list/detail, admin list and status update; changes visible across sessions/devices.
- [ ] Role-aware navigation and tested Firestore rules enforce ownership, deny cross-account access, deny self-promotion, and restrict writes.
- [ ] Provider state management visible in source and demonstrated by loading/error/live updates.
- [ ] Error, empty, loading and success feedback; no duplicate submissions; no stale account data.
- [ ] Actual format/analyze/test results recorded; P0 test failures resolved; manual Android verification recorded.
- [ ] APK built and install-tested, real Firebase mode, no mock credential shortcuts, no private keys in repo.
- [ ] Single shared repository, real reviewed contributions from all four developers; README, course mapping and demo guide available.
- [ ] Final scope and remaining noncritical limitations disclosed; release approved by team.

## 9. APK RELEASE AND DELIVERY

Use Android APK, not merely a source ZIP or web preview. Confirm application label `FixCampus`, application ID, launcher icon, version (e.g. `1.0.0+1` in `pubspec.yaml`), stable release config and actual Android compatibility. Follow installed Flutter/Gradle version guidance for SDK settings instead of arbitrary version pins. Use release entrypoint that initializes Firebase and cannot silently use mock mode.

For professional signing, create a dedicated team release keystore using official Android/Flutter signing instructions, only after owner approval. Keep `.jks` and signing passwords outside Git, backed up securely by owner. Set `android/key.properties` and Gradle signing configuration compatible with the existing Kotlin DSL or Groovy build file; add secret paths to `.gitignore`. Do not print password or commit it. If course accepts a locally debug-signed release for demo only, explicitly disclose signing limitation; do not label it production-signed. Target a proper dedicated release signature where possible.

Final verification commands:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Expected standard universal APK path after successful build:

`build/app/outputs/flutter-apk/app-release.apk`

Use universal APK for convenient course submission. Optionally use `--split-per-abi` if size is an issue; not required. Install on approved device with `flutter install --release -d <DEVICE_ID>` if supported for installed SDK, or `adb install -r <actual-apk-path>` (handle signing conflicts without deleting device data automatically). Inspect actual file existence/size and verify signing if Android build tools available. Record SHA-256 with PowerShell `Get-FileHash <actual-apk-path> -Algorithm SHA256` and build commit, app version, test device. Copy or attach APK to approved distribution location/GitHub Release only with owner permission. Do not commit large binary into source history. Do not publish Play Store or upload publicly without approval.

## 10. LIVE PRESENTATION PLAN (WEEK 16)

Target 5–7 minutes; adapt to lecturer's actual allotted time. Prepare two physical devices or emulator + phone where possible, with real Firebase student/admin sessions and stable Wi-Fi; prepare offline presentation evidence as backup (do not present recorded footage as live). Use fictional demo reports and private real test account passwords. No formal report required.

| Time | Presenter / action |
|---|---|
| 0:00–0:45 | Explain problem, FixCampus solution, scope, role separation |
| 0:45–1:30 | Member 1 shows real auth and role routing; no public admin registration |
| 1:30–2:30 | Member 2 creates report as student, validates form, opens owned list |
| 2:30–3:45 | Member 3 opens admin queue, changes status, shows student receives latest status |
| 3:45–5:00 | Show Firestore actual documents, security test denial, Provider architecture/state |
| 5:00–6:30 | Member 4 shows GitHub PRs/contributions, actual test results, installed release APK |
| 6:30–7:00 | Explain limitations and optional future features; Q&A transition |

All four should be able to explain: difference between authentication and authorization; role/owner-based rules; `ChangeNotifier` and state flow; Firestore streams and query constraints; repository separation; why no delete/photos/maps in MVP; Git PR workflow; unit/widget/integration testing; difference between debug run and signed release APK. Do not fabricate how the app was made or who contributed.

## 11. ANTIGRAVITY HANDOFF AND AGENT USAGE

### 11.1 Starting in the standalone App (for the user)

1. Install/launch Google Antigravity **App** and sign in normally. Do not install its IDE or CLI for this workflow. Use VS Code separately for code inspection/editing.
2. Create/open a Project pointing to the existing shared repository folder, or a new intended project folder if the repository has not been made. Do not create multiple nested projects. If the project already exists, clone it before creating any new Flutter scaffold. In settings, use a software-engineering layout if available and useful; the labels may vary by version. Confirm actual working folder/worktree and branch.
3. Place this Markdown file in the root of the selected folder, or attach it to the conversation if supported. Prefer one copy inside the project so every teammate can reference the same version. After agreement, it can be renamed/copied to `docs/PROJECT_SPEC.md` by the repo owner.
4. Paste the initial message below into the App conversation. Review environment findings and approve the implementation plan. Run emulator via Android Studio or connect Android phone with USB debugging; `flutter devices` should list it. Open the same code folder in VS Code.
5. After foundation is merged, each teammate clones the same repo, opens it in their own Antigravity App and uses the same specification with their assigned branch/module. Do not ask all four agents to implement the entire spec independently. Review diffs, test, and make genuine commits.

### 11.2 Initial message to paste (one file is the full specification)

> Read the entire `FixCampus_MASTER_REQUIREMENTS.md` file in the selected project folder (or the attached file). Treat it as the complete master specification for FixCampus. I am using Google Antigravity standalone desktop App on Windows and VS Code, with Flutter and Dart. No Figma, Antigravity IDE, Antigravity CLI, web stack or paid design service is required. Inspect my actual folder, Git status/branch, Flutter and Android environment, then produce a practical implementation plan for the full seven-day project. Start with Phase A, and implement the approved foundation directly in the actual project files. Respect the four-member shared-repository ownership plan; do not implement the other members' entire modules or push/merge without my approval. Use the specified visual design, features, Firebase, Provider, GoRouter, security, testing and APK requirements. Ask only for genuinely missing access or decisions. Explain in Bahasa Indonesia, run real verification commands, and disclose anything not verified. Do not stop at a textual proposal once the implementation plan is approved.

If the file was placed in `docs/PROJECT_SPEC.md`, use that path instead in the message. If attachment import is unavailable, placing it in the selected project folder is sufficient when the agent has file access.

### 11.3 Reusable continuation messages (included here; no other prompt file needed)

**Member 1:** Read the master spec and current repository contracts. Work only on `feature/auth` or my approved auth branch. Implement assigned auth/profile/rules work for the current phase, using actual Firebase only after owner setup. Test and report changes. Coordinate shared interfaces instead of modifying other owners' files silently.

**Member 2:** Read the master spec, existing theme and report/auth contracts. Work only on `feature/student` or my approved student branch. Implement assigned student screens and shared profile with functional form and states. Reuse providers and components. Test, inspect Android UI, and report changes without rewriting backend or router.

**Member 3:** Read the master spec and existing contracts. Work only on `feature/admin-reports` or my approved reports branch. Implement report models, repositories, provider, shared report detail and admin experience, using agreed mock then Firebase phase. Verify status propagation and security compatibility. Test and report changes.

**Member 4:** Read master spec and current PRs/branches. Work only on `feature/integration-testing` or approved foundation/integration branch. Implement shared theme, app composition, routing, Provider wiring, cross-role tests and release tasks. Review/merge only with owner approval. Verify actual APK, disclose untested scenarios, and prepare demo evidence.

**Phase progression:** Read master spec and inspect actual repository, current branch and test results. Continue with the next authorized phase for my assigned module. Fix blocking issues before proceeding, keep prior working features, and report real commands and results. Do not re-create the project or introduce out-of-scope features.

### 11.4 Required agent completion report for each task

Return a concise report in Bahasa Indonesia with: (1) scope implemented and owner/branch; (2) files added/changed; (3) commands actually executed and pass/fail/not-run results; (4) UI/runtime evidence if captured; (5) Firebase/Git actions actually performed and any pending manual steps; (6) bugs, risks and deviations from spec; (7) next proposed task and acceptance criteria. Do not claim success based on generated code alone.

## 12. OFFICIAL REFERENCE LINKS

Use current official docs for tooling-specific changes and compatible versions. These links support the proposed workflow; they are not evidence that the user's own environment is configured.

- Google Antigravity App and Projects: https://antigravity.google/ and https://antigravity.google/docs/projects
- Antigravity settings / project permissions: https://antigravity.google/docs/settings
- Flutter installation: https://docs.flutter.dev/install
- Flutter Android setup: https://docs.flutter.dev/platform-integration/android/setup
- Flutter Firebase integration: https://firebase.google.com/docs/flutter/setup
- Firebase Authentication for Flutter: https://firebase.google.com/docs/auth/flutter/start
- Firestore quickstart: https://firebase.google.com/docs/firestore/quickstart
- Firestore Security Rules: https://firebase.google.com/docs/firestore/security/get-started
- Firestore role-based access: https://firebase.google.com/docs/firestore/solutions/role-based-access
- Firebase Emulator Suite: https://firebase.google.com/docs/emulator-suite
- Provider: https://pub.dev/packages/provider
- GoRouter: https://pub.dev/packages/go_router
- Flutter testing: https://docs.flutter.dev/testing/overview
- Flutter Android release/signing: https://docs.flutter.dev/deployment/android
- GitHub pull requests: https://docs.github.com/en/pull-requests

## 13. ASSUMPTIONS, LIMITATIONS AND CHANGE CONTROL

This specification consolidates the previously discussed requirements and deliberately makes several implementation decisions: blue/light Material 3 design, 12 logical screens, text-only reports, student-only public registration, admin provisioned by owner, read-only profiles, no deletion, simple category/status filters, Provider/GoRouter, initial mock-to-Firebase development, one project, and a seven-day MVP. Validation lengths, category machine keys, status regression behavior, proposed package ID, route names and detailed file ownership are proposed engineering defaults; the team may revise them through an agreed change and update this file. Maintain backward compatibility or migrate data carefully if changing canonical keys. No paid tools or services are assumed.

Unknowns: actual course meetings 1–11 content, installed SDK versions, repository URL/permissions, Firebase project ID/access/plan, exact Android target device, release signing details and actual Antigravity permissions. Inspect and obtain these during implementation. No code, Firebase project, tests or APK is claimed to have been created by this specification. The sample rules and code contracts require real testing. Completion is conditional on real environment, access, team skill and successful integration; seven days is the target, not a guarantee.

**Final success condition:** a real, installable Android Flutter/Dart APK that allows a student to report campus damage, stores it securely in Cloud Firestore, allows an authorized administrator to update the status, and lets the student see that status, with Provider, tested authorization, professional UI and authentic four-person GitHub collaboration.

---
END OF MASTER SPECIFICATION
