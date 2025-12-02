-- Create booking_otps table for service completion OTP verification
CREATE TABLE IF NOT EXISTS booking_otps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id),
    otp TEXT NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    used_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT unique_active_otp UNIQUE(booking_id, is_used)
);

-- Create index for faster lookups
CREATE INDEX idx_booking_otps_booking_id ON booking_otps(booking_id);
CREATE INDEX idx_booking_otps_user_id ON booking_otps(user_id);
CREATE INDEX idx_booking_otps_otp ON booking_otps(otp) WHERE is_used = FALSE;

-- Enable RLS
ALTER TABLE booking_otps ENABLE ROW LEVEL SECURITY;

-- Policy: Users can read their own OTPs
CREATE POLICY "Users can read their own OTPs"
    ON booking_otps FOR SELECT
    USING (auth.uid() = user_id);

-- Policy: Providers can insert OTPs for their bookings
CREATE POLICY "Providers can create OTPs"
    ON booking_otps FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM bookings b
            WHERE b.id = booking_id
            AND b.provider_id = auth.uid()
        )
    );

-- Policy: Providers can verify OTPs for their bookings
CREATE POLICY "Providers can verify OTPs"
    ON booking_otps FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM bookings b
            WHERE b.id = booking_id
            AND b.provider_id = auth.uid()
        )
    );

-- Policy: Providers can update OTPs (mark as used)
CREATE POLICY "Providers can update OTPs"
    ON booking_otps FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM bookings b
            WHERE b.id = booking_id
            AND b.provider_id = auth.uid()
        )
    );

-- Function to clean up expired OTPs (optional, can be run as cron job)
CREATE OR REPLACE FUNCTION cleanup_expired_otps()
RETURNS void AS $$
BEGIN
    DELETE FROM booking_otps
    WHERE expires_at < NOW() AND is_used = FALSE;
END;
$$ LANGUAGE plpgsql;
