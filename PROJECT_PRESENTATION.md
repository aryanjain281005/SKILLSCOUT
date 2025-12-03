# SKILLSCOUT - Project Presentation Guide
## Professional Service Marketplace Mobile Application

---

# 📱 PROJECT OVERVIEW

## What is SKILLSCOUT?
SKILLSCOUT is a **mobile application** that connects **clients** (people who need services) with **service providers** (skilled professionals). Think of it like Uber, but for any kind of service - plumbers, electricians, tutors, photographers, etc.

## Problem Statement
- Finding reliable local service providers is difficult
- No centralized platform to compare services and prices
- Lack of verified reviews and ratings
- Difficult to book and track service appointments

## Solution
A mobile app where:
- **Clients** can search, book, and review services
- **Service Providers** can list their services, manage bookings, and earn money
- Both can communicate through in-app chat

---

# 🛠️ TECHNOLOGIES USED

## 1. Frontend (Mobile App)

### Flutter Framework
| Aspect | Details |
|--------|---------|
| **What is it?** | Google's UI toolkit for building natively compiled applications |
| **Language** | Dart programming language |
| **Version** | Flutter 3.10+ with Dart SDK ^3.10.1 |
| **Why chosen?** | Single codebase for Android & iOS, fast development, beautiful UI |

### Key Flutter Packages Used:

| Package | Purpose | Why We Used It |
|---------|---------|----------------|
| `provider` | State Management | To manage app data across screens |
| `google_fonts` | Typography | Beautiful custom fonts (Poppins) |
| `flutter_animate` | Animations | Smooth UI animations |
| `fl_chart` | Charts/Graphs | Income analytics visualization |
| `image_picker` | Image Upload | Profile photos, service images |
| `cached_network_image` | Image Caching | Fast image loading |
| `table_calendar` | Calendar Widget | Booking date selection |
| `lottie` | Lottie Animations | Loading animations |
| `intl` | Internationalization | Date/currency formatting |
| `google_generative_ai` | AI Features | AI-powered recommendations |
| `flutter_local_notifications` | Notifications | Push notifications |

---

## 2. Backend (Database & Authentication)

### Supabase (Backend-as-a-Service)
| Aspect | Details |
|--------|---------|
| **What is it?** | Open-source Firebase alternative |
| **Database** | PostgreSQL (Relational Database) |
| **Authentication** | Email/Password, OTP (One-Time Password) |
| **Real-time** | Live data synchronization |
| **Storage** | Image/file storage |
| **Why chosen?** | Free tier, easy setup, real-time features |

### Database Tables:
```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   profiles  │    │  services   │    │  bookings   │
├─────────────┤    ├─────────────┤    ├─────────────┤
│ id          │    │ id          │    │ id          │
│ email       │◄───│ provider_id │    │ service_id  │
│ name        │    │ title       │    │ client_id   │
│ role        │    │ description │    │ provider_id │
│ phone       │    │ price       │    │ status      │
│ avatar_url  │    │ category    │    │ date/time   │
└─────────────┘    │ rating      │    │ price       │
                   └─────────────┘    └─────────────┘
                   
┌─────────────┐    ┌─────────────┐
│   reviews   │    │  messages   │
├─────────────┤    ├─────────────┤
│ id          │    │ id          │
│ booking_id  │    │ sender_id   │
│ rating      │    │ receiver_id │
│ comment     │    │ content     │
│ user_id     │    │ timestamp   │
└─────────────┘    └─────────────┘
```

---

# 📁 PROJECT STRUCTURE

