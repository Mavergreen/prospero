# Prospero for Mavericks

**This README has not been read or edited by a human yet.** Its next release waits until
a human has.

[Prospero](https://github.com/skeeto/prospero) is an AI workspace that keeps
agents, notes, terminals, files, and desktop automation together. This product
builds the community edition for Mac OS X 10.9 Mavericks and installs it as
`/Applications/Mavericks Prospero.app`.

Install the Mavergreen `sdl3` product first. The package records that runtime
requirement and refuses installation when the required SDL3 release is absent.
Prospero then receives compatible SDL fixes independently, without rebuilding
the app.

This is an unofficial community build and is not affiliated with or endorsed
by Prospero's author.

## Building

The GitHub release build runs on Linux and cross-compiles with Mavergreen's
pinned clang22, MacOSX10.9 SDK, and SDL3 product. The resulting test programs
and package are then exercised in a Mavericks VM.
For local development before the pinned SDL3 release exists, point at a tested
staging prefix:

```sh
export PROSPERO_DEV_SDL3_PREFIX=/path/to/mavergreen-sdl3/out
app="$(sh build/build.sh)"
version="$(sh build/version.sh local | sed -n 's/^FULL=//p')"
updater="$(sh build/build-updater.sh "$version")"
sh packaging/build-pkg.sh "$updater" "$app" "$version" dist
```

All build products stay outside the source tree. The build downloads only
checksum-pinned sources, runs Prospero's deterministic test subset, and audits
both shipped executables for the 10.9 deployment floor and imports.

## Known Mavericks differences

Mavericks predates Screen Recording permission and dark window-frame
appearance, so those newer system facilities are omitted. The app's own theme
still works. Its attention tests use a slightly wider Mavericks-only tolerance
for the older system `expf`; production behavior is unchanged.

## Releasing

A merged stable `UPSTREAM_VERSION` bump releases `-mavericks.1`. The pins bot
verifies the corresponding GitHub tag archive and records its SHA-256. clang22
and SDL3 bumps produce packaging-only releases. Publishing waits for the exact
package to install and launch in a Mavericks VM.

