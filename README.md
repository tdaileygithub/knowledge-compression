# Knowledge Compression

Static website generated from Markdown sources with [Hugo](https://gohugo.io/) and the [Docsy](https://www.docsy.dev/) theme, deployed to Cloudflare Pages (Free Plan) via GitHub Actions.

## Local Development (VS Code Devcontainer)

1. Open this repository in VS Code and select **Dev Containers: Reopen in Container**.

2. The devcontainer installs:
   - **Hugo Extended** (`0.160.1`)
   - **Go** (`1.24.4`, for Hugo Modules) and **`govulncheck`** (`v1.1.4`, Go vulnerability scanner)
   - **Dart Sass** (`1.108.2`, native binary for Docsy SCSS)
   - **Node.js** (`22 LTS`, for Docsy npm assets)
   - **GNU Make**
   - **Rust-based tooling:** `rumdl` (Markdown linter/formatter), `lychee` (link checker), `taplo` (TOML linter/formatter), `cargo-audit` (`0.23.0`, RustSec crate & binary vulnerability scanner), `pagefind` (static client-side search indexer), `ripgrep`, and `fd`
   - **Trivy** (`0.76.2`, dependency & Dockerfile vulnerability/misconfiguration scanner)

3. Start the local dev server with live reload (forwarded on port `1313`):

   ```bash
   make serve
   ```

   File edits are watched via polling (`HUGO_POLL=700ms` by default for reliable container/bind-mount detection), automatically triggering in-memory rebuilds, browser live reload, and navigation to the changed page. You can override the port or poll interval if needed (e.g. `make serve PORT=1314 HUGO_POLL=500ms`).

## Common Make Targets

| Target | Description |
| --- | --- |
| `make deps` | Install npm dependencies and fetch Hugo modules |
| `make upgrade-go` | Upgrade Go/Hugo modules in `go.mod` and tidy |
| `make serve` | Run Hugo dev server with live reload on `http://localhost:1313` |
| `make build` | Build production static site and Pagefind search index into `public/` |
| `make preview` | Build production site with search index and serve `public/` on `http://localhost:1313` |
| `make lint` | Lint Markdown (`rumdl`) and TOML (`taplo`) |
| `make fmt` | Format Markdown (`rumdl`) and TOML (`taplo`) |
| `make vuln-go` | Scan Go modules and toolchain for known vulnerabilities (`govulncheck`) |
| `make vuln-rust` | Audit `Cargo.lock` files and installed Rust CLI binaries (`cargo-audit`) |
| `make vuln-deps` | Scan dependencies (`go.mod`, `package-lock.json`) and Dockerfile (`trivy`) |
| `make vuln` | Run all vulnerability scans (`vuln-go`, `vuln-rust`, `vuln-deps`) |
| `make check-links` | Check internal links in `public/` (`lychee`) |
| `make check` | Run `lint`, `vuln`, `build`, and `check-links` |
| `make clean` | Remove generated build artifacts |

## Vulnerability Scanning & Upgrades

- **Go vulnerability scanning:** `make vuln-go` runs `govulncheck -scan=module` against the Go Vulnerability Database. It runs automatically in `.github/workflows/go-vuln.yml` (on `go.mod`/`go.sum`/`hugo.toml` changes, weekly on Mondays, and via manual dispatch).
- **Rust crate & binary auditing:** `make vuln-rust` runs `cargo-audit` strictly against any `Cargo.lock` files in the repository and runs advisory (non-blocking) binary audits against installed precompiled Rust CLI dev tools (`rumdl`, `lychee`, `taplo`, `cargo-audit`, `pagefind`) against the RustSec Advisory Database.
- **Dependency & Dockerfile scanning:** `make vuln-deps` runs `trivy fs` (`HIGH,CRITICAL` severities by default, configurable via `TRIVY_SEVERITY`) across `go.mod`, `package-lock.json`, and `.devcontainer/Dockerfile`.
- **Automated CI scans:** `.github/workflows/vuln-scan.yml` runs `make vuln-rust` and `make vuln-deps` on relevant dependency/Dockerfile changes, weekly on Mondays, and via manual dispatch. All scans (`make vuln`) also run during `make check` before deployment.
- **Dev-tool audit report:** `.github/workflows/tool-audit-report.yml` generates a formatted GitHub Actions Job Summary comparing pinned Rust CLI tool versions against the latest upstream GitHub releases alongside collapsible per-tool RustSec advisory tables (runs on tool/workflow changes, weekly on Mondays, and via manual dispatch).
- **Automated upgrades:** `.github/dependabot.yml` configures GitHub Dependabot to open weekly PRs (and immediate security update PRs) for `gomod` dependencies.
- **Manual upgrades:** Run `make upgrade-go` to update Go/Hugo modules (`hugo mod get -u && hugo mod tidy`), then run `make check` to verify.

## Deploying to Cloudflare Pages (Free Plan)

Deployments run **automatically** via GitHub Actions (`.github/workflows/deploy.yml`) whenever commits are pushed or merged into `main`, and can also be triggered manually via `workflow_dispatch`.

### One-time Setup

1. In the Cloudflare Dashboard, create a **Cloudflare Pages** project named `knowledge-compression` using **Direct Upload** (no Git integration needed).
2. Create a Cloudflare API Token with **Account → Cloudflare Pages → Edit** permissions and note your **Account ID**.
3. In this GitHub repository, go to **Settings → Secrets and variables → Actions** and add:
   - `CLOUDFLARE_API_TOKEN`
   - `CLOUDFLARE_ACCOUNT_ID`

### Triggering a Manual Deploy

1. Open the **Actions** tab in GitHub.
2. Select **Deploy to Cloudflare Pages**.
3. Click **Run workflow** (optionally providing a `base_url` override).
