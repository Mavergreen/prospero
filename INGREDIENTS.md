# Build ingredients

| Ingredient | Pinned in | Renovate | On a bump |
|---|---|---|---|
| Prospero source (own upstream) | `UPSTREAM_VERSION`, archive digest in `components/prospero/sha256` | stable `skeeto/prospero` GitHub releases; pins bot writes the digest | release `-mavericks.1` |
| Prospero's bundled ImGui, md4c, FreeType, mbedTLS, cpp-httplib, Unabashed, and Wuffs sources | URL and SHA-256 declarations inside the verified Prospero source | moves with Prospero upstream | release `-mavericks.1` |
| Mavergreen SDL3 shared library and headers | `components/sdl3/version` | `Mavergreen/sdl3` releases | packaging-only release |
| clang22 toolchain, with Recaulk linked by its clang.cfg | `components/clang22/version` | `Mavergreen/clang-22` releases | packaging-only release |
| MacOSX10.9 SDK, CMake modules, compatibility and packaging guards | `Mavergreen/shipyard@v1` | GitHub Actions tag | follows Shipyard; no local pin moves |
| Sparkle 1 updater framework | Shipyard's verified framework fetcher | owned by Shipyard | follows Shipyard |

## Versioning

- port

## Declared state

- upstream: UPSTREAM_VERSION
- clang22: components/clang22/version
- sdl3: components/sdl3/version

## Trust

- trust: deviates: its in-process TLS (mbedtls, through upstream's FetchNet) is not verified against the keychain union, with no trust test of its own (shipyard QUEUE 219 part 3)

## Conformance deviations

- no-standalone:prospero: an archive would bundle SDL3 beside the app, but the pkg derived from it moves the app to /Applications, where nothing in the derivation's three steps can point it back at the required sdl3 product's library, and an archive binary may not load from a Mavergreen prefix; exit: shipyard's derivation gains a way for a relocated app to find a required product's dylib (queued in shipyard)

## Build and runtime verification

The release build uses Prospero's stable community edition, x86_64 only. The
Linux compatibility gate checks its app executable, desktop helper, and
cross-built unit, font, desktop-unit, Ariel-unit, and Ariel-fuzz test programs.
Release CI installs both SDL3 and Prospero in a Mavericks VM, runs those test
programs, checks the installed version, launches the GUI in a login session, and
exercises the updater.

