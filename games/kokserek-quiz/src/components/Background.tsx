// Static atmospheric backdrop: two soft colour fields + faint grid. Cheap to paint.
export function Background() {
  return (
    <div aria-hidden className="pointer-events-none fixed inset-0 -z-10 overflow-hidden bg-ink-900">
      <div className="absolute -top-40 left-1/2 h-[560px] w-[900px] -translate-x-1/2 rounded-full opacity-40 blur-3xl"
        style={{ background: 'radial-gradient(closest-side, rgb(79 134 255 / 0.45), transparent)' }} />
      <div className="absolute -bottom-56 -right-40 h-[520px] w-[620px] rounded-full opacity-30 blur-3xl"
        style={{ background: 'radial-gradient(closest-side, rgb(139 108 255 / 0.5), transparent)' }} />
      <div className="absolute inset-0 opacity-[0.07]"
        style={{
          backgroundImage: 'linear-gradient(rgb(148 163 214) 1px, transparent 1px), linear-gradient(90deg, rgb(148 163 214) 1px, transparent 1px)',
          backgroundSize: '56px 56px',
          maskImage: 'radial-gradient(ellipse at 50% 30%, black 20%, transparent 75%)',
          WebkitMaskImage: 'radial-gradient(ellipse at 50% 30%, black 20%, transparent 75%)',
        }} />
    </div>
  )
}
