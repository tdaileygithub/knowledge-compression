# syntax=docker/dockerfile:1

FROM mcr.microsoft.com/devcontainers/base:trixie

# Fail pipelines if any command fails (e.g. curl | gpg)
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Populated automatically by BuildKit (amd64, arm64, ...)
ARG TARGETARCH

# Install system dependencies, GNU Make, Node.js LTS, and Rust-based CLI search tools (ripgrep, fd-find)
ARG NODE_MAJOR=26
ARG NPM_VERSION=12.2.3
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fd-find \
        ghostscript \
        git \
        gnupg \
        make \
        ripgrep \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && chmod a+r /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g "npm@${NPM_VERSION}" \
    && npm cache clean --force \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Go (required for Hugo Modules) and govulncheck
ARG GO_VERSION=1.27.5
ARG GO_SHA256_AMD64=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91
ARG GO_SHA256_ARM64=6646f0fca41f88090aef3ebbfc2b93a80b33c329f16f8a140302809eea0ebbdb
ARG GOVULNCHECK_VERSION=v1.11.0
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
        amd64) GO_SHA256="${GO_SHA256_AMD64}" ;; \
        arm64) GO_SHA256="${GO_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
       esac \
    && tmpfile="$(mktemp)" \
    && curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${ARCH}.tar.gz" -o "${tmpfile}" \
    && echo "${GO_SHA256}  ${tmpfile}" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local -xzf "${tmpfile}" \
    && rm -f "${tmpfile}" \
    && ln -sf /usr/local/go/bin/go /usr/local/bin/go \
    && ln -sf /usr/local/go/bin/gofmt /usr/local/bin/gofmt \
    && GOBIN=/usr/local/bin /usr/local/go/bin/go install "golang.org/x/vuln/cmd/govulncheck@${GOVULNCHECK_VERSION}" \
    && rm -rf /root/go /root/.cache/go-build
ENV PATH="/usr/local/go/bin:${PATH}"

# Install Hugo (unified binary as of v0.170.0; Dart Sass handles SCSS)
ARG HUGO_VERSION=0.173.2
ARG HUGO_SHA256_AMD64=39c0e752107a8c38249cc44d5202c702b449a691619f977c4d011bec052c8d02
ARG HUGO_SHA256_ARM64=403364b52817f753c4e14915b3f847e6ec4ece5c8628b21b8801c0cf1f7c7048
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
        amd64) HUGO_SHA256="${HUGO_SHA256_AMD64}" ;; \
        arm64) HUGO_SHA256="${HUGO_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
       esac \
    && tmpfile="$(mktemp)" \
    && curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${ARCH}.tar.gz" -o "${tmpfile}" \
    && echo "${HUGO_SHA256}  ${tmpfile}" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local/bin -xzf "${tmpfile}" hugo \
    && rm -f "${tmpfile}" \
    && chmod 0755 /usr/local/bin/hugo

# Install standalone Dart Sass (native binary required by Hugo + Docsy)
ARG DART_SASS_VERSION=1.109.0
ARG DART_SASS_SHA256_AMD64=0dfa237edc701f59aaaf2799a649ae7cf8f216b05b15fd52dc980fd2ab2910e8
ARG DART_SASS_SHA256_ARM64=be80b70da23755f7cdacd5bbe9f329f43f7cffa9783196ac537d90f19bda8ba0
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
        amd64) SASS_ARCH="x64"; SASS_SHA256="${DART_SASS_SHA256_AMD64}" ;; \
        arm64) SASS_ARCH="arm64"; SASS_SHA256="${DART_SASS_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
       esac \
    && tmpfile="$(mktemp)" \
    && curl -fsSL "https://github.com/sass/dart-sass/releases/download/${DART_SASS_VERSION}/dart-sass-${DART_SASS_VERSION}-linux-${SASS_ARCH}.tar.gz" -o "${tmpfile}" \
    && echo "${SASS_SHA256}  ${tmpfile}" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local/lib -xzf "${tmpfile}" \
    && rm -f "${tmpfile}" \
    && ln -sf /usr/local/lib/dart-sass/sass /usr/local/bin/sass

