# Repository Guidelines

## Project Structure & Module Organization
- `cmd/hyprvoice/` holds the CLI entry point and Cobra command setup.
- `internal/` contains the core daemon, pipeline, recording, transcriber, injection, notification, config, and IPC modules.
- Tests live alongside code as `*_test.go` under `internal/`.
- `packaging/` includes the systemd user service and release helpers; `nixos/` contains the NixOS module.
- `README.md` is the main user guide; `NIXOS_TESTING.md` documents module testing steps.

## Build, Test, and Development Commands
- `go mod download` — fetch Go dependencies.
- `go build -o hyprvoice ./cmd/hyprvoice` — build the CLI binary.
- `go test ./...` — run all unit tests.
- `go run ./cmd/hyprvoice serve` — start the daemon locally; use `go run ./cmd/hyprvoice toggle` in another shell to exercise it.
- `nix develop` — optional dev shell with Go toolchain (flake).
- `nix build .#hyprvoice` — build the Nix package from the flake.

## Coding Style & Naming Conventions
- Go 1.24.x project: keep code gofmt’d (tabs, standard Go formatting).
- Package names are short, lowercase (`daemon`, `pipeline`); exported identifiers use `CamelCase`.
- Tests follow Go conventions: files `*_test.go`, functions `TestXxx`, table tests named clearly.
- Prefer small, focused files per subsystem (e.g., `internal/recording/`, `internal/transcriber/`).
- on every change to a nix file, run `nix flake check` and assure everything
  builds and passes

## Testing Guidelines
- Tests use the standard `testing` package; run `go test ./...` before PRs.
- Add or update tests when changing pipeline behavior, IPC commands, or external adapters.
- Keep test names descriptive and aligned with the subsystem under `internal/`.
- For every change, run `nix flake check` to assure the project builds and that
  tests pass. If there is any failure, fix the project before reporting back to
  the user.

## Commit & Pull Request Guidelines
- Commit subjects in this repo are short, imperative, and capitalized (e.g., “Check if ydotoold exists…”); releases follow `Release vX.Y.Z …`.
- PRs should explain the user impact, include relevant commands run (e.g., `go test ./...`), and update `README.md` for user-facing changes.
- Link related issues and note any Wayland/Hyprland-specific testing performed.

## Security & Configuration Tips
- Do not commit API keys; use environment variables or local config (`~/.config/hyprvoice/config.toml`).
- Keep systemd/Nix updates in `packaging/` and `nixos/` consistent with daemon changes.
