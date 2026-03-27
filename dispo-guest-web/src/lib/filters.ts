// Film stock filter matching Flutter's FilmStockFilters
export interface FilterConfig {
  name: string
  matrix: number[]
  hasNoiseEffect: boolean
  hasVignetteEffect: boolean
}

// Grayscale matrix for Noir B&W
const grayscaleMatrix: number[] = [
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]

// Vivid Pop matrix
const vividMatrix: number[] = [
  1.3, -0.1, -0.1, 0, 10,
  -0.1, 1.3, -0.1, 0, 10,
  -0.1, -0.1, 1.4, 0, 10,
  0, 0, 0, 1, 0,
]

// Vintage 90s / Warm Vintage matrix
const warmVintageMatrix: number[] = [
  0.393, 0.769, 0.189, 0, 0,
  0.349, 0.686, 0.168, 0, 0,
  0.272, 0.534, 0.131, 0, 0,
  0, 0, 0, 1, 0,
]

// Disposable camera matrix
const vintageMatrix: number[] = [
  1.1, 0.0, 0.0, 0, 20,
  0.0, 1.1, 0.0, 0, 20,
  0.0, 0.0, 1.0, 0, 10,
  0, 0, 0, 1, 0,
]

// Filter configs
export const FILTERS: Record<string, FilterConfig> = {
  'Noir B&W': {
    name: 'Noir B&W',
    matrix: grayscaleMatrix,
    hasNoiseEffect: false,
    hasVignetteEffect: false,
  },
  'Vivid Pop': {
    name: 'Vivid Pop',
    matrix: vividMatrix,
    hasNoiseEffect: false,
    hasVignetteEffect: false,
  },
  'Disposable': {
    name: 'Disposable',
    matrix: vintageMatrix,
    hasNoiseEffect: true,
    hasVignetteEffect: true,
  },
  'Vintage 90s': {
    name: 'Vintage 90s',
    matrix: warmVintageMatrix,
    hasNoiseEffect: true,
    hasVignetteEffect: true,
  },
}

// Get filter by film stock name
export function getFilter(filmStockName: string): FilterConfig {
  return FILTERS[filmStockName] || FILTERS['Vintage 90s']
}

// Apply filter to canvas context
export function applyFilterToCanvas(
  ctx: CanvasRenderingContext2D,
  width: number,
  height: number,
  filmStockName: string
): void {
  // Get filter config for potential future use (hasNoiseEffect, hasVignetteEffect)
  void getFilter(filmStockName) // Reserved for future use

  // Apply color matrix filter using SVG filter approach or simple overlay
  // For web, we'll use a simpler approach with overlay colors
  ctx.globalCompositeOperation = 'overlay'

  switch (filmStockName) {
    case 'Noir B&W':
      // Grayscale effect
      ctx.globalCompositeOperation = 'saturation'
      ctx.fillStyle = 'rgba(0, 0, 0, 1)'
      ctx.fillRect(0, 0, width, height)
      break

    case 'Vivid Pop':
      // Vivid saturation boost
      ctx.globalCompositeOperation = 'overlay'
      ctx.fillStyle = 'rgba(255, 100, 50, 0.15)'
      ctx.fillRect(0, 0, width, height)
      break

    case 'Disposable':
      // Cool shadows, warm highlights
      ctx.globalCompositeOperation = 'soft-light'
      ctx.fillStyle = 'rgba(255, 200, 150, 0.1)'
      ctx.fillRect(0, 0, width, height)
      break

    case 'Vintage 90s':
    default:
      // Warm sepia tones
      ctx.globalCompositeOperation = 'overlay'
      ctx.fillStyle = 'rgba(255, 165, 0, 0.12)'
      ctx.fillRect(0, 0, width, height)
      break
  }

  // Reset composite operation
  ctx.globalCompositeOperation = 'source-over'
}
