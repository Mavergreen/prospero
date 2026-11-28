# Build ingredients

| Ingredient | Pinned in | Renovate | On a bump |
|---|---|---|---|
| Prospero source (own upstream) | `UPSTREAM_VERSION`, archive digest in `components/prospero/sha256` | stable `skeeto/prospero` GitHub releases; pins bot writes the digest | release `-mavericks.1` |
| Prospero's bundled ImGui, md4c, FreeType, mbedTLS, cpp-httplib, and Wuffs sources | URL and SHA-256 declarations inside the verified Prospero source | moves with Prospero upstream | release `-mavericks.1` |
| Mavergreen SDL3 shared library and headers | `components/sdl3/version` | `Mavergreen/sdl3` releases | packaging-only release |
| clang22 toolchain and hidden Recaulk support | `components/clang22/version` | `Mavergreen/clang-22` releases | packaging-only release |
| MacOSX10.9 SDK, CMake modules, compatibility and packaging guards | `Mavergreen/shipyard@v1` | GitHub Actions tag | follows Shipyard; no local pin moves |
| Sparkle 1 updater framework | Shipyard's verified framework fetcher | owned by Shipyard | follows Shipyard |

## Versioning

- port

## Declared state

- upstream: UPSTREAM_VERSION
- clang22: components/clang22/version
- sdl3: components/sdl3/version

## Conformance deviations

- macos-runner:release.yml:build: upstream's bundle build uses Apple's codesign for stable privacy-grant identities; exit: a Shipyard portable ad-hoc signer
- no-standalone:prospero: the app requires the installed SDL3 product, so only the package can enforce its runtime prerequisite

## Build and runtime verification

The release build uses Prospero's stable community edition, x86_64 only. The
compatibility gate checks its app executable and desktop helper, then runs the
unit, font, desktop-unit, Ariel-unit, and Ariel-fuzz tests. Release CI installs
both SDL3 and Prospero in a Mavericks VM, checks the installed version, launches
the GUI in a login session, and exercises the updater.

