import { useNavigate, useLocation } from 'react-router-dom'
import { getEventByInviteCode } from '../../lib/supabase'
import type { Event } from '../../lib/types'
import { useJoinCode } from '../../hooks/useJoinCode'
import { useState, useEffect } from 'react'

export function CaptureConfirmation() {
  const navigate = useNavigate()
  const location = useLocation()
  const joinCode = useJoinCode()

  const [event, setEvent] = useState<Event | null>(null)
  const photoUrl = location.state?.photoUrl
  // Use a random photo number for display
  const photoNumber = Math.floor(Math.random() * 27) + 1

  useEffect(() => {
    if (joinCode) {
      fetchEvent()
    }
  }, [joinCode])

  const fetchEvent = async () => {
    if (!joinCode) return
    try {
      const eventData = await getEventByInviteCode(joinCode)
      setEvent(eventData)
    } catch (err) {
      console.error('Failed to fetch event:', err)
    }
  }

  const handleTakeAnother = () => {
    const cameraUrl = joinCode ? `/camera?join_code=${joinCode}` : '/camera'
    navigate(cameraUrl)
  }

  const handleBackToEvent = () => {
    const consentUrl = joinCode ? `/consent?join_code=${joinCode}` : '/consent'
    navigate(consentUrl)
  }

  return (
    <div className="relative flex h-full min-h-screen w-full flex-col bg-background-light dark:bg-background-dark font-display">
      {/* Top Bar with Event Name */}
      <div className="flex items-center p-4 justify-center">
        <h2 className="text-text-main-light dark:text-white text-sm font-bold tracking-wide uppercase opacity-70">
          {event?.name || 'Event'}
        </h2>
      </div>

      {/* Main Content Area: Centered */}
      <div className="flex flex-1 flex-col items-center justify-center px-6 py-8 w-full max-w-md mx-auto">
        {/* Success Icon */}
        <div className="flex items-center justify-center w-20 h-20 rounded-full bg-primary/10 dark:bg-primary/20 mb-6">
          <span className="material-symbols-outlined text-primary text-5xl font-bold">
            check
          </span>
        </div>

        {/* Polaroid Preview with Tilt */}
        <div className="relative w-64 p-3 bg-white dark:bg-neutral-800 shadow-[0_8px_30px_rgb(0,0,0,0.12)] rounded-lg -rotate-2 mb-8 transform transition-transform duration-500 hover:rotate-0">
          <div className="aspect-[4/5] w-full bg-neutral-200 dark:bg-neutral-700 rounded overflow-hidden relative">
            {photoUrl ? (
              <img
                src={photoUrl}
                alt="Captured photo"
                className="absolute inset-0 w-full h-full object-cover"
              />
            ) : (
              <div className="absolute inset-0 flex items-center justify-center">
                <span className="material-symbols-outlined text-neutral-400 text-4xl">
                  image
                </span>
              </div>
            )}
          </div>
          <div className="pt-3 pb-1 text-center">
            <p className="text-xs font-medium text-neutral-400 dark:text-neutral-500 tracking-wider">
              #{String(photoNumber).padStart(3, '0')}
            </p>
          </div>
        </div>

        {/* Headline */}
        <h1 className="text-text-main-light dark:text-white tracking-tight text-[32px] font-extrabold leading-tight text-center mb-2">
          Nice shot!
        </h1>

        {/* Body Text */}
        <p className="text-neutral-600 dark:text-neutral-300 text-base font-normal leading-normal text-center max-w-[280px]">
          Your photo has been successfully added to the event album.
        </p>
      </div>

      {/* Bottom Actions */}
      <div className="flex flex-col gap-3 px-6 pb-10 pt-4 w-full max-w-md mx-auto">
        {/* Primary Action */}
        <button
          onClick={handleTakeAnother}
          className="flex items-center justify-center gap-2 w-full bg-primary hover:bg-orange-600 text-white font-bold text-lg h-14 rounded-full shadow-lg shadow-primary/30 transition-all active:scale-[0.98]"
        >
          <span className="material-symbols-outlined text-2xl">camera_alt</span>
          Take Another Shot
        </button>

        {/* Secondary Action */}
        <button
          onClick={handleBackToEvent}
          className="flex items-center justify-center w-full bg-transparent hover:bg-neutral-100 dark:hover:bg-neutral-800 text-neutral-600 dark:text-neutral-300 font-semibold text-base h-12 rounded-full transition-colors"
        >
          Back to Event
        </button>
      </div>
    </div>
  )
}
