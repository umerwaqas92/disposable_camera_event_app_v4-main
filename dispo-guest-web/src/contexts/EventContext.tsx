import { createContext, useContext, useState, type ReactNode, useCallback, useEffect } from 'react'
import type { Event } from '../lib/types'
import { getGuestUser } from '../lib/supabase'

interface EventContextType {
  eventId: string | null
  setEventId: (id: string | null) => void
  inviteCode: string | null
  setInviteCode: (code: string | null) => void
  event: Event | null
  setEvent: (event: Event | null) => void
  isAuthenticated: boolean
  setIsAuthenticated: (auth: boolean) => void
  shotsTaken: number
  incrementShots: () => void
  resetShots: () => void
  resetSession: () => void
  guestUser: { email: string; name: string; joinedAt: string } | null
}

const EventContext = createContext<EventContextType | undefined>(undefined)

export function EventProvider({ children }: { children: ReactNode }) {
  const [eventId, setEventId] = useState<string | null>(null)
  const [inviteCode, setInviteCode] = useState<string | null>(null)
  const [event, setEvent] = useState<Event | null>(null)
  const [shotsTaken, setShotsTaken] = useState(0)
  const [guestUser, setGuestUser] = useState<{ email: string; name: string; joinedAt: string } | null>(null)
  
  // Check localStorage for guest user on mount
  const [isAuthenticated, setIsAuthenticated] = useState(() => {
    return getGuestUser() !== null
  })

  useEffect(() => {
    const user = getGuestUser()
    setGuestUser(user)
    setIsAuthenticated(user !== null)
  }, [])

  const incrementShots = useCallback(() => {
    setShotsTaken(prev => prev + 1)
  }, [])

  const resetShots = useCallback(() => {
    setShotsTaken(0)
  }, [])

  const resetSession = useCallback(() => {
    setEventId(null)
    setInviteCode(null)
    setEvent(null)
    setIsAuthenticated(false)
    setGuestUser(null)
    localStorage.removeItem('guestUser')
    resetShots()
  }, [resetShots])

  return (
    <EventContext.Provider value={{
      eventId,
      setEventId,
      inviteCode,
      setInviteCode,
      event,
      setEvent,
      isAuthenticated,
      setIsAuthenticated,
      shotsTaken,
      incrementShots,
      resetShots,
      resetSession,
      guestUser,
    }}>
      {children}
    </EventContext.Provider>
  )
}

export function useEvent() {
  const context = useContext(EventContext)
  if (!context) {
    throw new Error('useEvent must be used within EventProvider')
  }
  return context
}
