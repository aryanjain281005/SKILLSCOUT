# Notifications & Chat System - Setup Guide

## 📋 Overview
This guide explains how to add notifications and real-time chat to your SKILLSCOUT app after a booking is accepted.

## 🗄️ Database Setup

### Step 1: Create Notifications Table

Run this SQL in your Supabase SQL Editor:

```sql
-- Create notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('booking_accepted', 'booking_cancelled', 'booking_completed', 'message')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_read BOOLEAN DEFAULT FALSE,
    booking_id UUID REFERENCES bookings(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES auth.users(id) ON DELETE SET NULL
);

-- Add indexes for performance
CREATE INDEX IF NOT EXISTS notifications_user_id_idx ON notifications(user_id);
CREATE INDEX IF NOT EXISTS notifications_created_at_idx ON notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS notifications_is_read_idx ON notifications(is_read) WHERE is_read = FALSE;
CREATE INDEX IF NOT EXISTS notifications_booking_id_idx ON notifications(booking_id);

-- Enable Row Level Security
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Policy: Users can see their own notifications
CREATE POLICY "Users can view own notifications"
    ON notifications FOR SELECT
    USING (auth.uid() = user_id);

-- Policy: System can create notifications
CREATE POLICY "System can insert notifications"
    ON notifications FOR INSERT
    WITH CHECK (true);

-- Policy: Users can update their own notifications (mark as read)
CREATE POLICY "Users can update own notifications"
    ON notifications FOR UPDATE
    USING (auth.uid() = user_id);

-- Policy: Users can delete their own notifications
CREATE POLICY "Users can delete own notifications"
    ON notifications FOR DELETE
    USING (auth.uid() = user_id);
```

### Step 2: Verify Messages Table Exists

Check if the `messages` table exists. If not, run this SQL:

```sql
-- Create messages table (if not exists)
CREATE TABLE IF NOT EXISTS messages (
    id UUID PRIMARY KEY,
    booking_id UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    text TEXT NOT NULL,
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add indexes
CREATE INDEX IF NOT EXISTS messages_booking_id_idx ON messages(booking_id);
CREATE INDEX IF NOT EXISTS messages_timestamp_idx ON messages(timestamp);

-- Enable RLS
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- Policy: Users can see messages for their bookings
CREATE POLICY "Users can view messages for their bookings"
    ON messages FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM bookings 
            WHERE bookings.id = messages.booking_id 
            AND (bookings.user_id = auth.uid() OR bookings.provider_id = auth.uid())
        )
    );

-- Policy: Users can send messages for their bookings
CREATE POLICY "Users can send messages for their bookings"
    ON messages FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM bookings 
            WHERE bookings.id = messages.booking_id 
            AND (bookings.user_id = auth.uid() OR bookings.provider_id = auth.uid())
        )
        AND sender_id = auth.uid()
    );
```

## ✨ Features Added

### 1. Notification System (`NotificationService`)
- **Location**: `lib/services/notification_service.dart`
- **Purpose**: Send in-app notifications when bookings are accepted/cancelled/completed
- **Key Methods**:
  - `createNotification()` - Send a notification to a user
  - `getUserNotifications()` - Get user's notifications
  - `getUnreadCount()` - Count unread notifications
  - `markAsRead()` - Mark notification as read
  - `subscribeToNotifications()` - Real-time notification listener

### 2. Enhanced Chat Service (`ChatService`)
- **Location**: `lib/services/chat_service.dart`
- **Purpose**: Real-time messaging between client and provider
- **Key Methods**:
  - `sendMessage()` - Send a message
  - `getMessages()` - Load chat history
  - `subscribeToMessages()` - Real-time message updates

### 3. Auto-Notification on Booking Acceptance
- **Location**: `lib/providers/booking_provider.dart`
- **What it does**: When a provider accepts a booking:
  ```dart
  await _notificationService.createNotification(
    userId: booking.userId, // Client receives notification
    title: 'Booking Accepted! 🎉',
    message: 'Your booking has been accepted! You can now chat with the provider.',
    type: 'booking_accepted',
    bookingId: bookingId,
  );
  ```

