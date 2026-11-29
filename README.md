# tenax-build-mirror

Copies of every file the Tenax Motion firmware build downloads:
toolchains (LLVM, ARM GCC, Rust, Bazel), libraries (Boost, mbed-os,
fmt, snappy, ...), Bazel rule sets and Rust crates.  The build reads
them from the `archives` release through the Bazel downloader config
`tools/bazel_downloader.cfg` in the firmware repository, so it keeps
working if an upstream host moves or deletes a file.  Bazel checks
every file against the sha256 pinned in the firmware repository.

Every file here is third-party open source, under its own license;
the archive holds that license.  Nothing here is Tenax Motion code.

- `archives.txt`: one line per file, `<asset name> <upstream URL>`.
  Regenerate it with `utils/mirror/list_downloads.sh` in the firmware
  repository when a dependency changes.
- `mirror.sh`, run by the `mirror` workflow on every change to
  `archives.txt`: uploads each file the release lacks, and records its
  sha256 in the `SHA256SUMS` asset.  Existing assets are never
  replaced.
- To delete assets `archives.txt` no longer lists, run the `mirror`
  workflow by hand with "prune" ticked.  Only do that once no firmware
  commit anyone still builds needs them.
