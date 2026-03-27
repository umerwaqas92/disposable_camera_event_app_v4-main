import { useState, useEffect } from 'react'
import { useNavigate } from 'react-router-dom'
import { useJoinCode } from '../../hooks/useJoinCode'
import { Button } from '../ui/Button'
import type { OnboardingSlide } from '../../lib/types'

const slides: OnboardingSlide[] = [
  {
    id: 1,
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCUMb1aUQIsJ2lobVE3Wh9Xpw9mDE5Glqutdu_77ashyqa1V4oZ78P7zttNwTXfZq4T11iOGCGQG8XVH36bgBCD7Vc96D2o6GlOBq5dKiVAOflLii4IHfTNqkIbmn-gQfynxim4mceS6bqRQyCs4IRlRRfPOU-CKT5xa-ZWLk4sGHh1EJ6KdRQwXZR5XrcSiPMy1gp_X_9kbk_u0N9jlyedTHWeb0Opql4nCAopRqIrX_O6OoEM9qS_6S5a5SFI6w2wgR9FSdpbXEw',
    title: 'POV: The best party ever.',
    description: 'Capture the vibe, not just the pose.',
  },
  {
    id: 2,
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCtxGOJP3JMuTG1q5wuE5ZKZ1RxAYbNGJ_QMpx_FjSXz52bpaaEtKOUGoqTJEm-po-5Um0I_iWo90WLCw2e-pu7det3BiZa9ZoH21EzJS7J-DaavLsEjSh2P9Cy2NozAztfAYgf52Ti5OE_DQbcUnktZ2l0k0Q6JBLFnBMeQ-m301gfDdoCHd0-Wyb1q6pg4aTHATu-JUDKwUDuyKTJxOeJ-db-10wra-sJ59HQxqzYhz6SYjGne0awDUbr0W0XHtd_KN_u6SaGntc',
    title: 'One shot. No retakes.',
    description: 'Authentic moments only. No filters allowed.',
  },
  {
    id: 3,
    imageUrl: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCoGSnFrsufM9QCOhuCMtywbdWvx8oUEz_Cs-13U3sBNmy2UT9RJas3bi6ouPjblwL1woXuUo_oKdz1vi5rx7AOt3IKZ7cds28DYOcjmsPd5LLobafcQcMC0P-brvGqksGVdYYpSPtRK4l4k4MB5ACrwjT9gLK8UBhcKKVcuyl5zagmQV180zAMpm97ho0poVTCERdqJPhtJowCVRXlbUwhHVP7gW4SsFsYaCJgA0BSolIatqU0icmu0qbaoqzxn8vW86_ejL6VAnQ',
    title: 'Develops tomorrow at 9AM.',
    description: 'Relive the night together the next morning.',
  },
]

const features = [
  { icon: 'qr_code_scanner', title: 'INSTANT', description: 'Scan to Join' },
  { icon: 'block', title: 'RAW', description: 'No Retakes' },
  { icon: 'hourglass_top', title: 'DELAY', description: 'Wait for it' },
]

export function Onboarding() {
  const [currentIndex, setCurrentIndex] = useState(0)
  const navigate = useNavigate()
  const joinCode = useJoinCode()

  // Auto-redirect to login if join_code is in URL
  useEffect(() => {
    if (joinCode) {
      navigate(`/login?join_code=${joinCode}`, { replace: true })
    }
  }, [joinCode, navigate])

  const handleJoinEvent = () => {
    // Navigate to login (join_code will be preserved by login component)
    navigate('/login')
  }

  return (
    <div className="relative flex min-h-screen w-full flex-col overflow-x-hidden max-w-md mx-auto shadow-2xl bg-background-light dark:bg-background-dark">
      {/* Header */}
      <header className="pt-8 pb-4 px-6 flex justify-center items-center">
        <h1 className="text-3xl font-extrabold tracking-tight text-text-main-light dark:text-text-main-dark">
          DISPO
        </h1>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 flex flex-col gap-8 pb-8">
        {/* Carousel Section */}
        <div className="w-full pl-6">
          <div
            className="flex overflow-x-auto gap-4 pb-4 pr-6 no-scrollbar snap-x snap-mandatory"
            onScroll={(e) => {
              const container = e.currentTarget
              const index = Math.round(container.scrollLeft / container.offsetWidth)
              setCurrentIndex(index)
            }}
          >
            {slides.map((slide) => (
              <div
                key={slide.id}
                className="snap-center shrink-0 w-[85%] sm:w-[300px] flex flex-col gap-4"
              >
                <div
                  className="w-full aspect-[3/4] bg-center bg-cover rounded-xl shadow-sm relative overflow-hidden group"
                  style={{ backgroundImage: `url('${slide.imageUrl}')` }}
                >
                  <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent"></div>
                </div>
                <div>
                  <h3 className="text-lg font-bold leading-tight mb-1 text-text-main-light dark:text-text-main-dark">
                    {slide.title}
                  </h3>
                  <p className="text-sm font-medium leading-normal text-text-sub-light dark:text-text-sub-dark">
                    {slide.description}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Page Indicator */}
        <div className="flex justify-center gap-2 px-6">
          {slides.map((_, index) => (
            <div
              key={index}
              className={`h-2 rounded-full transition-all duration-300 ${
                index === currentIndex
                  ? 'w-6 bg-primary'
                  : 'w-2 bg-gray-300 dark:bg-gray-600'
              }`}
            />
          ))}
        </div>

        {/* Features Grid */}
        <div className="px-6">
          <div className="grid grid-cols-3 gap-3">
            {features.map((feature) => (
              <div
                key={feature.title}
                className="flex flex-col items-center text-center gap-2 p-3 rounded-lg bg-surface-light dark:bg-surface-dark border border-[#e6e0db] dark:border-gray-700 shadow-sm"
              >
                <span className="material-symbols-outlined text-primary text-3xl">
                  {feature.icon}
                </span>
                <div>
                  <h4 className="text-xs font-bold uppercase tracking-wider text-text-main-light dark:text-text-main-dark mb-0.5">
                    {feature.title}
                  </h4>
                  <p className="text-[10px] leading-tight text-text-sub-light dark:text-text-sub-dark">
                    {feature.description}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Action Buttons */}
        <div className="mt-auto px-6 flex flex-col gap-3">
          <Button onClick={handleJoinEvent} fullWidth>
            <span className="material-symbols-outlined">camera_alt</span>
            <span>Join an Event</span>
          </Button>

          <button
            className="w-full h-14 bg-transparent border-2 border-primary/30 hover:bg-primary/5 active:scale-[0.98] transition-all rounded-xl flex items-center justify-center gap-2"
            onClick={() => navigate('/host')}
          >
            <span className="text-primary text-base font-bold tracking-wide">
              Host a Party
            </span>
          </button>
        </div>

        {/* Footer Meta */}
        <div className="text-center px-6 pb-2">
          <p className="text-sm font-medium text-text-sub-light dark:text-text-sub-dark">
            Already have an account?{' '}
            <button
              onClick={() => {
                const loginUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
                navigate(loginUrl)
              }}
              className="text-primary hover:text-orange-600 font-bold ml-1 transition-colors"
            >
              Log in
            </button>
          </p>
        </div>
      </main>
    </div>
  )
}