# Install Rust-based documentation, config & security tooling: rumdl, lychee, taplo, cargo-audit, pagefind
ARG RUMDL_VERSION=0.4.4
ARG RUMDL_SHA256_AMD64=ca0b6e1508e57ff0dfb370ac6567e08a969a8e89354b31ab41bbf3554e68388e
ARG RUMDL_SHA256_ARM64=3da7d55102f93641d27953b262a2f8dd4a7b6b56101744d5cad55d0bf80cb9a9
ARG LYCHEE_VERSION=0.24.2
ARG LYCHEE_SHA256_AMD64=73657a111819a30c47c08352896796f23d64e4eb2b3ed39b6d32149241566fc5
ARG LYCHEE_SHA256_ARM64=5d0b0e3aeab240f41920c633a6eaf97599be6eedda034b36e858ede7dba5e535
ARG TAPLO_VERSION=0.10.0
ARG TAPLO_SHA256_AMD64=8fe196b894ccf9072f98d4e1013a180306e17d244830b03986ee5e8eabeb6156
ARG TAPLO_SHA256_ARM64=033681d01eec8376c3fd38fa3703c79316f5e14bb013d859943b60a07bccdcc3
ARG CARGO_AUDIT_VERSION=0.23.0
ARG CARGO_AUDIT_SHA256_AMD64=b77993532b253fcbf550996d7716465ec3d734d4e74e7f87bfb65a19add0fb59
ARG CARGO_AUDIT_SHA256_ARM64=00eff3158429b9629abe8748e971f29f99ee53d4cff54a25072cbb15167bdda8
ARG PAGEFIND_VERSION=1.6.0
ARG PAGEFIND_SHA256_AMD64=004d40c9a644c995dadc42b8031196c6f17e7a6dacf9a6c15c63286dd6ead5f2
ARG PAGEFIND_SHA256_ARM64=ad286f25e3109a2c6c740bb46998f75e1eae93df41f64c4699f0c2bc8db101ce
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
        amd64) \
            RUST_ARCH="x86_64" \
            RUMDL_SHA256="${RUMDL_SHA256_AMD64}" \
            LYCHEE_SHA256="${LYCHEE_SHA256_AMD64}" \
            TAPLO_SHA256="${TAPLO_SHA256_AMD64}" \
            CARGO_AUDIT_SHA256="${CARGO_AUDIT_SHA256_AMD64}" \
            PAGEFIND_SHA256="${PAGEFIND_SHA256_AMD64}" ;; \
        arm64) \
            RUST_ARCH="aarch64" \
            RUMDL_SHA256="${RUMDL_SHA256_ARM64}" \
            LYCHEE_SHA256="${LYCHEE_SHA256_ARM64}" \
            TAPLO_SHA256="${TAPLO_SHA256_ARM64}" \
            CARGO_AUDIT_SHA256="${CARGO_AUDIT_SHA256_ARM64}" \
            PAGEFIND_SHA256="${PAGEFIND_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
       esac \
    && tmpdir="$(mktemp -d)" \
    # rumdl (Markdown linter & formatter)
    && curl -fsSL "https://github.com/rvben/rumdl/releases/download/v${RUMDL_VERSION}/rumdl-v${RUMDL_VERSION}-${RUST_ARCH}-unknown-linux-gnu.tar.gz" -o "${tmpdir}/rumdl.tar.gz" \
    && echo "${RUMDL_SHA256}  ${tmpdir}/rumdl.tar.gz" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local/bin -xzf "${tmpdir}/rumdl.tar.gz" rumdl \
    && chmod 0755 /usr/local/bin/rumdl \
    # lychee (async link checker - static musl build for glibc portability)
    && curl -fsSL "https://github.com/lycheeverse/lychee/releases/download/lychee-v${LYCHEE_VERSION}/lychee-${RUST_ARCH}-unknown-linux-musl.tar.gz" -o "${tmpdir}/lychee.tar.gz" \
    && echo "${LYCHEE_SHA256}  ${tmpdir}/lychee.tar.gz" | sha256sum -c - \
    && mkdir -p "${tmpdir}/lychee" \
    && tar --no-same-owner -C "${tmpdir}/lychee" -xzf "${tmpdir}/lychee.tar.gz" \
    && find "${tmpdir}/lychee" -name lychee -type f -exec install -m 0755 {} /usr/local/bin/lychee \; \
    # taplo (TOML formatter & linter)
    && curl -fsSL "https://github.com/tamasfe/taplo/releases/download/${TAPLO_VERSION}/taplo-linux-${RUST_ARCH}.gz" -o "${tmpdir}/taplo.gz" \
    && echo "${TAPLO_SHA256}  ${tmpdir}/taplo.gz" | sha256sum -c - \
    && gzip -dc "${tmpdir}/taplo.gz" > /usr/local/bin/taplo \
    && chmod 0755 /usr/local/bin/taplo \
    # cargo-audit (RustSec crate & compiled Rust binary vulnerability scanner)
    && curl -fsSL "https://github.com/rustsec/rustsec/releases/download/cargo-audit%2Fv${CARGO_AUDIT_VERSION}/cargo-audit-${RUST_ARCH}-unknown-linux-gnu-v${CARGO_AUDIT_VERSION}.tgz" -o "${tmpdir}/cargo-audit.tgz" \
    && echo "${CARGO_AUDIT_SHA256}  ${tmpdir}/cargo-audit.tgz" | sha256sum -c - \
    && mkdir -p "${tmpdir}/cargo-audit" \
    && tar --no-same-owner -C "${tmpdir}/cargo-audit" -xzf "${tmpdir}/cargo-audit.tgz" \
    && find "${tmpdir}/cargo-audit" -name cargo-audit -type f -exec install -m 0755 {} /usr/local/bin/cargo-audit \; \
    # pagefind (static client-side search indexer - static musl build)
    && curl -fsSL "https://github.com/Pagefind/pagefind/releases/download/v${PAGEFIND_VERSION}/pagefind-v${PAGEFIND_VERSION}-${RUST_ARCH}-unknown-linux-musl.tar.gz" -o "${tmpdir}/pagefind.tar.gz" \
    && echo "${PAGEFIND_SHA256}  ${tmpdir}/pagefind.tar.gz" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local/bin -xzf "${tmpdir}/pagefind.tar.gz" pagefind \
    && chmod 0755 /usr/local/bin/pagefind \
    && rm -rf "${tmpdir}"

