import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { useJoinCode } from '../../hooks/useJoinCode'

export function EmailAuthForm() {
  const navigate = useNavigate()
  const joinCode = useJoinCode()

  const [email, setEmail] = useState('')
  const [name, setName] = useState('')
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState('')

  const validateEmail = (email: string): boolean => {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
  }

  const validateForm = (): boolean => {
    setError('')

    if (!name.trim()) {
      setError('Please enter your name')
      return false
    }

    if (name.trim().length < 2) {
      setError('Name must be at least 2 characters')
      return false
    }

    if (!validateEmail(email)) {
      setError('Please enter a valid email address')
      return false
    }

    return true
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()

    if (!validateForm()) {
      return
    }

    setIsLoading(true)

    try {
      // Save guest user to localStorage
      const guestUser = {
        email: email.trim().toLowerCase(),
        name: name.trim(),
        joinedAt: new Date().toISOString(),
      }
      localStorage.setItem('guestUser', JSON.stringify(guestUser))

      // Navigate to consent with join_code preserved
      const consentUrl = joinCode ? `/consent?join_code=${joinCode}` : '/consent'
      navigate(consentUrl)
    } catch (err) {
      console.error('Error saving guest user:', err)
      setError('Something went wrong. Please try again.')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <div className="flex flex-col gap-5 w-full">
      {/* Guest Info Form */}
      <form onSubmit={handleSubmit} className="flex flex-col gap-4 w-full">
        <label className="flex flex-col gap-2">
          <p className="text-text-main-light dark:text-text-main-dark text-base font-medium leading-normal">
            Your Name
          </p>
          <input
            type="text"
            value={name}
            onChange={(e) => {
              setName(e.target.value)
              setError('')
            }}
            placeholder="John Doe"
            className="flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-xl text-text-main-light dark:text-text-main-dark focus:outline-0 focus:ring-2 focus:ring-primary/50 focus:border-primary border border-[#e6e0db] dark:border-[#5a4835] bg-white dark:bg-[#2f251b] h-14 placeholder:text-text-sub-light dark:placeholder:text-[#8a7a6a] p-[15px] text-base font-normal leading-normal transition-all shadow-sm"
            autoComplete="name"
          />
        </label>

        <label className="flex flex-col gap-2">
          <p className="text-text-main-light dark:text-text-main-dark text-base font-medium leading-normal">
            Email
          </p>
          <input
            type="email"
            value={email}
            onChange={(e) => {
              setEmail(e.target.value)
              setError('')
            }}
            placeholder="your@email.com"
            className="flex w-full min-w-0 flex-1 resize-none overflow-hidden rounded-xl text-text-main-light dark:text-text-main-dark focus:outline-0 focus:ring-2 focus:ring-primary/50 focus:border-primary border border-[#e6e0db] dark:border-[#5a4835] bg-white dark:bg-[#2f251b] h-14 placeholder:text-text-sub-light dark:placeholder:text-[#8a7a6a] p-[15px] text-base font-normal leading-normal transition-all shadow-sm"
            autoComplete="email"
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
          disabled={isLoading}
          className="mt-2 flex w-full items-center justify-center rounded-xl bg-primary py-4 px-6 text-white text-lg font-bold shadow-lg shadow-orange-500/20 hover:bg-orange-600 focus:ring-4 focus:ring-primary/30 transition-all active:scale-[0.98] disabled:opacity-50 disabled:cursor-not-allowed"
        >
          {isLoading ? (
            <>
              <div className="w-5 h-5 border-2 border-white/30 border-t-white rounded-full animate-spin mr-2" />
              <span>Joining...</span>
            </>
          ) : (
            <span>Join Event</span>
          )}
        </button>
      </form>
    </div>
  )
}