```
local_skill_hub/
│
├── 📂 lib/                          # Main source code folder
│   │
│   ├── 📄 main.dart                 # App entry point (starts the app)
│   │
│   ├── 📂 core/                     # Core configurations
│   │   ├── constants/               # App constants (colors, URLs)
│   │   │   └── supabase_constants.dart  # Database connection settings
│   │   ├── theme/                   # App theme (colors, styles)
│   │   │   └── app_theme.dart       # Material 3 theme configuration
│   │   └── widgets/                 # Reusable UI components
│   │       └── animated_widgets.dart # Animation utilities
│   │
│   ├── 📂 models/                   # Data Models (Data structure classes)
│   │   ├── user_profile.dart        # User data structure
│   │   ├── service.dart             # Service data structure
│   │   ├── booking.dart             # Booking data structure
│   │   ├── review.dart              # Review data structure
│   │   ├── message.dart             # Chat message structure
│   │   └── notification.dart        # Notification structure
│   │
│   ├── 📂 providers/                # State Management (Provider pattern)
│   │   ├── auth_provider.dart       # Login/logout state
│   │   ├── booking_provider.dart    # Booking management state
│   │   └── service_provider.dart    # Services listing state
│   │
│   ├── 📂 services/                 # Business Logic & API calls
│   │   ├── auth_service.dart        # Authentication logic
│   │   ├── supabase_service.dart    # Database operations
│   │   ├── booking_service.dart     # Booking CRUD operations
│   │   ├── service_service.dart     # Service CRUD operations
│   │   ├── review_service.dart      # Review operations
│   │   ├── chat_service.dart        # Messaging logic
│   │   ├── notification_service.dart # Notifications
│   │   └── otp_service.dart         # OTP verification
│   │
│   ├── 📂 screens/                  # UI Screens
│   │   │
│   │   ├── 📂 auth/                 # Authentication screens
│   │   │   ├── splash_screen.dart   # App loading screen
│   │   │   ├── login_screen.dart    # Email login
│   │   │   ├── signup_screen.dart   # User registration
│   │   │   └── phone_login_screen.dart # OTP login
│   │   │
│   │   ├── 📂 client/               # Client (User) screens
│   │   │   ├── new_client_home_screen.dart    # Client dashboard
│   │   │   ├── client_profile_screen.dart     # Profile management
│   │   │   └── ai_provider_recommendation_screen.dart # AI recommendations
│   │   │
│   │   ├── 📂 provider/             # Service Provider screens
│   │   │   ├── new_provider_home_screen.dart  # Provider dashboard
│   │   │   ├── create_service_screen.dart     # Add new service
│   │   │   ├── manage_services_screen.dart    # Edit services
│   │   │   └── enhanced_income_analytics_screen.dart # Earnings charts
│   │   │
│   │   └── 📂 shared/               # Shared screens (both roles)
│   │       ├── search_screen.dart       # Search services
│   │       ├── service_detail_screen.dart # Service details
│   │       ├── provider_detail_screen.dart # Provider profile
│   │       ├── active_booking_screen.dart  # Current bookings
│   │       ├── chat_screen.dart          # Messaging
│   │       ├── review_screen.dart        # View reviews
│   │       ├── submit_review_screen.dart # Write review
│   │       ├── leaderboard_screen.dart   # Top providers
│   │       └── profile_screen.dart       # User profile
│   │
│   └── 📂 widgets/                  # Reusable UI Components
│       └── (custom widgets)
│
├── 📂 android/                      # Android-specific configuration
│   └── app/src/main/AndroidManifest.xml # App permissions
│
├── 📂 assets/                       # Static files
│   ├── images/                      # Image assets
│   │   └── app_icon.png            # App icon
│   └── animations/                  # Lottie animations
│
├── 📄 pubspec.yaml                  # Project configuration & dependencies
└── 📄 README.md                     # Project documentation
```

---

# 🏗️ ARCHITECTURE PATTERN

## Provider Pattern (State Management)

```
┌─────────────────────────────────────────────────────────────┐
│                        UI LAYER                              │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │
│  │   Screens   │  │   Widgets   │  │  Components │          │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘          │
│         │                │                │                  │
│         └────────────────┼────────────────┘                  │
│                          ▼                                   │
├─────────────────────────────────────────────────────────────┤
│                    PROVIDER LAYER                            │
│  ┌──────────────────┐  ┌──────────────────┐                 │
│  │  AuthProvider    │  │ BookingProvider  │                 │
│  │  (Login state)   │  │ (Booking state)  │                 │
│  └────────┬─────────┘  └────────┬─────────┘                 │
│           │                     │                            │
│           └──────────┬──────────┘                            │
│                      ▼                                       │
├─────────────────────────────────────────────────────────────┤
│                   SERVICE LAYER                              │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │
│  │ AuthService │  │BookingService│ │ ChatService │          │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘          │
│         │                │                │                  │
│         └────────────────┼────────────────┘                  │
│                          ▼                                   │
├─────────────────────────────────────────────────────────────┤
│                   DATABASE LAYER                             │
│              ┌─────────────────────┐                        │
│              │  Supabase (Backend) │                        │
│              │  - PostgreSQL DB    │                        │
│              │  - Authentication   │                        │
│              │  - Real-time        │                        │
│              └─────────────────────┘                        │
└─────────────────────────────────────────────────────────────┘
```

---

# 🔐 KEY FEATURES

## 1. Authentication System
- **Email/Password Login** - Traditional login
- **OTP (Phone) Login** - Mobile number verification
- **Role-based Access** - Client vs Provider views
- **Session Management** - Auto-login on app restart

