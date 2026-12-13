# Agent & Workspace Guidelines

This repository is a static website built with [Hugo](https://gohugo.io/) and the [Docsy](https://www.docsy.dev/) theme, deployed to Cloudflare Pages via GitHub Actions.

## Devcontainer-Only Execution

All commands must **only ever** be run inside the devcontainer instance (`.devcontainer/`). **Never** execute `make` targets, build tools, or shell commands directly on the host machine. If you are not running inside the devcontainer, stop and inform the user instead of running commands on the host.

## Repository-Local Caching

All Hugo builds and supporting tool/module caches must stay inside this repository under `.cache/` — **nothing** should be cached to `$HOME`.

- `hugo.toml` sets `cacheDir = ".cache/hugo"`.
- `Makefile` exports `XDG_CACHE_HOME`, `HUGO_CACHEDIR`, `GOPATH`, `GOMODCACHE`, `GOCACHE`, and `npm_config_cache` under `$(CURDIR)/.cache`.

## Mandatory Makefile Policy

Always use the root `Makefile` for building, running, linting, formatting, link-checking, and cleaning the website. **Do not** invoke underlying tools (`hugo`, `pagefind`, `npm`, `npx`, `rumdl`, `taplo`, `lychee`, `go`, `govulncheck`, `cargo-audit`, `trivy`) directly.

### Allowlisted Commands (Default Least-Privilege)

Only the following commands are pre-approved for sandboxed execution inside the devcontainer:

- `make help` — Show available targets
- `make build` — Build production static site and Pagefind search index into `public/`
- `make preview` — Build production site with search index and serve `public/` locally on `PORT`
- `make serve` — Run local Hugo dev server on `0.0.0.0:1313`
- `make clean` — Remove generated build artifacts (`public/`, `resources/_gen/`, `.hugo_build.lock`)
- `make lint` — Lint Markdown (`rumdl`) and TOML (`taplo`)
- `make fmt` — Format Markdown (`rumdl`) and TOML (`taplo`)
- `make check-links` — Check internal links in `public/` (`lychee`)
- `find public ...` — Read-only `find` inspection scoped strictly under `public/` (no destructive or execution flags such as `-delete`, `-exec`, `-execdir`, `-ok`, or `-okdir`)

### Targets Requiring Explicit User Approval

The following targets access the network, modify dependencies, or run full security scans and require manual user approval every time:

- `make deps`
- `make upgrade-go`
- `make vuln`, `make vuln-go`, `make vuln-rust`, `make vuln-deps`
- `make check`

## Least-Privilege Execution Rules

- **Devcontainer only:** Never run any command outside the devcontainer instance.
- **No command chaining or shell injection:** Run one allowlisted command per invocation. Never chain commands with `&&`, `||`, `;`, `|`, subshells, or redirections.
- **Stay in the sandbox:** Do not request `BypassSandbox: true` unless strictly required (for example, binding a local port for `make serve` if blocked by the sandbox) and explicitly approved by the user.
- **No other shell commands by default:** Any shell command outside the allowlisted commands above (`make <target>` and read-only `find public ...`) requires explicit user approval.
- **No caching to `$HOME`:** Keep all build and tool caches under `.cache/` in the repository root.
- **Do not edit generated files:** Never manually modify `public/`, `resources/_gen/`, `node_modules/`, `.cache/`, or `.rumdl_cache/`.

## Content Authoring Conventions

- **No report-download boilerplate:** Do **not** include notices, callouts, or shell snippets telling readers how to download a local copy of a report or PDF (e.g., "To download a local copy of the report with `curl`:" or similar download/export instructions) in Markdown articles.
- **Prefer Goldmark math passthrough (LaTeX/KaTeX):** Use the configured Goldmark math passthrough (`hugo.toml` + `layouts/_markup/render-passthrough.html`) for equations and mathematical notation rather than plain-text code blocks or Unicode approximations:
  - Block equations: `$$ ... $$` or `\[ ... \]`
  - Inline math: `\( ... \)` (single `$...$` is intentionally not enabled so literal `$` currency values work without escaping)
- **Function plots & diagrams:**
  - **2D function graphs:** Use `function-plot` fenced code blocks (`layouts/_default/_markup/render-codeblock-function-plot.html`).
  - **Model & neural network architectures (required for all model articles):** Do **not** use raw `mermaid` flowcharts or dense multi-column Markdown layer-specification tables for model architectures. Instead, use the interactive, theme-aware SVG render hooks with built-in inspectors and All-Stages/All-Blocks views:
    - `cnn-diagram` fenced code blocks (`layouts/_default/_markup/render-codeblock-cnn-diagram.html`) for sequential spatial-pyramid / CNN architectures (single- or multi-GPU swimlanes, 3D tensor prisms, post-activation pills, parameter-share bars, and layer-by-layer inspector).
    - `model-diagram` fenced code blocks (`layouts/_default/_markup/render-codeblock-model-diagram.html`) for Transformer, recurrent/cell, and graph-structured neural architectures (grouped encoder/decoder/layer blocks, residual skip and feedback arcs, interactive model-size `variants` switchers, and block inspector).
  - **General conceptual & systems diagrams:** Use `mermaid` fenced code blocks for curriculum concept maps, cluster/infrastructure topologies, and non-model process flows.
- **Section timelines (required for every content section):**
  - Every leaf content section (`content/<domain>/<section>/`) must have a cross-referenced chronological timeline built with the `{{< timeline name="<section-slug>" >}}` shortcode (`layouts/shortcodes/timeline.html` + `layouts/_partials/timeline/collect.html`), modeled on `content/ai/deep-learning/timeline.md` and `data/timelines/deep-learning.yaml`:
    - **Timeline page:** `content/<domain>/<section>/timeline.md` with `weight: 10`, `linkTitle: "Timeline"`, tag `"timeline"`, a brief intro explaining **Deep Dive** vs. **Milestone** entries and **Builds on** / **Led to** chips, and `{{< timeline name="<section-slug>" >}}`.
    - **Milestone data file:** `data/timelines/<section-slug>.yaml` with `title`, `url` (`/<domain>/<section>/timeline/`), and era-grouped placeholder `milestones` (`id`, `date`, `display_date`, `era`, `title`, `summary`, `tags`, `builds_on`).
  - **When adding a new article to a section:**
    - If the section does not yet have a timeline, generate both `data/timelines/<section-slug>.yaml` and `content/<domain>/<section>/timeline.md`, and wire existing articles in that section into it.
    - Add a `timeline:` frontmatter block (`id`, `timelines`, `date`, `display_date`, `era`, `milestone`, `builds_on`) so the article appears as a **Deep Dive** entry on the timeline and displays the automatic `kc-timeline-meta` context banner (`layouts/_td-content-after-header.html`).
    - If the new article promotes an existing placeholder milestone in `data/timelines/<section-slug>.yaml`, reuse that placeholder's exact `id` so the page overrides the placeholder cleanly.
    - Update `builds_on` references on downstream milestones or articles where appropriate so reverse `Led to` lineage chips stay accurate.
    - Set chronological `weight: <YYYY>` and `linkTitle: "(<YYYY>) <Short Title>"` on timeline-participating articles so sidebar navigation aligns with the timeline (keeping `timeline.md` pinned at `weight: 10`).
