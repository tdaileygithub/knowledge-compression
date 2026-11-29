#!/usr/bin/env node
/**
 * Google Antigravity PreToolUse hook for `run_command`.
 *
 * Enforces least-privilege, Makefile-only command execution:
 * - Auto-allows only exact, sandboxed invocations of allowlisted Makefile targets.
 * - Forces manual user confirmation (`force_ask`) for any other command,
 *   shell metacharacters/chaining, or requests with `BypassSandbox: true`.
 * - Fails closed (`force_ask`) on malformed input or unexpected errors.
 */

import fs from "node:fs";

const ALLOWED_TARGETS = [
  "help",
  "build",
  "serve",
  "clean",
  "lint",
  "fmt",
  "check-links",
];

const ALLOWED_COMMAND_RE = new RegExp(
  `^make\\s+(?:${ALLOWED_TARGETS.join("|")})$`
);

const FORBIDDEN_SHELL_CHARS_RE = /[;&|`$()<>\r\n\\]/;

function emit(decision, reason) {
  process.stdout.write(`${JSON.stringify({ decision, reason })}\n`);
}

try {
  const raw = fs.readFileSync(0, "utf8").trim();
  if (!raw) {
    emit(
      "force_ask",
      "Empty hook payload; requiring manual approval for least-privilege safety."
    );
    process.exit(0);
  }

  const payload = JSON.parse(raw);
  const args = payload?.toolCall?.args ?? {};
  const commandLine =
    typeof args.CommandLine === "string" ? args.CommandLine.trim() : "";
  const bypassSandbox = args.BypassSandbox === true;

  if (!commandLine) {
    emit(
      "force_ask",
      "Missing CommandLine in run_command; requiring manual approval."
    );
    process.exit(0);
  }

  if (bypassSandbox) {
    emit(
      "force_ask",
      `Command "${commandLine}" requests BypassSandbox=true; manual approval is required.`
    );
    process.exit(0);
  }

  if (FORBIDDEN_SHELL_CHARS_RE.test(commandLine)) {
    emit(
      "force_ask",
      `Command "${commandLine}" contains shell metacharacters or chaining. Use a single allowlisted Makefile target (${ALLOWED_TARGETS.map((t) => `make ${t}`).join(", ")}) or approve manually.`
    );
    process.exit(0);
  }

  if (ALLOWED_COMMAND_RE.test(commandLine)) {
    emit("allow", `Allowlisted sandboxed Makefile target: ${commandLine}`);
    process.exit(0);
  }

  emit(
    "force_ask",
    `Command "${commandLine}" is outside the allowlisted Makefile targets (${ALLOWED_TARGETS.map((t) => `make ${t}`).join(", ")}); manual approval is required.`
  );
} catch {
  emit(
    "force_ask",
    "Hook failed to parse command payload; failing closed and requiring manual approval."
  );
}
