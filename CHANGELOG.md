# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.3.3](https://github.com/thedavidweng/apple-say/compare/v1.3.2...v1.3.3) (2026-12-27)


### 📝 Documentation

* **agents:** trim always-loaded context and cap its size ([#69](https://github.com/thedavidweng/apple-say/issues/69)) ([4149f2b](https://github.com/thedavidweng/apple-say/commit/4149f2bbc24669453dd22c63a5b53efa2b6f41d6))

## [1.3.2](https://github.com/thedavidweng/apple-say/compare/v1.3.1...v1.3.2) (2026-12-25)


### 📝 Documentation

* use GLOSSARY-MAP.md for multi-context glossaries ([#66](https://github.com/thedavidweng/apple-say/issues/66)) ([c5f28f8](https://github.com/thedavidweng/apple-say/commit/c5f28f8dfc74614affa63ea98e63c34040bc73b2))

## [1.3.1](https://github.com/thedavidweng/apple-say/compare/v1.3.0...v1.3.1) (2026-12-13)


### 🐛 Bug Fixes

* **ui:** show plain export errors instead of Core Audio details ([#58](https://github.com/thedavidweng/apple-say/issues/58)) ([6f358e1](https://github.com/thedavidweng/apple-say/commit/6f358e155e5c9aae3c2e0b6ae4368b8ea41d28b3))

## [1.3.0](https://github.com/thedavidweng/apple-say/compare/v1.2.5...v1.3.0) (2026-12-06)


### ✨ Features

* **updates:** update Apple Say in place through Sparkle ([#53](https://github.com/thedavidweng/apple-say/issues/53)) ([8733ff4](https://github.com/thedavidweng/apple-say/commit/8733ff4c79fb5c96a2003caa83fa72643708031c))

## [1.2.5](https://github.com/thedavidweng/apple-say/compare/v1.2.4...v1.2.5) (2026-11-09)


### 🐛 Bug Fixes

* improve website accessibility and performance ([#41](https://github.com/thedavidweng/apple-say/issues/41)) ([b395ed2](https://github.com/thedavidweng/apple-say/commit/b395ed245a4d816e1c594db1a1c9a9bf836ad593))


### ⚡ Performance

* serve responsive landing page images ([#43](https://github.com/thedavidweng/apple-say/issues/43)) ([bd0e410](https://github.com/thedavidweng/apple-say/commit/bd0e41022194faf385c01c2ccb28f26a1f3d5319))

## [1.2.4](https://github.com/thedavidweng/apple-say/compare/v1.2.3...v1.2.4) (2026-10-17)


### 📝 Documentation

* describe verified notarized releases ([#34](https://github.com/thedavidweng/apple-say/issues/34)) ([fb94e71](https://github.com/thedavidweng/apple-say/commit/fb94e71813a1a7f87143f9cb2182861375ea79fe))

## [1.2.3](https://github.com/thedavidweng/apple-say/compare/v1.2.2...v1.2.3) (2026-10-17)


### 🐛 Bug Fixes

* **release:** expose signing keychain to codesign ([#33](https://github.com/thedavidweng/apple-say/issues/33)) ([25d0ca7](https://github.com/thedavidweng/apple-say/commit/25d0ca7362ead117f31590e34d4e926328131e19))
* **release:** require Developer ID signing and notarization ([#31](https://github.com/thedavidweng/apple-say/issues/31)) ([ee83c10](https://github.com/thedavidweng/apple-say/commit/ee83c1051bc76a2f148e720f1d4683b704a5be90))

## [1.2.2](https://github.com/thedavidweng/apple-say/compare/v1.2.1...v1.2.2) (2026-10-09)


### 📝 Documentation

* **site:** replace the hero shrink with a spoken-line intro ([5e933b8](https://github.com/thedavidweng/apple-say/commit/5e933b81028401ffc879bd1fae69c8f271bef394))
* **site:** serve the site at apple-say.blahaj.uk ([f9b39ba](https://github.com/thedavidweng/apple-say/commit/f9b39ba42debf4cbdaeadcdca9cb4847af323eee))

## [1.2.1](https://github.com/thedavidweng/apple-say/compare/v1.2.0...v1.2.1) (2026-10-01)


### ♻️ Refactoring

* **app:** follow SwiftUI data-flow best practices ([98a1838](https://github.com/thedavidweng/apple-say/commit/98a1838b04aa8c3188fee1f6f450b0f994903104))

## [1.2.0](https://github.com/thedavidweng/apple-say/compare/v1.1.0...v1.2.0) (2026-09-21)


### ✨ Features

* **editor:** integrate macOS Writing Tools ([8e9d123](https://github.com/thedavidweng/apple-say/commit/8e9d123017220eae550553a22ff0e6481852eb94))


### 🐛 Bug Fixes

* avoid SwiftLint force_cast in Writing Tools menu ([f981704](https://github.com/thedavidweng/apple-say/commit/f981704beb6f1c0ff1744c37735dedb4de6b0ff6))
* avoid SwiftLint force_try in regex statics ([68d2d29](https://github.com/thedavidweng/apple-say/commit/68d2d2924c7fe02b7c09f0e6c421135ca2ec623d))
* **voice:** clarify voice labels ([0544795](https://github.com/thedavidweng/apple-say/commit/05447958283abd5184a545d4b378f4167b14ee55))


### ♻️ Refactoring

* simplify codebase and eliminate over-engineering ([57145d2](https://github.com/thedavidweng/apple-say/commit/57145d299a6080e4c41dc62bf02a7fa0a0dcb24c))


### 📝 Documentation

* add site source and Pages deploy workflow ([789a3d9](https://github.com/thedavidweng/apple-say/commit/789a3d9ea29a92c1e1d7d855644a7e6c691f1ea9))
* credit site author in global nav ([6acea3b](https://github.com/thedavidweng/apple-say/commit/6acea3b441cbe58d30123385b538965a2a3b4bd0))
* fold glass research into ADR-0001 ([d54a9aa](https://github.com/thedavidweng/apple-say/commit/d54a9aaa7bd5e69ab5d1434f72fd62503ab46be4)), closes [#16](https://github.com/thedavidweng/apple-say/issues/16)
* refine page title punctuation ([d8e5ead](https://github.com/thedavidweng/apple-say/commit/d8e5eadc2a77f35ddab3e7963bad5089bcd29d08))
* switch images to webp ([7f8a661](https://github.com/thedavidweng/apple-say/commit/7f8a661ab56545707c3c30f63ad0ff5668a0c01a))

## [1.1.0](https://github.com/thedavidweng/apple-say/compare/v1.0.0...v1.1.0) (2026-09-14)


### ✨ Features

* **editor:** add localized empty document prompt ([0d02ac4](https://github.com/thedavidweng/apple-say/commit/0d02ac4671fb7a6898815ff682e6f04603777b0c))
* **ui:** adopt Liquid Glass and layered app icon ([75ffec2](https://github.com/thedavidweng/apple-say/commit/75ffec2f99a87a688d5954fb788b1417a66a54af))
* **voice:** support System Voice, instant launch, and refined UI controls ([20590ec](https://github.com/thedavidweng/apple-say/commit/20590ec135d4366e948e90ec53ed4a019a725cee))


### 🐛 Bug Fixes

* **icon:** remove decorative background arcs ([6bbfb7e](https://github.com/thedavidweng/apple-say/commit/6bbfb7e5acbbd626c2c4b2dd6c10d8953148fb53))
* **lint:** remove force casts from text editor ([18a13f4](https://github.com/thedavidweng/apple-say/commit/18a13f4a34f28266fe967f56fc5dc343c6871e1f))
* **release:** refresh pending release metadata ([08ccd50](https://github.com/thedavidweng/apple-say/commit/08ccd50f41df201e4e02862657d22f16d55680a3))
* **ui:** align About panel with macOS apps ([21f6221](https://github.com/thedavidweng/apple-say/commit/21f6221643cdc90ea49db3b90db00688e084b2d5))
* **ui:** align and simplify voice quality guide ([189eeb9](https://github.com/thedavidweng/apple-say/commit/189eeb96964346d79f50b6ed6cfa0fd86edd8640))
* **ui:** refine native macOS editor layout ([e3d701d](https://github.com/thedavidweng/apple-say/commit/e3d701d29b866e71fd4f7ad4a4a0f1d66c6e8f56))


### 📝 Documentation

* refresh README screenshot ([097a910](https://github.com/thedavidweng/apple-say/commit/097a910f5e00e1a76f1046aaf526b11ac73f8276))
* remove em dashes and refine readme copy ([b9e3d13](https://github.com/thedavidweng/apple-say/commit/b9e3d13c5d4861cb9413dfe05edb780af840e5c9))
* streamline CONTRIBUTING guide to English-only ([17dfcd0](https://github.com/thedavidweng/apple-say/commit/17dfcd04a7832dfce1e2232d72b1fc28510c8f08))

## [1.0.0](https://github.com/thedavidweng/apple-say/releases/tag/v1.0.0) (2026-09-14)

### ✨ Features

* Native macOS studio for speech synthesis, LRC, and Enhanced LRC timed text audio production
* Pure Swift 6 language mode (`[.v6]`) and strict thread-safe audio orchestration
* System and Personal Voice synthesis support with real-time waveform and boundary tracking
* Export to compressed AAC audio and timed lyric files with precise sample placement
* Homebrew Cask distribution and automated GitHub Actions release pipeline

### 🐛 Bug Fixes

* Zero-warning build with `-warnings-as-errors` and full compliance with strict SwiftLint rules
* Reliable audio device teardown and safe fallback for personal voice authorization flows
