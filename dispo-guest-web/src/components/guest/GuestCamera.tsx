import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { uploadPhoto, getEventFolders, getEventByInviteCode, getEventPhotoCount, getGuestUser } from '../../lib/supabase'
import type { Folder, Event } from '../../lib/types'
import { getFilter } from '../../lib/filters'
import { getAllowedFilters } from '../../lib/types'
import { useJoinCode } from '../../hooks/useJoinCode'

// Get CSS filter for video preview and canvas capture (WYSIWYG)
function getCssFilter(filterName: string): string {
  switch (filterName) {
    case 'Noir B&W':
      return 'grayscale(100%) contrast(1.2) brightness(0.9)'
    case 'Vivid Pop':
      return 'saturate(1.5) contrast(1.1) brightness(1.05)'
    case 'Disposable':
      return 'contrast(1.1) brightness(1.1) sepia(0.2) saturate(0.8)'
    case 'Vintage 90s':
    default:
      return 'sepia(0.4) contrast(1.1) brightness(0.9) saturate(0.9)'
  }
}

export function GuestCamera() {
  const navigate = useNavigate()
  const joinCode = useJoinCode()
  const videoRef = useRef<HTMLVideoElement>(null)
  const canvasRef = useRef<HTMLCanvasElement>(null)

  const [stream, setStream] = useState<MediaStream | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [event, setEvent] = useState<Event | null>(null)
  const [folders, setFolders] = useState<Folder[]>([])
  const [selectedFolderId, setSelectedFolderId] = useState<string | null>(null)
  
  // UI States
  const [isCapturing, setIsCapturing] = useState(false) // Uploading process
  const [isLoadingFolders, setIsLoadingFolders] = useState(true)
  
  // Review State
  const [reviewImageUrl, setReviewImageUrl] = useState<string | null>(null)
  const [capturedBlob, setCapturedBlob] = useState<Blob | null>(null)

  // Filter states
  const [allowedFilters, setAllowedFilters] = useState<string[]>([])
  const [selectedFilter, setSelectedFilter] = useState<string>('Vintage 90s')

  // Photo count state
  const [shotsTaken, setShotsTaken] = useState(0)

  const totalShots = event?.roll_size || 24
  const shotsRemaining = totalShots - shotsTaken

  const currentFilter = getFilter(selectedFilter)
  const activeFilterStyle = getCssFilter(selectedFilter)

  useEffect(() => {
    // Check if guest user exists, if not redirect to login
    const guestUser = getGuestUser()
    if (!guestUser) {
      const loginUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
      navigate(loginUrl, { replace: true })
      return
    }
    
    startCamera()
    return () => {
      stopCamera()
    }
  }, [joinCode, navigate])

  // Fetch event data when joinCode is available
  useEffect(() => {
    if (joinCode) {
      fetchEvent()
    } else {
      setIsLoadingFolders(false)
      setError('No invite code found. Please join an event first.')
    }
  }, [joinCode])

  // Fetch folders and photo count when event is loaded
  useEffect(() => {
    if (event?.id) {
      fetchFolders()
      fetchPhotoCount()
      // Parse allowed filters from event
      const filters = getAllowedFilters(event)
      setAllowedFilters(filters)
      if (filters.length > 0 && !filters.includes(selectedFilter)) {
        setSelectedFilter(filters[0])
      }
    } else {
      setIsLoadingFolders(false)
    }
  }, [event?.id])

  const fetchEvent = async () => {
    if (!joinCode) return
    try {
      const eventData = await getEventByInviteCode(joinCode)
      if (!eventData) {
        setError('Event not found. Please check your invite code.')
        return
      }
      setEvent(eventData)
    } catch (err) {
      console.error('Failed to fetch event:', err)
      setError('Failed to load event. Please try again.')
    }
  }

  const fetchPhotoCount = async () => {
    if (!event?.id) return
    try {
      const count = await getEventPhotoCount(event.id)
      setShotsTaken(count)
    } catch (err) {
      console.error('Failed to fetch photo count:', err)
    }
  }

  const fetchFolders = async () => {
    if (!event?.id) {
      setIsLoadingFolders(false)
      return
    }
    try {
      setIsLoadingFolders(true)
      const fetchedFolders = await getEventFolders(event.id)
      setFolders(fetchedFolders)
      if (fetchedFolders.length > 0) {
        setSelectedFolderId(fetchedFolders[0].id)
      }
    } catch (err) {
      console.error('Failed to fetch folders:', err)
    } finally {
      setIsLoadingFolders(false)
    }
  }

  const startCamera = async () => {
    if (stream) return

    try {
      const mediaStream = await navigator.mediaDevices.getUserMedia({
        video: {
          facingMode: 'environment',
          width: { ideal: 1920 },
          height: { ideal: 1080 },
        },
        audio: false,
      })
      setStream(mediaStream)
      if (videoRef.current) {
        videoRef.current.srcObject = mediaStream
      }
    } catch (err) {
      setError('Camera access denied. Please enable camera permissions.')
      console.error('Camera error:', err)
    }
  }

  const stopCamera = () => {
    if (stream) {
      stream.getTracks().forEach((track) => track.stop())
      setStream(null)
    }
  }

  const capturePhoto = async () => {
    if (shotsRemaining <= 0 || isCapturing) return

    try {
      const video = videoRef.current
      const canvas = canvasRef.current

      if (!video || !canvas) {
        throw new Error('Camera not ready')
      }

      canvas.width = video.videoWidth
      canvas.height = video.videoHeight

      const ctx = canvas.getContext('2d')
      if (!ctx) throw new Error('Could not get canvas context')

      // Use ctx.filter to apply the exact same CSS filter as the preview
      ctx.filter = activeFilterStyle
      ctx.drawImage(video, 0, 0)
      ctx.filter = 'none' // Reset filter

      // Convert to blob
      canvas.toBlob((blob) => {
        if (!blob) return
        setCapturedBlob(blob)
        setReviewImageUrl(URL.createObjectURL(blob))
      }, 'image/jpeg', 0.9)
    } catch (err) {
      console.error('Capture error:', err)
      setError('Failed to capture photo. Please try again.')
    }
  }

  const confirmPhoto = async () => {
    if (!capturedBlob || !event) return

    setIsCapturing(true)

    try {
      const file = new File([capturedBlob], `photo_${Date.now()}.jpg`, { type: 'image/jpeg' })
      
      await uploadPhoto(file, event.id, selectedFolderId || undefined)
      
      // Navigate to confirmation with join_code preserved
      const confirmationUrl = joinCode ? `/confirmation?join_code=${joinCode}` : '/confirmation'
      // Pass the preview URL so we don't need to re-fetch/download immediately
      navigate(confirmationUrl, { state: { photoUrl: reviewImageUrl } })
    } catch (err) {
      console.error('Upload error:', err)
      const errorMessage = err instanceof Error ? err.message : 'Failed to upload photo. Please try again.'
      setError(errorMessage)
      setIsCapturing(false)
    }
  }

  const retakePhoto = () => {
    setReviewImageUrl(null)
    setCapturedBlob(null)
    setIsCapturing(false)
  }

  return (
    <div className="relative flex h-screen w-full flex-col bg-background-light dark:bg-background-dark text-text-main-light dark:text-white font-display overflow-hidden select-none">
      {/* Header */}
      <header className="flex items-center justify-between px-6 pt-6 pb-2 z-10">
        <div className="w-10"></div>
        <div className="flex flex-col items-center">
          <h1 className="text-lg font-bold leading-tight tracking-tight">
            {event?.name || 'Event'}
          </h1>
        </div>
        <button
          onClick={() => {
            const backUrl = joinCode ? `/consent?join_code=${joinCode}` : '/consent'
            navigate(backUrl)
          }}
          className="flex w-10 h-10 items-center justify-center rounded-full bg-black/5 dark:bg-white/10 text-inherit hover:bg-black/10 dark:hover:bg-white/20 transition-colors"
        >
          <span className="material-symbols-outlined">close</span>
        </button>
      </header>

      {/* Main Content */}
      <main className="flex-1 px-4 py-2 flex flex-col items-center justify-center min-h-0">
        <div className="relative w-full h-full rounded-3xl overflow-hidden bg-black shadow-lg ring-1 ring-black/5 dark:ring-white/5">
          {error ? (
            <div className="absolute inset-0 flex items-center justify-center bg-black/80 text-white p-6 text-center z-50">
              <div>
                <span className="material-symbols-outlined text-4xl mb-2">error</span>
                <p className="text-sm">{error}</p>
                <div className="flex gap-2 justify-center mt-4">
                  <button
                    onClick={() => setError(null)}
                    className="px-4 py-2 bg-white/20 rounded-lg text-white text-sm font-bold"
                  >
                    Dismiss
                  </button>
                  <button
                    onClick={startCamera}
                    className="px-4 py-2 bg-primary rounded-lg text-white text-sm font-bold"
                  >
                    Try Again
                  </button>
                </div>
              </div>
            </div>
          ) : (
            <>
              {/* Layer 1: Live Video Feed (Always active to keep stream ready, hidden when reviewing) */}
              <video
                ref={videoRef}
                autoPlay
                playsInline
                muted
                className={`absolute inset-0 w-full h-full object-cover ${reviewImageUrl ? 'invisible' : 'visible'}`}
                style={{ filter: activeFilterStyle }}
              />

              {/* Layer 2: Captured Review Image */}
              {reviewImageUrl && (
                <img
                  src={reviewImageUrl}
                  alt="Review"
                  className="absolute inset-0 w-full h-full object-cover z-20"
                />
              )}

              {/* Layer 3: Review UI Overlay (Only when reviewing) */}
              {reviewImageUrl && (
                <div className="absolute inset-0 z-30 flex flex-col justify-between p-6 bg-black/20 backdrop-blur-[2px]">
                  {/* Top Bar Actions */}
                  <div className="flex justify-between w-full">
                    <button
                      onClick={retakePhoto}
                      disabled={isCapturing}
                      className="flex h-12 w-12 items-center justify-center rounded-full bg-black/50 text-white backdrop-blur-md hover:bg-black/60 transition-all active:scale-95"
                    >
                      <span className="material-symbols-outlined">close</span>
                    </button>
                    
                    <button
                      onClick={confirmPhoto}
                      disabled={isCapturing}
                      className="flex h-12 w-12 items-center justify-center rounded-full bg-primary text-white shadow-lg hover:bg-orange-600 transition-all active:scale-95 disabled:opacity-50"
                    >
                      {isCapturing ? (
                        <div className="h-5 w-5 animate-spin rounded-full border-2 border-white/30 border-t-white"></div>
                      ) : (
                        <span className="material-symbols-outlined">check</span>
                      )}
                    </button>
                  </div>
                  
                  {/* Bottom Text */}
                  <div className="text-center pb-8">
                     <p className="text-white font-medium drop-shadow-md bg-black/30 inline-block px-3 py-1 rounded-full text-sm">
                       {isCapturing ? 'Developing...' : 'Tap check to confirm'}
                     </p>
                  </div>
                </div>
              )}

              {/* Layer 4: Camera UI Overlay (Only when NOT reviewing) */}
              {!reviewImageUrl && (
                <>
                  <div className="absolute inset-0 bg-orange-500/10 mix-blend-overlay pointer-events-none"></div>
                  <div className="absolute inset-0 bg-gradient-to-t from-black/20 via-transparent to-black/10 pointer-events-none"></div>
                  <div className="absolute inset-0 camera-grid pointer-events-none opacity-50"></div>
                  <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-16 h-16 border border-white/50 rounded-lg opacity-60 pointer-events-none"></div>

                  {/* Filter Badge */}
                  <button
                    onClick={() => {
                      const currentIndex = allowedFilters.indexOf(selectedFilter)
                      const nextIndex = (currentIndex + 1) % allowedFilters.length
                      setSelectedFilter(allowedFilters[nextIndex])
                    }}
                    className="absolute top-4 left-0 right-0 flex justify-center pointer-events-auto"
                  >
                    <div className="flex items-center gap-2 px-3 py-1.5 rounded-full bg-black/40 backdrop-blur-md border border-white/10 shadow-sm">
                      <span className="material-symbols-outlined text-white text-[16px]">auto_fix_high</span>
                      <span className="text-white text-xs font-medium tracking-wide">
                        Filter: {currentFilter?.name || selectedFilter}
                      </span>
                    </div>
                  </button>
                </>
              )}
            </>
          )}

          {/* Hidden canvas for capture */}
          <canvas ref={canvasRef} className="hidden" />
        </div>
      </main>

      {/* Footer - Controls (Hidden when reviewing) */}
      <footer className={`flex flex-col gap-4 px-6 pt-2 pb-8 ${reviewImageUrl ? 'opacity-0 pointer-events-none hidden' : 'opacity-100'}`}>
        {/* Folder Selection */}
        <div className="w-full flex justify-center pb-1">
          <div className="flex flex-col items-center gap-1.5">
            <span className="text-[10px] font-bold uppercase tracking-widest text-text-sub-light dark:text-gray-500">
              Save to Folder
            </span>
            {isLoadingFolders ? (
              <div className="flex items-center bg-gray-200/50 dark:bg-white/5 rounded-full px-4 py-2 border border-black/5 dark:border-white/5 backdrop-blur-sm">
                <span className="text-xs text-gray-500 dark:text-gray-400">Loading folders...</span>
              </div>
            ) : folders.length === 0 ? (
              <div className="flex items-center bg-gray-200/50 dark:bg-white/5 rounded-full px-4 py-2 border border-black/5 dark:border-white/5 backdrop-blur-sm">
                <span className="text-xs text-gray-500 dark:text-gray-400">No folders</span>
              </div>
            ) : (
              <div className="flex items-center bg-gray-200/50 dark:bg-white/5 rounded-full p-1 gap-1 border border-black/5 dark:border-white/5 backdrop-blur-sm">
                {folders.map((folder) => (
                  <button
                    key={folder.id}
                    onClick={() => setSelectedFolderId(folder.id)}
                    className={`px-3 py-1.5 rounded-full text-xs font-medium transition-colors ${
                      selectedFolderId === folder.id
                        ? 'bg-primary text-white shadow-sm'
                        : 'text-gray-500 dark:text-gray-400 hover:bg-black/5 dark:hover:bg-white/5'
                    }`}
                  >
                    {folder.name}
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Shutter & Shot Counter */}
        <div className="flex items-end justify-between w-full px-2">
          {/* Shot Counter */}
          <div className="flex flex-col gap-1 w-24">
            <div className="flex items-baseline gap-1">
              <span className="text-4xl font-extrabold text-primary tracking-tighter leading-none">
                {shotsRemaining}
              </span>
              <span className="text-lg font-bold text-text-sub-light dark:text-gray-400">
                /{totalShots}
              </span>
            </div>
            <span className="text-xs font-semibold text-text-sub-light dark:text-gray-400 uppercase tracking-wider">
              Shots Left
            </span>
          </div>

          {/* Shutter Button */}
          <div className="relative flex items-center justify-center">
            <div className="absolute inset-0 rounded-full border-[3px] border-[#e6e0db] dark:border-gray-600"></div>
            <button
              onClick={capturePhoto}
              disabled={shotsRemaining <= 0 || isCapturing}
              className="relative w-20 h-20 rounded-full bg-primary shadow-xl flex items-center justify-center active:scale-95 transition-transform duration-100 ease-in-out focus:outline-none focus:ring-4 focus:ring-primary/30 z-10 m-2 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <div className="w-[72px] h-[72px] rounded-full border-[3px] border-white/90 bg-transparent"></div>
            </button>
          </div>

          <div className="w-24" />
        </div>

        <div className="text-center">
          <p className="text-xs text-gray-400 dark:text-gray-500 font-medium">
            Tap shutter to capture
          </p>
        </div>
      </footer>
    </div>
  )
}