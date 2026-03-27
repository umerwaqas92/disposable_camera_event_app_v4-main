import React from 'react'

interface CheckboxProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label?: string
}

export function Checkbox({ label, checked, onChange, className = '', ...props }: CheckboxProps) {
  return (
    <label className={`flex items-start gap-3 p-3 rounded-lg hover:bg-gray-50 dark:hover:bg-white/5 transition-colors cursor-pointer select-none group ${className}`}>
      <div className="relative flex items-center mt-0.5">
        <input
          type="checkbox"
          checked={checked}
          onChange={onChange}
          className="peer h-5 w-5 cursor-pointer appearance-none rounded-md border-2 border-gray-300 dark:border-gray-600 transition-all checked:border-primary checked:bg-primary focus:ring-2 focus:ring-primary/20 focus:ring-offset-1 dark:focus:ring-offset-gray-900"
          {...props}
        />
        <span className="material-symbols-outlined absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 text-white text-[16px] opacity-0 peer-checked:opacity-100 pointer-events-none transition-opacity font-bold">
          check
        </span>
      </div>
      {label && (
        <div className="text-sm leading-snug text-text-sub-light dark:text-gray-300 group-hover:text-text-main-light dark:group-hover:text-white transition-colors">
          {label}
        </div>
      )}
    </label>
  )
}
