# 🎯 STEP-BY-STEP: Run Your App Now!

Follow these exact steps to see your app running on your phone in under 5 minutes!

---

## 📱 Step 1: Prepare Your Phone (1 minute)

### Enable Developer Mode:
1. Open **Settings** on your Android phone
2. Scroll to **About Phone** (or **About Device**)
3. Find **Build Number**
4. **Tap it 7 times** rapidly
5. You'll see: "You are now a developer!"

### Enable USB Debugging:
1. Go back to **Settings**
2. Find **Developer Options** (usually in System or Additional Settings)
3. Turn on **USB Debugging**
4. Turn on **Install via USB** (if available)

### Connect to Computer:
1. Use a USB cable to connect phone to your Mac
2. On your phone, tap **Allow** when it asks about USB debugging
3. Select **File Transfer** or **MTP** mode

---

## 🔧 Step 2: Verify Flutter Can See Your Phone (30 seconds)

Open Terminal in VS Code and run:

```bash
cd /Users/aryanjain/Documents/SKILLGO/local_skill_hub
flutter devices
```

**Expected Output:**
```
Android SDK built for arm64 • emulator-5554 • android-arm64  • Android 11 (API 30)
SM-G981B • 123ABC456 • android-arm64 • Android 12 (API 31)
```

**You should see your phone listed!**

If not:
- Unplug and replug the USB cable
- Try a different USB cable
- Make sure USB Debugging is ON
- Tap "Revoke USB debugging authorizations" and reconnect

---

## 🗄️ Step 3: Setup Supabase Database (2 minutes)

### Create Supabase Project:
1. Go to https://supabase.com
2. Click **Start your project** (or sign in)
3. Click **New Project**
4. Enter:
   - **Name**: `LocalSkillHub` (any name)
   - **Database Password**: Choose any password (save it!)
   - **Region**: Choose closest to you
5. Click **Create new project**
6. **Wait 2 minutes** for database to initialize ☕

### Run SQL Script:
1. Once ready, click **SQL Editor** in left sidebar
2. Click **New query**
3. **Copy this ENTIRE script**:

```sql
-- Enable UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Profiles table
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

-- Services table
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

-- Bookings table
CREATE TABLE public.bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    service_id UUID REFERENCES public.services(id) ON DELETE CASCADE NOT NULL,
    scheduled_time TIMESTAMP WITH TIME ZONE NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Reviews table
CREATE TABLE public.reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    rating INTEGER NOT NULL,
    comment TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Messages table
CREATE TABLE public.messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE NOT NULL,
    sender_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
    text TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Trigger function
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

-- Trigger
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Policies (allow all for development)
CREATE POLICY "Enable all for profiles" ON public.profiles FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for services" ON public.services FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for bookings" ON public.bookings FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for reviews" ON public.reviews FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Enable all for messages" ON public.messages FOR ALL USING (true) WITH CHECK (true);
```

4. **Paste it** in the SQL Editor
5. Click **Run** (bottom right)
6. You should see: **"Success. No rows returned"** ✅

### Get Your Credentials:
1. Click **Settings** (gear icon) in left sidebar
2. Click **API**
3. You'll see two important things:

**Project URL** (looks like):
```
https://abcdefghijk.supabase.co
```

**anon public key** (long string):
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

4. **Copy both of these!**

---

## 💻 Step 4: Update Your App Code (30 seconds)

1. In VS Code, open this file:
   ```
   lib/core/constants/supabase_constants.dart
   ```

2. You'll see these lines:
   ```dart
   static const String supabaseUrl = 'YOUR_SUPABASE_URL_HERE';
   static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY_HERE';
   ```

3. Replace with YOUR credentials:
   ```dart
   static const String supabaseUrl = 'https://abcdefghijk.supabase.co';
   static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
   ```

4. **Save the file** (Cmd+S or Ctrl+S)

---

## 🚀 Step 5: Run the App! (2 minutes)

### Build and Install:

In VS Code Terminal, run:

```bash
flutter run
```

