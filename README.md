# SKILLSCOUT 🔍

A local skills marketplace Flutter app connecting clients with service providers in their area.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

## 📱 Overview

SkillScout is a mobile marketplace that connects clients seeking services with local service providers. Built with Flutter and powered by Supabase, the app offers dual-role functionality where users can act as either clients searching for services or providers offering their skills.

## ✨ Features

### Client Features
- **Smart Service Matching**: Keyword-based search to find relevant services
  - Search for "maths tutor" → Connects to Math tutoring services
  - Search for "plumber" or "leak" → Finds plumbing services
- **Service Filtering**: View only the most relevant service for your query
- **Provider Details**: See ratings, pricing, and contact information
- **Booking System**: Request services directly from providers

### Provider Features
- **Service Listings**: Create and manage multiple service offerings
- **Profile Management**: Showcase skills, experience, and pricing
- **Request Management**: Accept or decline booking requests
- **Ratings & Reviews**: Build reputation through client feedback

### Core Functionality
- **Dual Role System**: Switch between client and provider modes
- **Indian Currency**: All prices displayed in ₹ (Rupees)
- **Real-time Updates**: Powered by Supabase for instant notifications
- **Location-based**: Find services in your local area

## 🛠 Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Backend**: Supabase (PostgreSQL database, Authentication, Storage)
- **State Management**: Provider pattern
- **UI Design**: Material Design 3

## 📂 Project Structure

```
local_skill_hub/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   ├── providers/                # State management
│   ├── screens/
│   │   ├── client/              # Client-side screens
│   │   │   └── ai_provider_recommendation_screen.dart  # Service matching
│   │   ├── provider/            # Provider-side screens
│   │   └── common/              # Shared screens
│   ├── services/                # API & backend services
│   └── widgets/                 # Reusable UI components
├── assets/                       # Images, fonts, etc.
└── pubspec.yaml                 # Dependencies
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (2.17 or higher)
- Android Studio / Xcode (for device deployment)
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/aryanjain281005/SKILLSCOUT.git
   cd SKILLSCOUT
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Create a project at [supabase.com](https://supabase.com)
   - Get your project URL and anon key
   - Update the configuration in your app (typically in `lib/services/supabase_service.dart`)

4. **Run the app**
   ```bash
   # List available devices
   flutter devices
   
   # Run on specific device
   flutter run -d <device_id>
   
   # Or run on all connected devices
   flutter run -d all
   ```

## 📊 Database Schema

The app uses Supabase with the following main tables:

- **users**: User profiles and authentication
- **providers**: Service provider details
- **services**: Individual service listings
- **bookings**: Service requests and appointments
- **reviews**: Ratings and feedback

## 🎯 Current Implementation

The service matching is currently implemented using keyword detection:
- Queries containing "maths" → Match to "Maths Tutor" service
- Queries containing "plumber", "tap", or "leak" → Match to "Plumber" service

This provides reliable, instant results for demonstration purposes.

## 🔧 Configuration

Key configuration files:
- `pubspec.yaml`: Dependencies and assets
- `android/app/build.gradle`: Android build configuration
- `ios/Runner/Info.plist`: iOS permissions and settings

## 📱 Tested Devices

Successfully deployed and tested on:
- Samsung Galaxy M566B (Device ID: RZCY60FLH5Y)
- Vivo V2130 (Device ID: 13714723860001Z)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👤 Author

**Aryan Jain**
- GitHub: [@aryanjain281005](https://github.com/aryanjain281005)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Supabase for the backend infrastructure
- Material Design for UI guidelines

---

**Made with ❤️ using Flutter**
