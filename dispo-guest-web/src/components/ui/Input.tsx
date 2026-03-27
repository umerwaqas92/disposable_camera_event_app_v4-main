import React from 'react'

interface InputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label?: string
  error?: string
  icon?: React.ReactNode
}

export function Input({ label, error, icon, className = '', ...props }: InputProps) {
  return (
    <label className="flex flex-col gap-2">
      {label && (
        <p className="text-text-main-light dark:text-text-main-dark text-base font-medium leading-normal">
          {label}
        </p>
      )}
      <div className={`flex items-stretch rounded-xl shadow-sm overflow-hidden border ${error ? 'border-red-500' : 'border-[#e6e0db] dark:border-[#5a4835]'} focus-within:ring-2 focus-within:ring-primary/50 focus-within:border-primary transition-all bg-white dark:bg-[#2f251b]`}>
        <input
          className="flex-1 resize-none overflow-hidden rounded-l-xl text-text-main-light dark:text-text-main-dark focus:outline-none focus:ring-0 border-none bg-transparent h-14 placeholder:text-text-sub-light dark:placeholder:text-[#8a7a6a] p-[15px] text-base font-normal leading-normal"
          {...props}
        />
        {icon && (
          <div className="text-text-sub-light dark:text-[#a08c75] flex items-center justify-center px-[15px] bg-transparent">
            {icon}
          </div>
        )}
      </div>
      {error && (
        <p className="text-red-500 text-sm mt-1">{error}</p>
      )}
    </label>
  )
}
