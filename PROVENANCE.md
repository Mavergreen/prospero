# Provenance

The product builds the GitHub archive for Prospero's stable `v<version>` tag.
`components/prospero/sha256` pins the archive before extraction. Prospero's own
CMake declarations provide the URLs and SHA-256 values for ImGui, md4c,
FreeType, mbedTLS, cpp-httplib, Unabashed, and Wuffs; `build/fetch-deps.sh` materializes
those exact inputs offline before CMake configures.

`patches/mavericks.patch` is the zero-fuzz difference from pristine Prospero
source. It selects the installed Mavergreen SDL3 shared library,
adapts APIs and declarations absent from the 10.9 SDK, preserves the system
libc++abi with clang22's static modern libc++, and gives the packaged app its
Mavergreen identity. It also makes the bundle version deterministic.
`patches/unabashed/mavericks.patch` uses Unabashed's fork path to preserve
child sessions on systems without `POSIX_SPAWN_SETSID`.

The result is built with the pinned MacOSX10.9 SDK and clang22 product. Both
executables are checked for architecture, load-command floor, SDK, imports,
and their dependency on `/usr/local/mavergreen/sdl3/lib/libSDL3.0.dylib` before
packaging.

