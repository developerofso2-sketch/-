import { motion, type HTMLMotionProps } from 'framer-motion'
import type { ReactNode, Ref } from 'react'

interface Props extends Omit<HTMLMotionProps<'button'>, 'children'> {
  variant?: 'primary' | 'ghost'
  size?: 'md' | 'lg'
  icon?: ReactNode
  children: ReactNode
  ref?: Ref<HTMLButtonElement>
}

export function Button({ variant = 'primary', size = 'md', icon, children, className = '', ref, ...rest }: Props) {
  const sz = size === 'lg' ? 'h-14 px-7 text-[17px]' : 'h-12 px-5 text-[15px]'
  const v = variant === 'primary' ? 'btn-primary text-white' : 'btn-ghost text-slate-100'
  return (
    <motion.button
      ref={ref}
      whileHover={{ y: -1 }}
      whileTap={{ scale: 0.97 }}
      transition={{ type: 'spring', stiffness: 500, damping: 30 }}
      className={`inline-flex select-none items-center justify-center gap-2.5 rounded-2xl font-semibold tracking-[0.01em] transition-colors ${sz} ${v} ${className}`}
      {...rest}
    >
      {children}
      {icon}
    </motion.button>
  )
}

export function IconButton({ label, children, onClick, active }: { label: string; children: ReactNode; onClick: () => void; active?: boolean }) {
  return (
    <motion.button
      whileTap={{ scale: 0.92 }}
      onClick={onClick}
      aria-label={label}
      title={label}
      aria-pressed={active}
      className="btn-ghost grid h-11 w-11 place-items-center rounded-xl text-slate-200"
    >
      {children}
    </motion.button>
  )
}
