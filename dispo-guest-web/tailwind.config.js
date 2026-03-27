import type { Config } from 'tailwindcss'

const config: Config = {
  darkMode: 'class',
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        primary: '#ec7f13',
        'background-light': '#f8f7f6',
        'background-dark': '#221910',
        'surface-light': '#ffffff',
        'surface-dark': '#2d241b',
        'text-main-light': '#181411',
        'text-main-dark': '#f8f7f6',
        'text-sub-light': '#897561',
        'text-sub-dark': '#b0a69e',
      },
      fontFamily: {
        display: ['Plus Jakarta Sans', 'sans-serif'],
      },
      borderRadius: {
        'DEFAULT': '0.25rem',
        'lg': '0.5rem',
        'xl': '0.75rem',
        'full': '9999px',
      },
    },
  },
}

export default config
