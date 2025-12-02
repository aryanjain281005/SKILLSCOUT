# LocalSkillHub - Complete Setup Guide

## 📋 Project Overview
LocalSkillHub is a complete Flutter application connecting clients with local service providers. This document contains all remaining screens and setup instructions.

## 🗄️ Supabase Database Setup

### Step 1: Create Tables

Run these SQL commands in your Supabase SQL Editor:

```sql
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Profiles Table
CREATE TABLE public.profiles (
    id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
    role TEXT NOT NULL CHECK (role IN ('client', 'provider')),
    name TEXT,
    phone TEXT,
    email TEXT,
    photo_url TEXT,
    bio TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Services Table
CREATE TABLE public.services (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    image_url TEXT,
    rating DECIMAL(3, 2) DEFAULT 0.0,
    reviews_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Bookings Table
CREATE TABLE public.bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    service_id UUID REFERENCES public.services(id) ON DELETE CASCADE NOT NULL,
    scheduled_time TIMESTAMP WITH TIME ZONE NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Reviews Table
CREATE TABLE public.reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Messages Table (for real-time chat)
CREATE TABLE public.messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    sender_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    text TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Create indexes for better performance
CREATE INDEX idx_services_provider ON public.services(provider_id);
CREATE INDEX idx_services_category ON public.services(category);
CREATE INDEX idx_bookings_user ON public.bookings(user_id);
CREATE INDEX idx_bookings_provider ON public.bookings(provider_id);
CREATE INDEX idx_bookings_status ON public.bookings(status);
CREATE INDEX idx_reviews_provider ON public.reviews(provider_id);
CREATE INDEX idx_messages_booking ON public.messages(booking_id);
```

### Step 2: Create Database Trigger

```sql
-- Function to handle new user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, role, name, phone, email)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'role', 'client'),
    COALESCE(NEW.raw_user_meta_data->>'name', ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', NEW.phone),
    NEW.email
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to auto-create profile on user signup
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
```

### Step 3: Enable Row Level Security (RLS)

```sql
-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Public profiles are viewable by everyone" ON public.profiles
  FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

-- Services policies
CREATE POLICY "Services are viewable by everyone" ON public.services
  FOR SELECT USING (true);

CREATE POLICY "Providers can create services" ON public.services
  FOR INSERT WITH CHECK (auth.uid() = provider_id);

CREATE POLICY "Providers can update own services" ON public.services
  FOR UPDATE USING (auth.uid() = provider_id);

CREATE POLICY "Providers can delete own services" ON public.services
  FOR DELETE USING (auth.uid() = provider_id);

-- Bookings policies
CREATE POLICY "Users can view own bookings" ON public.bookings
  FOR SELECT USING (auth.uid() = user_id OR auth.uid() = provider_id);

CREATE POLICY "Users can create bookings" ON public.bookings
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users and providers can update bookings" ON public.bookings
  FOR UPDATE USING (auth.uid() = user_id OR auth.uid() = provider_id);

-- Reviews policies
CREATE POLICY "Reviews are viewable by everyone" ON public.reviews
  FOR SELECT USING (true);

CREATE POLICY "Users can create reviews" ON public.reviews
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Messages policies
CREATE POLICY "Booking participants can view messages" ON public.messages
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.bookings
      WHERE bookings.id = messages.booking_id
      AND (bookings.user_id = auth.uid() OR bookings.provider_id = auth.uid())
    )
  );

CREATE POLICY "Booking participants can send messages" ON public.messages
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.bookings
      WHERE bookings.id = messages.booking_id
      AND (bookings.user_id = auth.uid() OR bookings.provider_id = auth.uid())
    )
    AND auth.uid() = sender_id
  );
```

### Step 4: Enable Realtime

```sql
-- Enable realtime for messages table
ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
```

## 📱 Running the App

### Prerequisites
1. Flutter SDK installed (3.10.1 or higher)
2. Android Studio with USB debugging enabled device
3. Supabase project created

### Setup Steps

1. **Update Supabase Credentials**
   Edit `lib/core/constants/supabase_constants.dart`:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_PROJECT_URL';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   ```

2. **Connect Your Phone**
   ```bash
   # Check device is connected
   flutter devices
   ```

3. **Run the App**
   ```bash
   cd local_skill_hub
   flutter pub get
   flutter run
   ```

## 🎨 Features Implemented

### ✅ Completed
- Modern UI with animations
- Supabase integration
- State management with Provider
- Models and services layer
- Authentication service
- Booking lifecycle logic
- Review system
- Real-time chat infrastructure

### 📝 Screens to Complete
You need to create these remaining screens (templates provided below):

1. **Auth Screens:**
   - `signup_screen.dart` - User registration with role selection
   - `phone_login_screen.dart` - Phone OTP authentication

2. **Client Screens:**
   - `client_home_screen.dart` - Browse services by category
   - `search_screen.dart` - Search and filter services
   - `service_detail_screen.dart` - View service details and book
   - `client_dashboard_screen.dart` - View user's bookings

3. **Provider Screens:**
   - `provider_home_screen.dart` - Provider dashboard
   - `create_service_screen.dart` - Create new service
   - `provider_bookings_screen.dart` - Manage bookings
   - `wallet_screen.dart` - View earnings

4. **Shared Screens:**
   - `chat_screen.dart` - Real-time messaging
   - `review_screen.dart` - Submit reviews
   - `profile_screen.dart` - Edit user profile

## 🔧 Key Implementation Notes

### User Roles
- **Client**: Browse and book services
- **Provider**: Create services and manage bookings

### Booking Workflow
1. Client books service (status: `pending`)
2. Provider accepts/declines (status: `confirmed`/`cancelled`)
3. Provider completes job (status: `completed`)
4. Client reviews provider

### Commission System
- 10% commission on all completed bookings
- Provider earnings = booking price × 0.90

### Real-time Features
- Chat messages appear instantly
- Booking status updates notify both parties

## 📂 Project Structure
```
lib/
├── core/
│   ├── constants/      # App and Supabase constants
│   ├── theme/          # Theme and styling
│   └── utils/          # Helper functions
├── models/             # Data models
├── providers/          # State management
├── services/           # Business logic and API calls
├── screens/            # UI screens
│   ├── auth/
│   ├── client/
│   ├── provider/
│   └── shared/
└── widgets/            # Reusable widgets
```

## 🚀 Next Steps

1. Create remaining screen files (see templates in SCREENS_TEMPLATES.md)
2. Test on your Android device
3. Customize colors, fonts, and animations
4. Add more service categories
5. Implement notifications
6. Add image upload for services

## 📞 Support

For issues:
1. Check Supabase dashboard for database errors
2. Verify your credentials in supabase_constants.dart
3. Ensure USB debugging is enabled
4. Check Flutter doctor: `flutter doctor`

---

**Note**: All core functionality (services, providers, models, authentication) is complete. You only need to create the remaining UI screens using the provided architecture.
