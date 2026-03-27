# Guest Upload Fix Instructions

## Problem
Guests can't upload photos because:
1. `guest_email` and `guest_name` columns don't exist in `dds_photos`
2. `user_id` has NOT NULL constraint
3. RLS policies block anonymous inserts
4. Storage bucket may have restrictive permissions

## Solution

### Step 1: Run SQL Migration
Run `fix_guest_uploads.sql` in Supabase SQL Editor:
1. Go to Supabase Dashboard → SQL Editor
2. Copy contents of `fix_guest_uploads.sql`
3. Run the SQL

### Step 2: Fix Storage Bucket Permissions
1. Go to Supabase Dashboard → Storage
2. Click on `dds` bucket
3. Go to Policies tab
4. Add this policy for uploads:

```sql
-- Policy name: "Allow anonymous uploads"
-- Allowed operation: INSERT
-- Target: dds
-- Definition: true
```

Or run this SQL:
```sql
-- Allow anonymous uploads to dds bucket
CREATE POLICY "Allow anonymous uploads" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'dds');

-- Allow anonymous reads
CREATE POLICY "Allow anonymous reads" ON storage.objects
    FOR SELECT USING (bucket_id = 'dds');
```

### Step 3: Verify
After running migrations, test by:
1. Open browser dev tools (F12)
2. Go to Camera page
3. Take a photo and upload
4. Check Console for `[uploadPhoto]` logs

### Database Schema After Fix

```
dds_photos table:
- id: UUID (PK)
- event_id: UUID (FK, NOT NULL)
- folder_id: UUID (FK, nullable)
- user_id: UUID (FK, NULLABLE) ← changed
- photo_url: TEXT (NOT NULL)
- captured_at: TIMESTAMPTZ
- metadata: JSONB
- guest_email: TEXT ← new
- guest_name: TEXT ← new
```

### Troubleshooting

If uploads still fail:

1. **Check browser console** for detailed error messages
2. **Check RLS is enabled** but policies are permissive:
   ```sql
   SELECT * FROM pg_policies WHERE tablename = 'dds_photos';
   ```
3. **Check column exists**:
   ```sql
   SELECT column_name FROM information_schema.columns 
   WHERE table_name = 'dds_photos';
   ```
4. **Check storage policies** in Dashboard → Storage → Policies
