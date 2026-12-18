// Picks the adapter for this build. Everything else in the game is shared.
import { androidPlatform } from './android'
import { browserPlatform } from './browser'
import type { Platform } from './types'
import { yandexPlatform } from './yandex'

declare const __PLATFORM__: 'browser' | 'yandex' | 'android'
const target = typeof __PLATFORM__ === 'string' ? __PLATFORM__ : 'browser'
export const platform: Platform = target === 'yandex' ? yandexPlatform() : target === 'android' ? androidPlatform() : browserPlatform()
