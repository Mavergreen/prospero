# Build ingredients

| Ingredient | Pinned in | Renovate | On a bump |
|---|---|---|---|
| Prospero source (own upstream) | `UPSTREAM_VERSION`, archive digest in `components/prospero/sha256` | stable `skeeto/prospero` GitHub releases; pins bot writes the digest | release `-mavericks.1` |
| Prospero's bundled ImGui, md4c, FreeType, mbedTLS, cpp-httplib, Swashm, Ariel, and Wuffs sources | URL and SHA-256 declarations inside the verified Prospero source | moves with Prospero upstream | release `-mavericks.1` |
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

- trust: deviates: QUEUE 219: its in-process TLS (mbedtls, through upstream's FetchNet) takes the keychain's verdict alone (patches/sectrust-recaulk.patch; on 10.9 the keychain holds ca-certs' roots and denials, tested by tests/trust-on-target.sh), not the keychain union with ca-certs' bundle; it stays deviates until shipyard's trust harness covers it (part 3)

## Conformance deviations

- debt:patches/sectrust-recaulk.patch: upstream finds SecTrustEvaluateWithError by dlsym on Security's handle, which has none before 10.14, so on 10.9 every HTTPS server was untrusted; the patch falls back to a direct weak reference, which links Recaulk's back-fill and takes the keychain's verdict (roots from ca-certs, a requires; no revocation check, as Safari on 10.9); exit: shipyard QUEUE 253, Recaulk answering dlsym for its back-fills and clang22 force-linking them
- debt:patches/sectrust-recaulk.patch: mbedTLS refuses a handshake with no anchors configured even after the verifier accepts, and a Mac before 10.14 has no /etc/ssl/cert.pem, so on such a Mac the patch hands it the keychain's anchors, those it can read; they only let the handshake go on, the keychain still decides; exit: upstream loads trust anchors from the keychain when /etc/ssl/cert.pem is absent
- unpinned:.github/workflows/release.yml: the 10.9 vm-test's "Fetch the latest ca-certs package" step installs the newest ca-certs on purpose, because users install the newest: ca-certs is a require with no floor, so the newest is what Prospero's TLS meets; exit: if a ca-certs release ever breaks prospero, pin it and add a floor
- debt:patches/pre-15-desktop.patch: the desktop helper takes screenshots only by ScreenCaptureKit (macOS 15.2), starts applications only by NSWorkspaceOpenConfiguration (10.15) and focuses windows privately only through SkyLight (10.14), so on 10.9 it saw nothing and started no application; the patch falls back to CGWindowListCreateImage, launchApplicationAtURL:options:configuration:error: and CoreGraphics' _CPS calls, each found at run time; exit: upstream takes the fallbacks
- no-standalone:prospero: an archive would bundle SDL3 beside the app, but the pkg derived from it moves the app to /Applications, where nothing in the derivation's three steps can point it back at the required sdl3 product's library, and an archive binary may not load from a Mavergreen prefix; exit: shipyard's derivation gains a way for a relocated app to find a required product's dylib (queued in shipyard)

## Build and runtime verification

The release build uses Prospero's stable community edition, x86_64 only. The
Linux compatibility gate checks its app executable, desktop helper, and
cross-built unit, font, desktop-unit, Ariel-unit, and Ariel-fuzz test programs.
Release CI installs both SDL3 and Prospero in a Mavericks VM, runs those test
programs, checks the installed version, launches the GUI in a login session, and
exercises the updater.

