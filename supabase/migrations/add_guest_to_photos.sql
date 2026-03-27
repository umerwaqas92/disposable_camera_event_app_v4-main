-- ==========================================
-- MIGRATION: Add Guest Support to Photos Table
-- Simple approach: store guest info directly in photos
-- ==========================================

-- 1. Make user_id nullable (for guest uploads)
ALTER TABLE dds_photos ALTER COLUMN user_id DROP NOT NULL;

-- 2. Add guest columns to photos table
ALTER TABLE dds_photos ADD COLUMN guest_email TEXT;
ALTER TABLE dds_photos ADD COLUMN guest_name TEXT;

-- 3. Add constraint: must have either user_id OR guest_email
ALTER TABLE dds_photos ADD CONSTRAINT check_photo_uploader 
    CHECK (
        (user_id IS NOT NULL) OR 
        (guest_email IS NOT NULL AND guest_email <> '')
    );

-- 4. Update RLS policy to allow guest uploads
DROP POLICY IF EXISTS "Users can upload photos to events they are in." ON dds_photos;

CREATE POLICY "Anyone can upload photos" ON dds_photos
    FOR INSERT WITH CHECK (true);

-- 5. Update select policy to allow viewing photos
DROP POLICY IF EXISTS "Photos viewable by event participants." ON dds_photos;

CREATE POLICY "Photos are viewable by everyone" ON dds_photos
    FOR SELECT USING (true);

-- ==========================================
-- OPTIONAL: Create simple guest tracking view
-- ==========================================

-- View to see unique guests per event
CREATE OR REPLACE VIEW event_guests AS
SELECT 
    event_id,
    guest_email,
    guest_name,
    MIN(captured_at) as first_upload,
    COUNT(*) as photo_count
FROM dds_photos
WHERE guest_email IS NOT NULL
GROUP BY event_id, guest_email, guest_name;
