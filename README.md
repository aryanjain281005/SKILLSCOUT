# SKILLSCOUT 🔍

> **Professional Service Marketplace** - Connecting Clients with Skilled Service Providers

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![Material Design](https://img.shields.io/badge/Material%20Design%203-757575?style=for-the-badge&logo=material-design&logoColor=white)

---

## 🎯 Project Overview

**SKILLSCOUT** is a mobile marketplace application that connects **clients** (people seeking services) with **service providers** (skilled professionals). Built with Flutter and powered by Supabase, the app offers a seamless experience for booking and managing local services.

### 🌟 Key Highlights
- 🔐 **Dual Authentication**: Email/Password & OTP Login
- 👥 **Dual Role System**: Client & Provider modes
- 💬 **Real-time Chat**: In-app messaging
- ⭐ **Review System**: Rate and review services
- 📊 **Analytics Dashboard**: Income tracking for providers
- 🤖 **AI Recommendations**: Smart provider suggestions
- 🏆 **Leaderboard**: Top-rated providers

---

## ✨ Features

### 👤 For Clients
| Feature | Description |
|---------|-------------|
| 🔍 **Search Services** | Find services by category or keyword |
| 📅 **Easy Booking** | Book services with date/time selection |
| 💬 **Chat with Providers** | Real-time messaging |
| ⭐ **Leave Reviews** | Rate and review completed services |
| 📱 **Booking History** | Track all past and upcoming bookings |
| 🤖 **AI Recommendations** | Get smart provider suggestions |

### 🛠️ For Service Providers
| Feature | Description |
|---------|-------------|
| ➕ **Create Services** | List your services with pricing |
| 📋 **Manage Bookings** | Accept, reject, or complete bookings |
| 📊 **Income Analytics** | Track earnings with charts |
| 💬 **Customer Chat** | Communicate with clients |
| ⭐ **View Reviews** | See your ratings and feedback |
| 📈 **Performance Dashboard** | Monitor your business growth |

---

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.10+ |
| **Language** | Dart |
| **Backend** | Supabase (PostgreSQL) |
| **Authentication** | Supabase Auth (Email + OTP) |
| **State Management** | Provider Pattern |
| **UI Design** | Material Design 3 |
| **Charts** | fl_chart |
| **AI Features** | Google Generative AI |
| **Animations** | flutter_animate, Lottie |

### 📦 Key Dependencies
\`\`\`yaml
dependencies:
  supabase_flutter: ^2.5.6    # Backend & Auth
  provider: ^6.1.2            # State Management
  google_fonts: ^6.2.1        # Typography
  flutter_animate: ^4.5.0     # Animations
  fl_chart: ^0.68.0           # Charts
  image_picker: ^1.0.7        # Image Upload
  google_generative_ai: ^0.4.0 # AI Features
\`\`\`

---

## 📂 Project Structure

\`\`\`
local_skill_hub/
│
├── 📂 lib/
│   ├── �� main.dart                    # App entry point
│   │
│   ├── 📂 core/                        # Core configurations
│   │   ├── constants/                  # App constants
│   │   └── theme/                      # Material 3 theme
│   │
│   ├── 📂 models/                      # Data models
│   │   ├── user_profile.dart
│   │   ├── service.dart
│   │   ├── booking.dart
│   │   ├── review.dart
│   │   └── message.dart
│   │
│   ├── 📂 providers/                   # State management
│   │   ├── auth_provider.dart
│   │   ├── booking_provider.dart
│   │   └── service_provider.dart
│   │
│   ├── �� services/                    # Business logic & API
│   │   ├── auth_service.dart
│   │   ├── supabase_service.dart
│   │   ├── booking_service.dart
│   │   └── chat_service.dart
│   │
│   └── 📂 screens/                     # UI Screens
│       ├── 📂 auth/                    # Login/Signup
│       ├── 📂 client/                  # Client screens
│       ├── 📂 provider/                # Provider screens
│       └── 📂 shared/                  # Common screens
│
├── 📂 android/                         # Android config
├── 📂 assets/                          # Static assets
├── 📄 pubspec.yaml                     # Dependencies
└── 📄 PROJECT_PRESENTATION.md          # Detailed documentation
\`\`\`

---

## 🗄️ Database Schema

\`\`\`
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  profiles   │     │  services   │     │  bookings   │
├─────────────┤     ├─────────────┤     ├─────────────┤
│ id (PK)     │◄────│ provider_id │     │ id (PK)     │
│ email       │     │ id (PK)     │◄────│ service_id  │
│ name        │     │ title       │     │ client_id   │
│ role        │     │ description │     │ status      │
│ phone       │     │ price       │     │ scheduled   │
│ avatar_url  │     │ category    │     │ date/time   │
└─────────────┘     └─────────────┘     └─────────────┘

┌─────────────┐     ┌─────────────┐
│   reviews   │     │  messages   │
├─────────────┤     ├─────────────┤
│ booking_id  │     │ sender_id   │
│ user_id     │     │ receiver_id │
│ rating (1-5)│     │ content     │
│ comment     │     │ timestamp   │
└─────────────┘     └─────────────┘
\`\`\`

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10+
- Dart SDK 3.10+
- Android Studio / VS Code
- Git

### Installation

\`\`\`bash
# 1. Clone the repository
git clone https://github.com/aryanjain281005/SKILLSCOUT.git

# 2. Navigate to project directory
cd SKILLSCOUT/local_skill_hub

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run
\`\`\`

### Building APK

\`\`\`bash
# Release APK (smaller size)
flutter build apk --split-per-abi --release

# APK location: build/app/outputs/flutter-apk/
\`\`\`

---

## �� Architecture

\`\`\`
┌─────────────────────────────────────────────────┐
│                   UI LAYER                       │
│  (Screens, Widgets, Components)                  │
├─────────────────────────────────────────────────┤
│                PROVIDER LAYER                    │
│  (State Management - AuthProvider, etc.)         │
├─────────────────────────────────────────────────┤
│                SERVICE LAYER                     │
│  (Business Logic - API calls, Data processing)   │
├─────────────────────────────────────────────────┤
│                DATABASE LAYER                    │
│  (Supabase - PostgreSQL, Auth, Storage)          │
└─────────────────────────────────────────────────┘
\`\`\`

---

## 🎨 App Theme

| Element | Value |
|---------|-------|
| Primary Color | \`#6366F1\` (Indigo) |
| Font Family | Poppins (Google Fonts) |
| Design System | Material Design 3 |

---

## 📱 Tested Devices

| Device | Model | Status |
|--------|-------|--------|
| Samsung | SM-M566B | ✅ Working |
| Vivo | V2130 | ✅ Working |

---

## 📄 Documentation

See [PROJECT_PRESENTATION.md](PROJECT_PRESENTATION.md) for detailed documentation including:
- Complete project explanation
- All technologies used
- Code examples
- Q&A for presentations

---

## 👨‍💻 Author

**Aryan Jain**

[![GitHub](https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white)](https://github.com/aryanjain281005)

---

## 📄 License

This project is licensed under the MIT License.

---

<p align="center">
  <b>Made with ❤️ using Flutter</b>
</p>

<p align="center">
  ⭐ Star this repository if you found it helpful!
</p>
