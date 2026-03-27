import { useSearchParams } from 'react-router-dom'
import { useCallback } from 'react'

/**
 * Hook to get and set join_code from URL search params
 * Usage: const joinCode = useJoinCode() // Returns joinCode or null
 */
export function useJoinCode(): string | null {
  const [searchParams] = useSearchParams()
  return searchParams.get('join_code')
}

/**
 * Hook to navigate while preserving join_code in URL
 * Usage: const navigateWithCode = useNavigateWithJoinCode()
 *        navigateWithCode('/camera')
 */
export function useNavigateWithJoinCode() {
  const [searchParams] = useSearchParams()
  const joinCode = searchParams.get('join_code')

  return useCallback(
    (path: string) => {
      const url = new URL(path, window.location.origin)
      if (joinCode) {
        url.searchParams.set('join_code', joinCode)
      }
      window.location.href = url.toString()
    },
    [joinCode]
  )
}

/**
 * Build a URL path with join_code parameter
 */
export function buildUrlWithJoinCode(path: string, joinCode: string | null): string {
  if (!joinCode) return path
  const url = new URL(path, window.location.origin)
  url.searchParams.set('join_code', joinCode)
  return url.toString()
}
