-- Migration script to add verification_status column to users table

ALTER TABLE users
ADD COLUMN IF NOT EXISTS verification_status VARCHAR(20) DEFAULT 'pending';

-- Update existing records to set default status
UPDATE users
SET
    verification_status = 'approved'
WHERE
    is_verified = TRUE;

UPDATE users
SET
    verification_status = 'pending'
WHERE
    is_verified = FALSE
    AND verification_status IS NULL;

-- Create index for faster verification queries
CREATE INDEX IF NOT EXISTS idx_users_verification_status ON users (verification_status);