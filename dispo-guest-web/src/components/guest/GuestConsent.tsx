import { useState, useEffect } from 'react'
import { useNavigate } from 'react-router-dom'
import { getEventByInviteCode, getGuestUser } from '../../lib/supabase'
import type { Event } from '../../lib/types'
import { useJoinCode } from '../../hooks/useJoinCode'

const privacyFeatures = [
  {
    icon: 'location_off',
    title: 'No GPS Tracking',
    description: 'Location data is never recorded.',
  },
  {
    icon: 'fingerprint_off',
    title: 'Anonymous Metadata',
    description: 'EXIF data is stripped instantly.',
  },
  {
    icon: 'hourglass_bottom',
    title: 'Auto-Expiry',
    description: 'Event album locks in 24 hours.',
  },
]

export function GuestConsent() {
  const navigate = useNavigate()
  const joinCode = useJoinCode()
  const [event, setEvent] = useState<Event | null>(null)
  const [agreedToTerms, setAgreedToTerms] = useState(false)

  useEffect(() => {
    // Check if guest user exists, if not redirect to login
    const guestUser = getGuestUser()
    if (!guestUser) {
      const loginUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
      navigate(loginUrl, { replace: true })
      return
    }
    
    if (joinCode) {
      fetchEvent()
    }
  }, [joinCode, navigate])

  const fetchEvent = async () => {
    if (!joinCode) return
    try {
      const eventData = await getEventByInviteCode(joinCode)
      if (!eventData) {
        console.error('Event not found for invite code:', joinCode)
        return
      }
      setEvent(eventData)
    } catch (err) {
      console.error('Failed to fetch event:', err)
    }
  }

  const handleAccept = () => {
    if (!agreedToTerms) return
    const cameraUrl = joinCode ? `/camera?join_code=${joinCode}` : '/camera'
    navigate(cameraUrl)
  }

  return (
    <div className="relative flex h-full min-h-screen w-full flex-col bg-background-light dark:bg-background-dark font-display">
      {/* TopAppBar */}
      <header className="flex items-center p-4 pb-2 justify-between sticky top-0 z-10 bg-white/90 dark:bg-[#1a120b]/90 backdrop-blur-sm">
        <button
          onClick={() => {
            const backUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
            navigate(backUrl)
          }}
          className="text-text-main-light dark:text-white flex size-12 shrink-0 items-center justify-center rounded-full hover:bg-gray-100 dark:hover:bg-white/10 transition-colors"
        >
          <span className="material-symbols-outlined text-[24px]">arrow_back_ios_new</span>
        </button>
        <h2 className="text-text-main-light dark:text-white text-lg font-bold leading-tight tracking-[-0.015em] flex-1 text-center pr-12">
          Join Event
        </h2>
      </header>

      {/* Main Content Scroll Area */}
      <main className="flex-1 overflow-y-auto pb-32">
        {/* HeadlineText */}
        <div className="px-4 pt-4 pb-2">
          <h3 className="text-text-main-light dark:text-gray-100 tracking-tight text-2xl font-bold leading-tight">
            You are joining {event?.name || '...'}
          </h3>
        </div>

        <div className="h-4"></div>

        {/* Privacy TitleText */}
        <div className="px-4 pb-2">
          <h2 className="text-text-main-light dark:text-white text-lg font-bold leading-tight tracking-[-0.015em]">
            Safe &amp; Private Capture
          </h2>
          <p className="text-text-sub-light dark:text-gray-400 text-sm mt-1">
            Your privacy is built-in by design.
          </p>
        </div>

        {/* Privacy Value Props (TextGrid) */}
        <div className="grid grid-cols-1 gap-3 p-4 pt-2">
          {privacyFeatures.map((feature) => (
            <div
              key={feature.title}
              className="flex items-center gap-4 rounded-xl bg-background-light dark:bg-white/5 p-4 border border-transparent dark:border-white/5"
            >
              <div className="flex items-center justify-center size-12 rounded-full bg-primary/10 dark:bg-primary/20 shrink-0">
                <span className="material-symbols-outlined text-primary text-[24px]">
                  {feature.icon}
                </span>
              </div>
              <div className="flex flex-col gap-0.5">
                <h2 className="text-text-main-light dark:text-white text-base font-bold leading-tight">
                  {feature.title}
                </h2>
                <p className="text-text-sub-light dark:text-gray-400 text-sm font-normal leading-normal">
                  {feature.description}
                </p>
              </div>
            </div>
          ))}
        </div>

        {/* Legal / Consent Checkbox Area */}
        <div className="px-4 py-2">
          <label className="flex items-start gap-3 p-3 rounded-lg hover:bg-gray-50 dark:hover:bg-white/5 transition-colors cursor-pointer select-none group">
            <div className="relative flex items-center mt-0.5">
              <input
                type="checkbox"
                checked={agreedToTerms}
                onChange={(e) => setAgreedToTerms(e.target.checked)}
                className="peer h-5 w-5 cursor-pointer appearance-none rounded-md border-2 border-gray-300 dark:border-gray-600 transition-all checked:border-primary checked:bg-primary focus:ring-2 focus:ring-primary/20 focus:ring-offset-1 dark:focus:ring-offset-gray-900"
              />
              <span className="material-symbols-outlined absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 text-white text-[16px] opacity-0 peer-checked:opacity-100 pointer-events-none transition-opacity font-bold">
                check
              </span>
            </div>
            <div className="text-sm leading-snug text-[#4e463f] dark:text-gray-300 group-hover:text-text-main-light dark:group-hover:text-white transition-colors">
              I agree to share photos taken in this session with the event host and understand they will be visible to other guests.
            </div>
          </label>
        </div>
      </main>

      {/* Fixed Bottom Action Area */}
      <div className="fixed bottom-0 left-0 right-0 max-w-md mx-auto w-full p-4 bg-white dark:bg-[#1a120b] border-t border-gray-100 dark:border-white/5">
        <button
          onClick={handleAccept}
          disabled={!agreedToTerms}
          className="flex w-full items-center justify-center rounded-xl bg-primary px-4 py-4 text-base font-bold tracking-wide text-white shadow-lg shadow-primary/30 transition-transform active:scale-[0.98] hover:bg-primary/90 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <span className="mr-2">Accept &amp; Open Camera</span>
          <span className="material-symbols-outlined text-[20px]">photo_camera</span>
        </button>
        <button
          onClick={() => {
            const backUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
            navigate(backUrl)
          }}
          className="mt-3 w-full text-center text-sm font-medium text-text-sub-light dark:text-gray-400 hover:text-text-main-light dark:hover:text-white transition-colors py-2"
        >
          Cancel
        </button>
      </div>
    </div>
  )
}
