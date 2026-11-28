# ratatui-monitor

A small, fast terminal dashboard for your machine: per-core CPU usage, memory,
swap, disk, a 60-second history chart and a live process list — all in one
Ratatui screen.

[![Release](https://img.shields.io/github/v/release/Morpa/ratatui-monitor?sort=semver)](https://github.com/Morpa/ratatui-monitor/releases/latest)
[![CI](https://github.com/Morpa/ratatui-monitor/actions/workflows/ci.yml/badge.svg)](https://github.com/Morpa/ratatui-monitor/actions/workflows/ci.yml)

```
╭ Ratatui Monitor | my-host | macOS 15.3 | up 12h 34m ╮
╰───────────────────────────────────────────────────╯
╭ CPU 23% ─────────────╮╭ Memory ────────────────────╮
│  0  12% ██░░░░░░░░░░ ││ RAM  9.4 / 16.0 GB (59%)    │
│  1  31% ██████░░░░░░ ││ SWAP 0.0 / 2.0 GB (0%)      │
╰──────────────────────╯╰─────────────────────────────╯
╭ History 60s ──────────────── cpu ram ─────────────╮
│        ╭─╮                                        │
│   ╭────╯ ╰──╮                                     │
╰───────────────────────────────────────────────────╯
```

## Features

- Per-core CPU gauges with colour levels plus a live sparkline
- RAM, swap and disk usage bars
- 60-second CPU/RAM history chart
- Process table with PID, name, CPU% and memory, sortable by CPU or memory
- No config, no daemon, no telemetry — just a binary

## Install

### macOS and Linux (script)

```sh
curl -fsSL https://raw.githubusercontent.com/Morpa/ratatui-monitor/main/install.sh | sh
```

The script detects your OS/architecture, downloads the matching binary from the
latest release and installs it to `/usr/local/bin` (or `~/.local/bin` when
`/usr/local/bin` is not writable).

Pin a version, choose another directory, or inspect the script first:

```sh
# specific version
curl -fsSL https://raw.githubusercontent.com/Morpa/ratatui-monitor/main/install.sh | sh -s -- v0.1.0

# custom install directory
curl -fsSL https://raw.githubusercontent.com/Morpa/ratatui-monitor/main/install.sh | INSTALL_DIR="$HOME/bin" sh

# read it before running it
curl -fsSL https://raw.githubusercontent.com/Morpa/ratatui-monitor/main/install.sh -o install.sh
less install.sh && sh install.sh
```

### Windows

Download `ratatui-monitor-x86_64-pc-windows-msvc.zip` from the
[latest release](https://github.com/Morpa/ratatui-monitor/releases/latest),
extract `ratatui-monitor.exe` and run it from Windows Terminal.

### Prebuilt binaries

Every release ships static-ish binaries for:

| Platform | Target triple | Archive |
| --- | --- | --- |
| Linux x86_64 | `x86_64-unknown-linux-musl` | `.tar.gz` |
| macOS Apple Silicon | `aarch64-apple-darwin` | `.tar.gz` |
| macOS Intel | `x86_64-apple-darwin` | `.tar.gz` |
| Windows x86_64 | `x86_64-pc-windows-msvc` | `.zip` |

Grab them from the [Releases](https://github.com/Morpa/ratatui-monitor/releases)
page. The Linux build is statically linked against musl, so it runs on any
distribution regardless of the system glibc.

### From source

Requires a recent stable Rust toolchain (edition 2024, so Rust 1.85+).

```sh
cargo install --git https://github.com/Morpa/ratatui-monitor
```

Or build a local copy:

```sh
git clone https://github.com/Morpa/ratatui-monitor
cd ratatui-monitor
cargo build --release
./target/release/ratatui-monitor
```

## Usage

```sh
ratatui-monitor
```

| Key | Action |
| --- | --- |
| `q` / `Esc` | Quit |
| `↓` / `j` | Select next process |
| `↑` / `k` | Select previous process |
| `c` | Sort processes by CPU |
| `m` | Sort processes by memory |

The dashboard refreshes every 500 ms and keeps a rolling 60-second history.

## Development

```sh
cargo run            # run from source
cargo fmt            # format
cargo clippy         # lint
```

CI runs `cargo fmt --check`, `cargo clippy -D warnings` and a build on every
pull request.

## Releasing

Versioning and changelog are handled by
[release-please](https://github.com/googleapis/release-please). The flow is:

> One-time setup: in **Settings → Actions → General → Workflow permissions**, keep
> *Read and write permissions* and enable *Allow GitHub Actions to create and
> approve pull requests* so release-please can open its release PR.

1. Commit with [Conventional Commits](https://www.conventionalcommits.org/)
   (`feat: ...`, `fix: ...`, `docs: ...`, `chore: ...`). Anything else is
   ignored by the release tooling.
2. On every push to `main`, the
   [Release workflow](.github/workflows/release.yml) opens (or updates) a
   `chore(main): release x.y.z` pull request that bumps the version in
   `Cargo.toml`, `Cargo.lock`, `.release-please-manifest.json` and updates
   `CHANGELOG.md`.
3. Merging that pull request creates the `vX.Y.Z` tag and the GitHub Release,
   then the same workflow builds the four binaries above and attaches them to
   the release.

Because `0.1.0` is already the current version, the first release PR will
propose the next version (`0.2.0` for a `feat`, `0.1.1` for a `fix`). To ship
`v0.1.0` as the first public release instead, push the tag directly — pushing a
`v*` tag runs the same workflow, which creates the release if it does not exist
yet and uploads the binaries:

```sh
git tag v0.1.0
git push origin v0.1.0
```

Existing releases can be rebuilt at any time with **Actions → Release → Run
workflow**, passing the tag as input.

## License

Not set yet. Add a `LICENSE` file before distributing builds publicly.
