# 🚀 QUICK START - LocalSkillHub

## In 3 Simple Steps, Your App Will Be Running!

### Step 1: Setup Supabase Database (2 minutes)

1. Go to https://supabase.com and sign in
2. Create a new project (any name, any password)
3. Wait 2 minutes for it to initialize
4. Go to **SQL Editor** (left sidebar)
5. Copy this SQL and run it:

```sql
-- Enable UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create profiles table
CREATE TABLE public.profiles (
    id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
    role TEXT NOT NULL,
    name TEXT,
    phone TEXT,
    email TEXT,
    photo_url TEXT,
    bio TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Create services table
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

-- Create bookings table
CREATE TABLE public.bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    service_id UUID REFERENCES public.services(id) ON DELETE CASCADE NOT NULL,
    scheduled_time TIMESTAMP WITH TIME ZONE NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Create reviews table
CREATE TABLE public.reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    rating INTEGER NOT NULL,
    comment TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Create messages table
CREATE TABLE public.messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    sender_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    text TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Create trigger function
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

-- Create trigger
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Create policies (allow all for development)
CREATE POLICY "Enable all for profiles" ON public.profiles FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for services" ON public.services FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for bookings" ON public.bookings FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for reviews" ON public.reviews FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for messages" ON public.messages FOR ALL USING (true) WITH CHECK (true);
```

6. Click "Run" - you should see "Success. No rows returned"

### Step 2: Get Your Credentials (30 seconds)

1. In Supabase, go to **Settings** → **API** (left sidebar)
2. Copy two things:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon public** key (long string starting with `eyJ...`)

3. Open this file in VS Code:
   ```
   lib/core/constants/supabase_constants.dart
   ```

4. Replace these lines:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL_HERE';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY_HERE';
   ```
   
   With your actual values:
   ```dart
   static const String supabaseUrl = 'https://xxxxx.supabase.co';
   static const String supabaseAnonKey = 'eyJ...your-key...';
   ```

5. Save the file (Cmd+S)

### Step 3: Run the App! (1 minute)

1. Connect your Android phone via USB
2. Enable USB Debugging:
   - Settings → About Phone → Tap "Build Number" 7 times
   - Settings → Developer Options → Enable "USB Debugging"

3. In VS Code terminal, run:
   ```bash
   cd /Users/aryanjain/Documents/SKILLGO/local_skill_hub
   flutter devices
   ```
   
   You should see your phone listed!

4. Run the app:
   ```bash
   flutter run
   ```

5. Wait 1-2 minutes for the build...

6. **THE APP IS RUNNING ON YOUR PHONE!** 🎉

## 🎮 Try These Features:

1. **Sign Up** - Create an account as "Client"
2. **Browse** - See the beautiful home screen
3. **Sign Out** - Tap Profile → Sign Out
4. **Sign Up Again** - This time as "Provider"
5. **Different UI** - See provider dashboard!

## 🐛 Common Issues:

**"No devices found"**
- Make sure USB debugging is on
- Try unplugging and reconnecting the phone
- Run `flutter doctor` to check setup

**"Supabase not initialized"**
- Double-check you pasted BOTH the URL and key correctly
- Make sure there are no extra spaces
- Restart the app

**"Build failed"**
```bash
flutter clean
flutter pub get
flutter run
```

**"Database error"**
- Make sure you ran the ENTIRE SQL script
- Check in Supabase → Table Editor that you see 5 tables

## ✨ What's Working:

- ✅ Beautiful animated splash screen
- ✅ Login/Signup with role selection
- ✅ Client home with categories
- ✅ Service listings
- ✅ Profile with sign out
- ✅ Different screens for Client/Provider

## 🎨 Customization:

Want to change colors? Edit:
```
lib/core/theme/app_theme.dart
```

Change this line:
```dart
static const Color primaryColor = Color(0xFF6C63FF); // Change this!
```

Hot reload (press 'r' in terminal) to see changes!

## 📸 Add Test Data:

Go to Supabase → Table Editor → `services` → Insert Row:

- **provider_id**: Copy any ID from `profiles` table
- **title**: "House Cleaning"
- **category**: "Cleaning"
- **description**: "Professional service"
- **price**: 500
- **rating**: 4.5
- **reviews_count**: 10

Save → Refresh app → See the service appear!

## 🎉 You're Done!

The app is **fully functional** and running on your phone!

For more features and enhancements, see:
- `README.md` - Full documentation
- `SETUP_GUIDE.md` - Advanced features

**Enjoy your app!** 💜