## 2. For Clients (Service Seekers)
- Browse service categories
- Search for services
- View provider profiles & reviews
- Book services with date/time selection
- Real-time booking status updates
- Chat with providers
- Submit reviews after service completion
- AI-powered provider recommendations

## 3. For Providers (Service Givers)
- Create and manage service listings
- Accept/reject booking requests
- View earnings and analytics
- Income charts with fl_chart
- Chat with clients
- View their reviews and ratings
- Performance dashboard

## 4. Common Features
- Real-time chat messaging
- Push notifications
- Profile management
- Booking history
- Leaderboard of top providers
- Review and rating system

---

# 💾 DATA FLOW EXAMPLE

## Booking a Service:

```
┌─────────┐     ┌─────────────┐     ┌─────────────┐     ┌──────────┐
│ Client  │────▶│ Book Button │────▶│  Provider   │────▶│ Database │
│ Screen  │     │   Clicked   │     │ (Provider)  │     │ (Supabase)│
└─────────┘     └─────────────┘     └─────────────┘     └──────────┘
                                            │                 │
     ┌──────────────────────────────────────┘                 │
     ▼                                                        │
┌─────────────┐     ┌─────────────┐     ┌─────────────┐       │
│  Booking    │────▶│  Service    │────▶│   Insert    │◀──────┘
│  Provider   │     │  (API call) │     │   Booking   │
└─────────────┘     └─────────────┘     └─────────────┘
                                               │
     ┌─────────────────────────────────────────┘
     ▼
┌─────────────┐     ┌─────────────┐
│  UI Update  │◀────│  Real-time  │
│  (Success)  │     │ Subscription│
└─────────────┘     └─────────────┘
```

---

# 📊 DATABASE SCHEMA (Simplified)

## Tables and Relationships:

### profiles (Users Table)
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key (from auth) |
| email | String | User email |
| name | String | Display name |
| role | String | 'client' or 'provider' |
| phone | String | Phone number |
| avatar_url | String | Profile image URL |
| bio | String | About user |
| created_at | Timestamp | Account creation date |

### services
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| provider_id | UUID | Foreign key to profiles |
| title | String | Service name |
| description | String | Service details |
| price | Decimal | Service cost |
| category | String | Service category |
| rating | Decimal | Average rating |
| image_url | String | Service image |

### bookings
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| service_id | UUID | Foreign key to services |
| client_id | UUID | Client who booked |
| provider_id | UUID | Service provider |
| status | String | pending/confirmed/completed/cancelled |
| scheduled_date | Date | Appointment date |
| scheduled_time | Time | Appointment time |
| total_price | Decimal | Final price |

### reviews
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| booking_id | UUID | Which booking was reviewed |
| user_id | UUID | Who wrote the review |
| provider_id | UUID | Who received the review |
| rating | Integer | 1-5 stars |
| comment | String | Review text |

---

# 🎨 UI/UX DESIGN

## Design System
- **Material Design 3** - Google's latest design language
- **Color Scheme**: Indigo (#6366F1) as primary color
- **Typography**: Poppins font family (Google Fonts)
- **Animations**: Smooth transitions using flutter_animate

## Screen Flow:
```
Splash Screen
     │
     ▼
┌────────────────┐
│  Login/Signup  │
└───────┬────────┘
        │
   ┌────┴────┐
   ▼         ▼
Client    Provider
Home      Home
   │         │
   ├─────────┼──── Search
   ├─────────┼──── Bookings
   ├─────────┼──── Chat
   ├─────────┼──── Profile
   └─────────┴──── Reviews
```

---

# 🔧 HOW TO RUN THE PROJECT

## Prerequisites:
1. **Flutter SDK** (3.10 or higher)
2. **Dart SDK** (3.10.1 or higher)
3. **Android Studio** or **VS Code**
4. **Android/iOS Emulator** or physical device

## Steps:
```bash
# 1. Clone the repository
git clone <repository-url>

# 2. Navigate to project
cd local_skill_hub

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run

# 5. Build APK
flutter build apk --release
```

---

# 🔑 KEY CONCEPTS TO EXPLAIN

## 1. What is Flutter?
Flutter is Google's UI toolkit that allows building apps for mobile (Android/iOS), web, and desktop from a single codebase using Dart language.

## 2. What is Dart?
Dart is the programming language used by Flutter. It's object-oriented, class-based, and has C-style syntax.

## 3. What is Supabase?
Supabase is an open-source alternative to Firebase. It provides:
- PostgreSQL database
- Authentication
- Real-time subscriptions
- File storage
- Auto-generated APIs

## 4. What is Provider Pattern?
Provider is a state management solution that allows sharing data between widgets without passing it through constructors. It follows the "reactive" programming paradigm.

## 5. What is a Widget in Flutter?
Everything in Flutter is a widget - buttons, text, layouts, even the entire app. Widgets are the building blocks of Flutter UI.

---

# 📝 CODE EXAMPLES

## 1. Main Entry Point (main.dart)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );
  
  runApp(MyApp());
}
```

## 2. Data Model Example (booking.dart)
```dart
class Booking {
  final String id;
  final String serviceId;
  final String clientId;
  final String status;
  final DateTime scheduledDate;
  
