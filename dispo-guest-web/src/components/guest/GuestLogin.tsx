import { useEffect, useState } from 'react'
import { useSearchParams } from 'react-router-dom'
import { getEventByInviteCode } from '../../lib/supabase'
import type { Event } from '../../lib/types'
import { useJoinCode } from '../../hooks/useJoinCode'
import { EmailAuthForm } from './EmailAuthForm'

export function GuestLogin() {
  const joinCode = useJoinCode()
  const [searchParams, setSearchParams] = useSearchParams()

  const [inviteCode, setLocalInviteCode] = useState('')
  const [event, setLocalEvent] = useState<Event | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState('')

  // If invite code is in URL, validate it
  useEffect(() => {
    if (joinCode) {
      setLocalInviteCode(joinCode)
      validateInviteCode(joinCode)
    }
  }, [joinCode])

  const validateInviteCode = async (code: string) => {
    setIsLoading(true)
    setError('')

    try {
      const eventData = await getEventByInviteCode(code)

      if (!eventData) {
        setError('Invalid invite code. Please check and try again.')
        setLocalEvent(null)
        return
      }

      setLocalEvent(eventData)
    } catch (err) {
      setError('Failed to validate invite code. Please try again.')
      console.error(err)
    } finally {
      setIsLoading(false)
    }
  }

  const handleJoinEvent = async () => {
    if (!inviteCode || inviteCode.length !== 6) {
      setError('Please enter a valid 6-character invite code.')
      return
    }

    // Update URL with the join code
    searchParams.set('join_code', inviteCode)
    setSearchParams(searchParams)

    await validateInviteCode(inviteCode)
  }

  const handleManualCodeSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    handleJoinEvent()
  }

  // Commented out: Google login
  // const handleGoogleLogin = async () => {
  //   if (!event) {
  //     setError('Please enter a valid invite code first.')
  //     return
  //   }
  //   try {
  //     setIsLoading(true)
  //     await signInWithGoogle(joinCode || undefined)
  //   } catch (err) {
  //     setError('Google sign-in failed. Please try again.')
  //     setIsLoading(false)
  //   }
  // }

  return (
    <div className="relative flex min-h-screen w-full flex-col bg-background-light dark:bg-background-dark font-display">
      {/* Main Scrollable Content -- Header removed, no back button needed */}
      <div className="flex flex-col flex-1 w-full max-w-[480px] mx-auto px-4 pt-8 pb-8">
        {/* Logo Area */}
        <div className="flex flex-col items-center justify-center pb-8">
          <div className="mb-6 flex h-20 w-20 items-center justify-center rounded-full bg-primary/10 dark:bg-primary/20 text-primary shadow-sm">
            <span className="material-symbols-outlined" style={{ fontSize: 40 }}>
              event_available
            </span>
          </div>
          <h1 className="text-text-main-light dark:text-text-main-dark tracking-tight text-2xl font-bold leading-tight text-center mb-2">
            Join an Event
          </h1>
          <p className="text-text-sub-light dark:text-gray-400 text-sm text-center max-w-[300px]">
            Enter your invite code to start capturing photos
          </p>
        </div>

        {/* Event Info or Manual Code Input */}
        {!event ? (
          <>
            {/* Manual Invite Code Input */}
            <form onSubmit={handleManualCodeSubmit} className="flex flex-col gap-5 w-full">
              <label className="flex flex-col gap-2">
                <p className="text-text-main-light dark:text-text-main-dark text-base font-medium leading-normal">
                  Invite Code
                </p>
                <input
                  type="text"
                  value={inviteCode}
                  onChange={(e) => {
                    const value = e.target.value.toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 6)
                    setLocalInviteCode(value)
                    setError('')
                  }}
                  placeholder="ABC123"
                  className="flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-xl text-text-main-light dark:text-text-main-dark focus:outline-0 focus:ring-2 focus:ring-primary/50 focus:border-primary border border-[#e6e0db] dark:border-[#5a4835] bg-white dark:bg-[#2f251b] h-14 placeholder:text-text-sub-light dark:placeholder:text-[#8a7a6a] p-[15px] text-base font-bold text-center tracking-widest font-mono leading-normal transition-all shadow-sm"
                  maxLength={6}
                />
              </label>

              {error && (
                <div className="flex items-center gap-2 p-3 rounded-lg bg-red-50 dark:bg-red-900/20 border border-red-200 dark:border-red-800">
                  <span className="material-symbols-outlined text-red-500 text-xl">error</span>
                  <p className="text-sm text-red-600 dark:text-red-400">{error}</p>
                </div>
              )}

              <button
                type="submit"
                disabled={isLoading || inviteCode.length !== 6}
                className="mt-4 flex w-full items-center justify-center rounded-xl bg-primary py-4 px-6 text-white text-lg font-bold shadow-lg shadow-orange-500/20 hover:bg-orange-600 focus:ring-4 focus:ring-primary/30 transition-all active:scale-[0.98] disabled:opacity-50 disabled:cursor-not-allowed"
              >
                {isLoading ? 'Validating...' : 'Continue'}
              </button>
            </form>
          </>
        ) : (
          <>
            {/* Event Card */}
            <div className="flex items-stretch justify-between gap-4 rounded-xl bg-white dark:bg-[#2c2219] p-4 shadow-[0_2px_8px_rgba(0,0,0,0.08)] border border-gray-100 dark:border-white/5 mb-6">
              <div className="flex flex-col justify-center gap-1 flex-[2_2_0px]">
                <p className="text-text-main-light dark:text-white text-lg font-bold leading-tight">
                  {event.name}
                </p>
                <div className="flex items-center gap-1.5 mt-1">
                  <span className="material-symbols-outlined text-primary text-[16px]">key</span>
                  <p className="text-text-sub-light dark:text-gray-400 text-sm font-medium leading-normal font-mono">
                    CODE: #{event.invite_code}
                  </p>
                </div>
              </div>
              {event.cover_url && (
                <div
                  className="w-24 h-24 bg-center bg-no-repeat bg-cover rounded-lg flex-none shadow-inner"
                  style={{ backgroundImage: `url('${event.cover_url}')` }}
                />
              )}
            </div>

            {/* Commented out: Auth Method Toggle */}
            {/* <div className="flex gap-2 p-1 bg-gray-100 dark:bg-white/5 rounded-xl mb-4">
              <button type="button" className="flex-1 py-2.5 px-4 rounded-lg font-bold text-sm">Google</button>
              <button type="button" className="flex-1 py-2.5 px-4 rounded-lg font-bold text-sm">Email</button>
            </div> */}

            {/* Commented out: Google Sign-In Button */}
            {/* <button onClick={handleGoogleLogin} disabled={isLoading} className="...">
              <svg>...</svg>
              Continue with Google
            </button> */}

            {/* Email Auth Form */}
            <EmailAuthForm />

            {/* Privacy Note */}
            <div className="mt-6 p-4 rounded-xl bg-background-light dark:bg-white/5">
              <div className="flex items-start gap-3">
                <span className="material-symbols-outlined text-text-sub-light dark:text-gray-400 text-xl">
                  info
                </span>
                <p className="text-sm text-text-sub-light dark:text-gray-400">
                  Your sign-in is temporary and only lasts while this tab is open. No account is created.
                </p>
              </div>
            </div>

            {/* Change Code */}
            <button
              onClick={() => {
                setLocalEvent(null)
                setLocalInviteCode('')
                // Remove join_code from URL
                searchParams.delete('join_code')
                setSearchParams(searchParams)
              }}
              className="mt-4 text-center text-sm font-medium text-primary hover:text-orange-600 transition-colors"
            >
              Enter a different code
            </button>
          </>
        )}
      </div>
    </div>
  )
}
