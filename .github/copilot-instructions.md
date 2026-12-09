# GitHub Copilot Instructions for Actions Runner Images Repository

## Scope and goals

- This repository serves as the source for Ubuntu Docker/OCI runner images. The active publishing workflows build Ubuntu 22.04, 24.04, 26.04, and Ubuntu Slim for x64/amd64.
- Emphasize best practices for contributing to open-source projects, including code style, commit messages, and pull request etiquette.
- Prefer clarity and correctness over creativity. If information is missing, ask clarifying questions or insert TODOs instead of guessing.

## Architecture overview

- **What this repo builds:** Ubuntu Docker/OCI images for container-based runner environments. The active publishing workflows build Ubuntu 22.04, 24.04, 26.04, and Ubuntu Slim for x64/amd64.
- **Platforms:** The active container workflows build Ubuntu. Windows and macOS images are not built or published by this repository.
- **Build systems:**
  - Ubuntu containers use Docker Buildx, upstream Ubuntu installers, matching toolsets, and container-specific overlays.
  - Ubuntu Slim uses a separate Dockerfile and shell-based validation.
- **Build flow:** Docker copies the selected Ubuntu tools and scripts into a base image, runs installation and validation logic, tests Docker-in-Docker behavior, generates the software report, signs the image, and publishes it. Details: [docs/build-container-images.md](../docs/build-container-images.md).

## Repository map

| Path | What lives here |
| --- | --- |
| `images/ubuntu-container/` | Docker build, container overlays, tests, reports, and container documentation. |
| `images/ubuntu-slim/` | Docker-based slim image: `Dockerfile`, `test.sh`, report generator, and toolsets. |
| `images/ubuntu/` | Ubuntu toolsets, upstream installers, tests, templates, and report generators used by container builds. |
| `helpers/` | Shared JSON schema and software-report helpers. |
| `docs/` | Build and topic docs (start with `build-container-images.md`). |
| `schemas/` | JSON schema for toolset files. |
| `.github/workflows/` | CI: per-image builds, linting, tests, and JSON schema validation. |
| `.vscode/` | Recommended extensions and editor settings for contributors. |

## Key workflows

- **Adding or updating a tool** (the most common change) requires, together:
  1. an install script in `images/ubuntu/scripts/build/` (reuse existing helpers),
  2. a Pester validation test in `images/ubuntu/scripts/tests/`, registered from the install script with `invoke_tests "<TestFile>" "<TestName>"`,
  3. an update to `images/ubuntu/scripts/docs-gen/Generate-SoftwareReport.ps1` when applicable, and
  4. version entries in the relevant `toolsets/toolset-*.json` when the tool is versioned.

  Open an issue and get approval before adding a new tool. Full guide: [CONTRIBUTING.md](../CONTRIBUTING.md#adding-a-new-tool-to-an-image).
- **Building or testing an image:** follow [docs/build-container-images.md](../docs/build-container-images.md) and run the Docker test scripts.
- **CI:** workflows in `.github/workflows/` include per-image builds, `tools_linter.yml`, `tools_powershell-tests.yml`, and `tools_validate-json-schema.yml`.
- **Submitting changes:** fork, branch, make the change, validate, then open a focused pull request. See [CONTRIBUTING.md](../CONTRIBUTING.md#submitting-a-pull-request) and `.github/pull_request_template.md`.
- **Good practices from real contributions:** keep install scripts thin and reuse existing helpers instead of re-implementing version resolution or download logic; prefer surgical compatibility fixes over broader runtime changes; register validation tests from the install script so the container build verifies the change;
  fail fast when versions or assets cannot be resolved; and only add software-report or toolset entries when they are truly applicable to the tool's packaging and versioning model.

## Onboarding new contributors

- For a guided, interactive introduction to this repository, use the **`onboarding` skill** (`.github/skills/onboarding/`). Trigger it with phrases like "Start onboarding", "give me a tour", or "help me get started".
- The skill walks newcomers through the architecture, repository map, and the add-a-tool workflow step by step (pausing for checkpoints), and also supports free exploration.

## Code and command instructions

- Follow the code style guide in [CONTRIBUTING.md](../CONTRIBUTING.md#code-style-guide) for Bash and PowerShell scripts, including naming conventions, file structure, and indentation rules.
- Reuse Ubuntu helpers when writing installation and validation scripts.
- Keep tests simple, non-mutating, and aligned with the real install behavior; they should verify the tool works in the container instead of asserting on mocks or synthetic state.
- Always confirm versions and installation paths against existing toolset files and installation scripts.
- When a change is non-obvious, leave a short comment or link to the issue explaining the compatibility rationale, especially for temporary pins or platform-specific workarounds.

## Output format

- Use GitHub Flavored Markdown only. Avoid raw HTML unless necessary.
- One H1 (`#`) per page, followed by logical, sequential headings (`##`, `###`, …).
- Use fenced code blocks with language identifiers (` ```bash `, ` ```json `, ` ```yaml `, etc.).
- Use blockquote callouts for notes:
  > [!NOTE] Context or nuance  
  > [!TIP] Helpful hint  
  > [!WARNING] Risks or breaking changes  
  > [!IMPORTANT] Critical requirement for functionality

## Style and tone

- Audience: Open-source contributors and developers building Ubuntu runner containers. Assume familiarity with CI/CD and Docker concepts, and explain container-specific overlays and nested container runtime behavior.
- Voice: Second person ("you"), active voice, imperative for operational steps.
- Be concise: short paragraphs and sentences. Prefer lists and step-by-steps, especially for operational procedures and troubleshooting.
- Use inclusive, accessible language. Avoid idioms, sarcasm, and culturally specific references.
- English: en-US (spelling, punctuation, and units).

## Safety and integrity

- Do not expose sensitive credentials (API tokens, Azure subscription IDs, etc.) in code examples.
- Do not fabricate tool versions, installation paths, or software availability without verifying against toolset files or actual installation scripts.
- Always call out assumptions and limitations explicitly, especially for changes affecting runner image behavior or software availability.
- If ambiguous requests are made about image modifications, ask clarifying questions about target OS, tool versions, and compatibility requirements before proceeding.
