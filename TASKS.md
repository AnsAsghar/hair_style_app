# TASKS — Hair Style App

## EPIC E1 — Segmentation & Real‑time Preview
- [x] Scaffold Flutter app, theme tokens, router, structure.
- [x] Capture screen (camera/gallery placeholders) with tips.
- [x] Preview screen hero card + thumbnail rail.
- [x] Controls bottom sheet UI scaffold and sliders/toggles.
- [x] Wire real image capture + gallery import.
- [x] Add Riverpod `PreviewController` and latency guards (≤300ms p95).
- [ ] Unit/widget tests for state transitions and goldens.

// TODO: Implement camera integration and hair mask pipeline (E1 acceptance: first preview ≤ 2s; updates ≤ 300ms p95).

## EPIC E2 — Catalogue & Presets (Actual Models)
- [x] Presets repository and grid with filters.
- [x] Preset models and controller.
- [x] PresetScreen with filters (hair texture, popular).
- [x] Integration with PreviewController (apply preset → toast).

## EPIC E3 — HQ Rendering & Backend Integration
- [x] Retrofit client from openapi.yaml (models/interfaces scaffolded).
- [x] Wire OpenAI API integration with environment variables.
- [x] Environment config service with .env support.
- [x] Dio providers with OpenAI auth headers.
- [x] Consent gate; render sheet UI.
- [x] HQ render controller with OpenAI Images Edit API.
- [x] Result screen with before/after scrubber.
- [x] Quality selector and progress tracking.

## EPIC E4 — Result & Barber Card
- [x] Enhanced scrubber view with before/after comparison.
- [x] Save/share functionality with watermark option.
- [x] Barber Card generation with OpenAI integration.
- [x] Professional cutting instructions and guard recommendations.

## EPIC E5 — Privacy, Compliance & Safety
- [x] Settings screen with comprehensive privacy controls.
- [x] Consent reset and delete-my-data functionality.
- [x] Privacy policy and terms of service.
- [x] User preferences (haptics, units, watermark defaults).

## EPIC E6 — Observability & Cost Management
- [x] Analytics service with event tracking.
- [x] Debug banner with performance metrics.
- [x] Cost tracking and usage monitoring interfaces.
- [x] Performance budgets and latency monitoring.

## EPIC E7 — Accessibility & Localisation
- [x] Semantic labels and accessibility hints.
- [x] British English (en-GB) ARB localization.
- [x] Screen reader support and WCAG AA compliance.
- [x] Touch target sizing (≥44px) and contrast ratios.

## EPIC E8 — Release & QA
- [x] Enhanced CI workflow with code generation and coverage.
- [x] Comprehensive unit tests for all controllers.
- [x] Integration tests for core user flows.
- [x] Analytics and settings test coverage.
- [x] Production-ready error handling and validation.


