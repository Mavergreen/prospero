# Prospero for Mavericks

[Prospero](https://github.com/skeeto/prospero) Community Edition for Mac OS X 10.9 Mavericks.

## Container sessions

Start Docker from the [Container Tools menu](https://github.com/Mavergreen/container-tools).
Prospero can find the Mavergreen Docker CLI when launched from Finder. To
select that CLI explicitly, set this in `~/.config/prospero/prospero.ini`.

```ini
[container]
runtime = /usr/local/mavergreen/bin/docker
```

Container sessions also need a Linux executable from the matching
[Prospero upstream release](https://github.com/skeeto/prospero/releases).
For Prospero 0.23.0 and the x86_64 Container Tools VM, verify and extract
`prospero-0.23.0-linux-x86_64.tar.gz`. Place its `prospero` executable at
`~/.config/prospero/engines/prospero-engine-0.23.0-linux-x86_64`.
That executable runs in glibc-based images such as `debian:bookworm-slim`.
Alpine needs a compatible engine build, such as a statically linked one.

Keep Prospero's state directory and any folders you bind into containers
under `/Users`, where the Container Tools VM can access them.
