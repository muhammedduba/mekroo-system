# mekroo

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Mock backend (until the API is online)

`AppUrls.useMockBackend = true` adds `MockBackendInterceptor` to the app's Dio:
every API call is answered inside the app from `assets/mock/governorate_lines.json`
(14 governorates × 7 microbus lines × 7 stops, shared stations to change lines).

| Request | Answer `data` |
| --- | --- |
| `GET governorates/{key}/lines` | lines with their stops |
| `GET governorates/{key}/places?search=` | stations matching the text |
| `GET governorates/{key}/places?popular=true` | the main stations |
| `POST routes/plan` `{governorate, origin, destination}` | `{legs: [...]}` walk / ride legs, up to one change |

`{key}` is `AppGovernorateEnum.name` (`aleppo`, `damascus`...). Station names are real
districts and landmarks, their positions are laid out around the governorate seat (not their
real places). Regenerate the data with `python3 tool/generate_mock_lines.py`.
To use the real server: set `useMockBackend` to `false`, the app keeps calling the same endpoints.

## Motion

- `AppPageTransitionsBuilder` (theme): iOS-like push with depth, the page below slides back and dims.
- `AppMapMotion` (map): the route is drawn by a comet line after line, stations pop with a ring
  when it reaches them, the destination pin falls and bounces, the user location grows in with
  sonar rings, then a light rides the route. Off when the system asks for reduced motion.
- `AppBlurReveal`, `AppSpringIn`, `AppDriveIn`, `AppTextSwap`, `AppCountUpText` in `configs/animations`.
