// Data types matching the Supabase schema
export interface Event {
  id: string
  host_id: string
  name: string
  cover_url: string | null
  start_time: string
  end_time: string
  invite_code: string
  roll_size: number
  film_stock_name: string // Comma-separated list, e.g., "Vintage 90s,Noir B&W,Vivid Pop"
  created_at: string
}

// Helper to parse comma-separated film stocks
export function getAllowedFilters(event: Event | null): string[] {
  if (!event?.film_stock_name) return ['Vintage 90s'] // default
  return event.film_stock_name
    .split(',')
    .map(f => f.trim())
    .filter(f => f.length > 0)
}

export interface Photo {
  id: string
  event_id: string
  folder_id: string | null
  user_id: string | null  // null for guest uploads
  guest_email: string | null  // for guest uploads
  guest_name: string | null   // for guest uploads
  photo_url: string
  captured_at: string
  metadata: Record<string, unknown> | null
}

export interface Folder {
  id: string
  event_id: string
  name: string
  created_at: string
}

export interface GuestSession {
  eventId: string | null
  inviteCode: string | null
  event: Event | null
  isAuthenticated: boolean
  shotsTaken: number
}

export interface OnboardingSlide {
  id: number
  imageUrl: string
  title: string
  description: string
}