# Install Trivy (vulnerability & misconfiguration scanner for Go, npm, and Dockerfiles)
ARG TRIVY_VERSION=0.77.0
ARG TRIVY_SHA256_AMD64=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6
ARG TRIVY_SHA256_ARM64=fd74c0251b136a68532f1cdbe38c3a52c2da1b4f11b0b81f643babfbc36ca595
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
        amd64) TRIVY_ARCH="64bit"; TRIVY_SHA256="${TRIVY_SHA256_AMD64}" ;; \
        arm64) TRIVY_ARCH="ARM64"; TRIVY_SHA256="${TRIVY_SHA256_ARM64}" ;; \
        *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
       esac \
    && tmpfile="$(mktemp)" \
    && curl -fsSL "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-${TRIVY_ARCH}.tar.gz" -o "${tmpfile}" \
    && echo "${TRIVY_SHA256}  ${tmpfile}" | sha256sum -c - \
    && tar --no-same-owner -C /usr/local/bin -xzf "${tmpfile}" trivy \
    && rm -f "${tmpfile}" \
    && chmod 0755 /usr/local/bin/trivy

USER vscode

# Smoke-test installed tools at build time as the non-root runtime user
RUN node --version \
    && npm --version \
    && go version \
    && govulncheck -h >/dev/null \
    && hugo version \
    && sass --version \
    && gs --version \
    && rumdl --version \
    && lychee --version \
    && taplo --version \
    && cargo-audit --version \
    && pagefind --version \
    && trivy --version
