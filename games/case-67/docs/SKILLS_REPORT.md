# Отчёт по Skills

## Существовали до начала
В среде: `session-start-hook`, служебные навыки Claude Code. Игровых навыков не было.

## Изучены репозитории
| Репозиторий | Что взято | Что не взято и почему |
|---|---|---|
| github.com/gamedev-skills/awesome-gamedev-agent-skills | 11 навыков: game-ui-ux, game-feel, audio-design, save-systems, dialogue-systems, camera-systems, create-game-assets, performance-optimization, level-design, input-systems, game-docs | Навыки движков Unity/Godot/Unreal/Roblox/Ebitengine/Phaser — не подходят к своему Canvas-движку; жанровые (RPG, платформер, шутер…) — не наш жанр |
| github.com/LottieFiles/motion-design-skill | motion-design (тайминг, easing, хореография UI) | Экспорт через Creator MCP — у нас анимации в коде |
| github.com/charlie947/motion-graphics-skills | — | Навыки делают маркетинговые ролики (HTML/Three.js → MP4), а не анимацию внутри игры; принципы title sequence использованы в своём навыке cinematic-title-sequences |

Установлены в проект: `.claude/skills/` (Claude Code находит их автоматически при работе с файлами игры — проверено, навыки появились в списке доступных).

## Созданы для проекта (18)
full-stack-game-engineering, cross-platform-single-codebase, game-architecture-and-code-quality, pixel-art-production,
pixel-art-animation, cinematic-title-sequences, cutscene-and-camera-direction, noir-lighting-and-atmosphere,
motion-design-and-kinetic-type, narrative-design-and-dialogue, detective-game-systems, atmospheric-audio-design,
game-ui-ux-case67, save-systems-and-data-migration, game-qa-and-regression, performance-optimization-web,
release-and-build-engineering, narrative-continuity-qa. Маршрутизация задач → навыки: `.claude/skills/SKILL_ROUTING.md`.

## Инструменты
| Есть | Нет |
|---|---|
| Node 22, Vite, TypeScript, vitest, Playwright + Chromium, JDK 21, Gradle, Android SDK 35/36 (установлен), ffmpeg | Aseprite и редакторы спрайтов (нет GUI) — заменены процедурной генерацией пиксель-арта кодом; звуковые редакторы — заменены синтезом Web Audio; реальный Android-телефон и эмулятор с GPU — только сборка APK и браузерная эмуляция телефона |

## Агенты
Главы 2–3, 4–5 и 6–7 писали три параллельных агента по общей «библии» и проверке `check:content`; навыки — отдельный агент;
английская локализация — отдельные агенты; архитектура, движок, глава 1, финал и интеграция — главный агент.
