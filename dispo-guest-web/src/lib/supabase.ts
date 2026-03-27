import { createClient } from '@supabase/supabase-js'
import type { Event, Folder } from './types'

const supabaseUrl = 'https://zxhsldbdjzzkkibzezmy.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp4aHNsZGJkanp6a2tpYnplem15Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM4Njk1MDUsImV4cCI6MjA2OTQ0NTUwNX0.T7r83MLmqmvnJXVzREIXxGE5j3qyXOOz6YDd2ZvKKPs'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)

// ===== Guest User Helpers (must be before usage) =====

export function getGuestUser(): { email: string; name: string; joinedAt: string } | null {
  const guestUserStr = localStorage.getItem('guestUser')
  if (!guestUserStr) return null
  try {
    return JSON.parse(guestUserStr)
  } catch {
    return null
  }
}

export function clearGuestUser() {
  localStorage.removeItem('guestUser')
}

// ===== Event functions =====
export async function getEventByInviteCode(inviteCode: string) {
  const { data, error } = await supabase
    .from('dds_events')
    .select('*')
    .eq('invite_code', inviteCode.toUpperCase())
    .maybeSingle()

  if (error) throw error
  return data as Event | null
}

export async function getEventFolders(eventId: string) {
  const { data, error } = await supabase
    .from('dds_folders')
    .select('*')
    .eq('event_id', eventId)
    .order('created_at', { ascending: true })

  if (error) throw error
  return data as Folder[]
}

// Count photos for an event
export async function getEventPhotoCount(eventId: string): Promise<number> {
  const { count, error } = await supabase
    .from('dds_photos')
    .select('*', { count: 'exact', head: true })
    .eq('event_id', eventId)

  if (error) throw error
  return count || 0
}

// Photo functions
export async function uploadPhoto(file: File, eventId: string, folderId?: string) {
  console.log('[uploadPhoto] Starting upload...', { eventId, folderId, fileSize: file.size })
  
  // Get guest user from localStorage
  const guestUser = getGuestUser()
  console.log('[uploadPhoto] Guest user:', guestUser)
  
  if (!guestUser) {
    throw new Error('No guest user found. Please log in first.')
  }

  const fileName = `${Date.now()}.jpg`
  const filePath = `events/${eventId}/photos/${fileName}`
  console.log('[uploadPhoto] File path:', filePath)

  // Upload to storage
  console.log('[uploadPhoto] Uploading to storage...')
  const { error: uploadError } = await supabase.storage
    .from('dds')
    .upload(filePath, file)

  if (uploadError) {
    console.error('[uploadPhoto] Storage upload failed:', uploadError)
    throw new Error(`Storage upload failed: ${uploadError.message}`)
  }
  console.log('[uploadPhoto] Storage upload successful')

  // Get public URL
  const { data: { publicUrl } } = supabase.storage
    .from('dds')
    .getPublicUrl(filePath)
  console.log('[uploadPhoto] Public URL:', publicUrl)

  // Save to database with guest info (user_id is null for guests)
  console.log('[uploadPhoto] Saving to database...')
  const photoData = {
    event_id: eventId,
    folder_id: folderId || null,
    user_id: null,  // null for guest uploads
    guest_email: guestUser.email,
    guest_name: guestUser.name,
    photo_url: publicUrl,
  }
  console.log('[uploadPhoto] Photo data:', photoData)
  
  const { error: dbError } = await supabase
    .from('dds_photos')
    .insert(photoData)

  if (dbError) {
    console.error('[uploadPhoto] Database insert failed:', dbError)
    throw new Error(`Database insert failed: ${dbError.message}`)
  }
  
  console.log('[uploadPhoto] Upload complete!')
  return publicUrl
}

// Auth functions - Simplified: No Supabase auth, using localStorage instead
// Google OAuth and email/password auth have been removed in favor of simple guest login