**What You'll See:**
```
Launching lib/main.dart on SM-G981B in debug mode...
Running Gradle task 'assembleDebug'...
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
Installing build/app/outputs/flutter-apk/app-debug.apk...
Debug service listening on ws://127.0.0.1:12345/
Syncing files to device SM-G981B...
```

**Wait 1-2 minutes for first build...**

---

## 🎉 Step 6: Use Your App!

### The app will open on your phone automatically!

**You'll see:**
1. **Splash Screen** - Beautiful animated intro (2 seconds)
2. **Login Screen** - Modern, vibrant UI

### Try These:

#### Create a Client Account:
1. Tap **Sign Up**
2. Select **Client** (looking for services)
3. Enter:
   - Name: John Doe
   - Email: john@example.com
   - Phone: 1234567890
   - Password: password123
4. Tap **Create Account**
5. **Success!** You'll see the Client Home screen with categories

#### Browse Services:
1. See beautiful categories (Cleaning, Plumbing, etc.)
2. Scroll down to see service listings
3. Tap categories to filter

#### Check Your Profile:
1. Tap **Profile** tab (bottom right)
2. See your name, email, role
3. Tap **Sign Out**

#### Create a Provider Account:
1. Back at login, tap **Sign Up**
2. This time select **Provider** (offering services)
3. Fill in details
4. **Success!** You'll see Provider Dashboard

---

## 🎨 What to Expect

### Visual Features You'll See:
✅ **Splash animation** - Smooth scale and fade
✅ **Purple theme** - Beautiful gradient colors
✅ **Card shadows** - Modern material design
✅ **Smooth transitions** - Professional animations
✅ **Category cards** - Horizontal scrolling
✅ **Service listings** - With ratings and prices
✅ **Bottom navigation** - Easy navigation
✅ **Role-based UI** - Different screens for Client/Provider

---

## 🔥 Hot Reload (Make Live Changes!)

While the app is running:

1. Open any screen file (e.g., `lib/screens/auth/login_screen.dart`)
2. Change some text
3. Save the file (Cmd+S)
4. Press **'r'** in the terminal
5. **The app updates instantly!** 🚀

Try changing colors in `lib/core/theme/app_theme.dart`!

---

## 🐛 Troubleshooting

### "No devices found"
```bash
# Try this:
flutter doctor -v
# Check for issues
# Reconnect USB cable
# Restart phone
```

### "Supabase not initialized"
- Double-check you pasted BOTH URL and key
- Make sure no extra spaces
- Check quotes are correct

### "Build failed"
```bash
flutter clean
flutter pub get
flutter run
```

### "Database error"
- Make sure you ran the ENTIRE SQL script
- Check in Supabase → Table Editor
- You should see 5 tables

### App crashes on startup
- Check you updated supabase_constants.dart
- Verify credentials are correct
- Check Supabase project is active

---

## 📸 Add Test Data (Optional)

Make the app more realistic!

1. Go to Supabase Dashboard
2. Click **Table Editor**
3. Click **profiles** table
4. Click **Insert row**
5. Find a UUID (copy from existing row)
6. Go to **services** table
7. Click **Insert row**:
   - `provider_id`: Paste the UUID
   - `title`: "House Cleaning Service"
   - `category`: "Cleaning"
   - `description`: "Professional house cleaning"
   - `price`: 500
   - `rating`: 4.5
   - `reviews_count`: 12
8. Click **Save**
9. **Refresh your app** - see the service appear! 🎉

---

## ✨ You Did It!

Your **LocalSkillHub** app is running on your phone!

### What's Working:
✅ Sign Up / Sign In
✅ Role selection
✅ Beautiful animated UI
✅ Category browsing
✅ Service listings
✅ Profile management
✅ Sign out

### Next Steps:
1. Explore the app
2. Test different features
3. Add more test data
4. Customize colors
5. Build remaining screens (optional)

---

**Enjoy your app!** 💜🚀

Need help? Check:
- `README.md` - Full documentation
- `SETUP_GUIDE.md` - Advanced features
- `PROJECT_SUMMARY.md` - Complete overview
