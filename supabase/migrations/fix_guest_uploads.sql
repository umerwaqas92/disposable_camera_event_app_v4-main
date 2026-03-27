-- ==========================================
-- MIGRATION: Fix Guest Photo Uploads
-- Run this in Supabase SQL Editor
-- ==========================================

-- 1. Check current columns in dds_photos
-- SELECT column_name, is_nullable, data_type 
-- FROM information_schema.columns 
-- WHERE table_name = 'dds_photos';

-- 2. Make user_id nullable (if not already)
ALTER TABLE dds_photos ALTER COLUMN user_id DROP NOT NULL;

-- 3. Add guest_email column (if not exists)
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'dds_photos' AND column_name = 'guest_email') THEN
        ALTER TABLE dds_photos ADD COLUMN guest_email TEXT;
    END IF;
END $$;

-- 4. Add guest_name column (if not exists)
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns 
                   WHERE table_name = 'dds_photos' AND column_name = 'guest_name') THEN
        ALTER TABLE dds_photos ADD COLUMN guest_name TEXT;
    END IF;
END $$;

-- 5. Drop existing constraint if exists (to recreate)
ALTER TABLE dds_photos DROP CONSTRAINT IF EXISTS check_photo_uploader;

-- 6. Add constraint: must have either user_id OR guest_email
ALTER TABLE dds_photos ADD CONSTRAINT check_photo_uploader 
    CHECK (
        (user_id IS NOT NULL) OR 
        (guest_email IS NOT NULL AND guest_email <> '')
    );

-- 7. Fix RLS Policies - Allow anonymous uploads

-- Drop existing restrictive policies
DROP POLICY IF EXISTS "Users can upload photos to events they are in." ON dds_photos;
DROP POLICY IF EXISTS "Users and guests can upload photos to events they are in." ON dds_photos;
DROP POLICY IF EXISTS "Anyone can upload photos" ON dds_photos;

-- Create new permissive policy for inserts
CREATE POLICY "Anyone can upload photos" ON dds_photos
    FOR INSERT WITH CHECK (true);

-- Drop and recreate select policy
DROP POLICY IF EXISTS "Photos viewable by event participants." ON dds_photos;
DROP POLICY IF EXISTS "Photos are viewable by everyone" ON dds_photos;

CREATE POLICY "Photos are viewable by everyone" ON dds_photos
    FOR SELECT USING (true);

-- 8. Storage bucket permissions (if needed)
-- Make sure the 'dds' storage bucket allows anonymous uploads
-- This is typically in Storage > Policies in Supabase Dashboard

-- ==========================================
-- VERIFICATION QUERIES (run after migration)
-- ==========================================

-- Check table structure
-- SELECT column_name, is_nullable, data_type 
-- FROM information_schema.columns 
-- WHERE table_name = 'dds_photos' 
-- ORDER BY ordinal_position;

-- Check RLS policies
-- SELECT * FROM pg_policies WHERE tablename = 'dds_photos';
