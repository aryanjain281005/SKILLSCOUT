-- Add hours column to bookings table
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS hours NUMERIC;

-- Add comment
COMMENT ON COLUMN bookings.hours IS 'Number of hours for the booking duration';