### 4. Chat Button on Confirmed Bookings
- **For Providers** (`lib/screens/provider/provider_home_screen.dart`):
  - "Chat" button appears on confirmed bookings
  - Opens chat with the client
  
- **For Clients** (`lib/screens/client/client_dashboard_screen.dart`):
  - "Chat with Provider" button appears on confirmed bookings
  - Opens chat with the provider

### 5. Chat Screen UI
- **Location**: `lib/screens/shared/chat_screen.dart`
- **Features**:
  - Real-time message updates
  - Shows sender name on each message
  - Displays booking info at top
  - Auto-scrolls to latest message
  - Clean, modern chat bubbles

## 🔄 User Flow

### Client Perspective:
1. Client books a service → Status: **Pending**
2. Provider accepts booking → Status: **Confirmed**
3. ✨ **Client receives notification**: "Booking Accepted! 🎉"
4. ✨ **"Chat with Provider" button appears** on booking card
5. Client clicks "Chat" → Opens chat screen
6. Client can message provider in real-time

### Provider Perspective:
1. Provider sees pending booking
2. Provider clicks "Accept" → Status: **Confirmed**
3. ✨ **Notification sent to client automatically**
4. ✨ **"Chat" button appears** on booking card
5. Provider clicks "Chat" → Opens chat screen
6. Provider can message client in real-time

## 📱 Testing the System

### Step 1: Accept a Booking
1. On **Provider phone**: Go to home → See pending booking → Click "Accept"
2. On **Client phone**: You should see notification (check notifications table in Supabase)
3. Both cards should now show "Chat" button

### Step 2: Test Chat
1. Click "Chat" button on either device
2. Send a message from one device
3. Message should appear instantly on the other device
4. Check in Supabase: `messages` table should have the new message

### Step 3: Verify Database
```sql
-- Check notifications
SELECT * FROM notifications ORDER BY created_at DESC LIMIT 10;

-- Check messages
SELECT m.*, p.name as sender_name 
FROM messages m
LEFT JOIN profiles p ON m.sender_id = p.user_id
ORDER BY m.timestamp DESC 
LIMIT 20;
```

## 🎨 UI Components

### Notification
- Title: "Booking Accepted! 🎉"
- Message: Details about the accepted booking
- Icon: Check circle (green)
- Action: Tap to view booking

### Chat Button
- **On Provider Side**: `Chat` button (outlined)
- **On Client Side**: `Chat with Provider` button (elevated)
- Color: Primary theme color
- Icon: Chat bubble outline

### Chat Screen
- Shows other person's name in app bar
- Booking info banner at top
- Message bubbles (different colors for sender/receiver)
- Timestamp below each message
- Text input at bottom with send button

## 🚀 Deployment

The code is already deployed to both phones! The system is ready to use after you:

1. ✅ Run the SQL migrations above
2. ✅ Accept a booking on provider phone
3. ✅ See the "Chat" button appear
4. ✅ Start messaging!

## 📊 Database Schema

### `notifications` Table
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| user_id | UUID | Who receives the notification |
| title | TEXT | Notification title |
| message | TEXT | Notification body |
| type | TEXT | Type: booking_accepted, booking_cancelled, etc. |
| created_at | TIMESTAMP | When created |
| is_read | BOOLEAN | Read status |
| booking_id | UUID | Related booking (optional) |
| sender_id | UUID | Who triggered it (optional) |

### `messages` Table
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| booking_id | UUID | Related booking |
| sender_id | UUID | Who sent the message |
| text | TEXT | Message content |
| timestamp | TIMESTAMP | When sent |

## 🎯 Next Steps

After running the SQL migrations, the system is fully functional! You can:

1. **Test the notification system**: Accept bookings and verify notifications are created
2. **Use the chat**: Send messages back and forth between client and provider
3. **Monitor in Supabase**: Check the `notifications` and `messages` tables
4. **Add more notification types**: For booking cancellation, completion, etc.
5. **Add notification UI**: Create a notifications screen to show all notifications

Enjoy your new notification and chat system! 🎉