  Booking({
    required this.id,
    required this.serviceId,
    required this.clientId,
    required this.status,
    required this.scheduledDate,
  });
  
  // Convert from JSON (database response)
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      serviceId: json['service_id'],
      // ... more fields
    );
  }
}
```

## 3. Provider Example (auth_provider.dart)
```dart
class AuthProvider extends ChangeNotifier {
  UserProfile? _user;
  
  UserProfile? get user => _user;
  
  Future<void> login(String email, String password) async {
    // Call authentication service
    _user = await AuthService.login(email, password);
    notifyListeners(); // Update UI
  }
}
```

## 4. Service Example (booking_service.dart)
```dart
class BookingService {
  static Future<List<Booking>> getUserBookings(String userId) async {
    final response = await Supabase.instance.client
        .from('bookings')
        .select()
        .eq('client_id', userId);
    
    return response.map((json) => Booking.fromJson(json)).toList();
  }
}
```

---

# ❓ POSSIBLE QUESTIONS & ANSWERS

## Q1: Why did you choose Flutter over React Native?
**Answer**: Flutter offers better performance, a rich widget library, and hot reload for faster development. It compiles to native code, providing near-native performance.

## Q2: Why Supabase instead of Firebase?
**Answer**: Supabase uses PostgreSQL (a powerful relational database), offers better pricing for our use case, and is open-source. It also provides real-time features out of the box.

## Q3: How does the authentication work?
**Answer**: We use Supabase Auth which handles:
- Email/password authentication
- Session management with JWT tokens
- Secure password hashing
- OTP verification for phone numbers

## Q4: How is data synchronized in real-time?
**Answer**: Supabase provides real-time subscriptions using PostgreSQL's built-in replication feature. When data changes in the database, all subscribed clients receive updates instantly.

## Q5: What is the Provider pattern?
**Answer**: Provider is a state management pattern that uses InheritedWidget to pass data down the widget tree. It allows us to separate business logic from UI and share state across the app.

## Q6: How do you handle errors?
**Answer**: We use try-catch blocks for error handling, display user-friendly error messages using SnackBars, and log errors for debugging.

## Q7: How is the app secured?
**Answer**: 
- JWT tokens for authentication
- Row Level Security (RLS) in Supabase
- HTTPS for all API calls
- Password hashing (done by Supabase)

## Q8: What is Material Design 3?
**Answer**: Material Design 3 (Material You) is Google's latest design system that provides dynamic color theming, updated components, and better accessibility.

---

# 📈 FUTURE ENHANCEMENTS

1. **Payment Integration** - Razorpay/Stripe for online payments
2. **Location Services** - GPS-based provider discovery
3. **Video Calling** - For virtual consultations
4. **Multi-language Support** - Hindi, regional languages
5. **Admin Panel** - Web dashboard for management
6. **Analytics Dashboard** - Detailed business insights

---

# 👥 PROJECT TEAM

- **Developer**: Aryan Jain
- **Project Name**: SKILLSCOUT
- **Institution**: [Your College Name]
- **Submission Date**: December 2025

---

# 📚 REFERENCES

1. Flutter Documentation - https://flutter.dev/docs
2. Dart Documentation - https://dart.dev/guides
3. Supabase Documentation - https://supabase.com/docs
4. Material Design 3 - https://m3.material.io
5. Provider Package - https://pub.dev/packages/provider

---

## 🎯 QUICK SUMMARY FOR PRESENTATION

| Aspect | Technology |
|--------|------------|
| **Frontend** | Flutter (Dart) |
| **Backend** | Supabase (PostgreSQL) |
| **Auth** | Supabase Auth (Email + OTP) |
| **State Management** | Provider Pattern |
| **UI Design** | Material Design 3 |
| **Real-time** | Supabase Realtime |
| **Charts** | fl_chart package |
| **AI Features** | Google Generative AI |
| **Target Platform** | Android (iOS ready) |

---

*This document serves as a comprehensive guide for understanding the SKILLSCOUT project architecture, technologies, and implementation details.*
