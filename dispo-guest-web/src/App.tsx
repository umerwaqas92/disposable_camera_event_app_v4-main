import { BrowserRouter, Routes, Route, Navigate, useLocation } from 'react-router-dom'
import { EventProvider } from './contexts/EventContext'
import { Onboarding } from './components/guest/Onboarding'
import { GuestLogin } from './components/guest/GuestLogin'
import { GuestConsent } from './components/guest/GuestConsent'
import { GuestCamera } from './components/guest/GuestCamera'
import { CaptureConfirmation } from './components/guest/CaptureConfirmation'
import { useEffect, useState } from 'react'
import { supabase } from './lib/supabase'
import { useSearchParams } from 'react-router-dom'
import { AnimatePresence, motion } from 'framer-motion'

// Standard Mobile Transition Config
const pageVariants = {
  initial: {
    opacity: 0,
    x: 10, // Slight slide in from right
    scale: 0.99
  },
  in: {
    opacity: 1,
    x: 0,
    scale: 1
  },
  out: {
    opacity: 0,
    x: -10, // Slight slide out to left
    scale: 0.99
  }
}

const pageTransition = {
  type: 'tween',
  ease: 'anticipate',
  duration: 0.3
} as const

function PageTransition({ children }: { children: React.ReactNode }) {
  return (
    <motion.div
      initial="initial"
      animate="in"
      exit="out"
      variants={pageVariants}
      transition={pageTransition}
      className="w-full h-full"
    >
      {children}
    </motion.div>
  )
}

function AuthCallback() {
  const [loading, setLoading] = useState(true)
  const [searchParams] = useSearchParams()
  const joinCode = searchParams.get('join_code')

  useEffect(() => {
    const handleAuthCallback = async () => {
      try {
        const { data } = await supabase.auth.getSession()
        if (data.session) {
          // User is authenticated, redirect to consent with join_code preserved
          const consentUrl = joinCode ? `/consent?join_code=${joinCode}` : '/consent'
          window.location.href = consentUrl
        } else {
          // No session, redirect to login with join_code preserved
          const loginUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
          window.location.href = loginUrl
        }
      } catch (error) {
        console.error('Auth callback error:', error)
        const loginUrl = joinCode ? `/login?join_code=${joinCode}` : '/login'
        window.location.href = loginUrl
      } finally {
        setLoading(false)
      }
    }

    handleAuthCallback()
  }, [joinCode])

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen bg-background-light dark:bg-background-dark">
        <div className="w-8 h-8 border-3 border-primary/30 border-t-primary rounded-full animate-spin"></div>
      </div>
    )
  }

  return null
}

// Inner component to handle useLocation hook usage
function AnimatedRoutes() {
  const location = useLocation()

  return (
    <AnimatePresence mode="wait">
      <Routes location={location} key={location.pathname}>
        <Route 
          path="/" 
          element={
            <PageTransition>
              <Onboarding />
            </PageTransition>
          } 
        />
        <Route 
          path="/login" 
          element={
            <PageTransition>
              <GuestLogin />
            </PageTransition>
          } 
        />
        <Route 
          path="/login/:inviteCode" 
          element={
            <PageTransition>
              <GuestLogin />
            </PageTransition>
          } 
        />
        <Route 
          path="/consent" 
          element={
            <PageTransition>
              <GuestConsent />
            </PageTransition>
          } 
        />
        <Route 
          path="/camera" 
          element={
            <PageTransition>
              <GuestCamera />
            </PageTransition>
          } 
        />
        <Route 
          path="/confirmation" 
          element={
            <PageTransition>
              <CaptureConfirmation />
            </PageTransition>
          } 
        />
        <Route path="/auth/callback" element={<AuthCallback />} />
        <Route path="/host" element={<Navigate to="/" replace />} />
        {/* Catch all - redirect to home */}
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </AnimatePresence>
  )
}

function App() {
  return (
    <EventProvider>
      <BrowserRouter>
        <AnimatedRoutes />
      </BrowserRouter>
    </EventProvider>
  )
}

export default App