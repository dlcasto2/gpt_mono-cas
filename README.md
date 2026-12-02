# GPT-MONO CAS

GPT-MONO is an offline assistant experiment for the original monochrome TI-Nspire CAS Clickpad.

## Current release

**GPT-MONO 2.6** is the current development baseline.

- Target: original TI-Nspire CAS Clickpad, monochrome display
- Lua scripting API requested: 2.4
- Runtime model: deterministic, offline Lua application (not the full ChatGPT language model)
- Ready-to-open document: a release download will be published when the binary is attached to GitHub Releases.

## Features in 2.6

- Arithmetic parser with operation traces
- Linear and quadratic equation solving
- 2-variable and 3-variable linear systems using Gauss-Jordan elimination
- Polynomial differentiation and integration for supported expressions
- Function evaluation and short function tables
- Descriptive statistics for small data sets
- Fact/rule inference, contradiction checks, and document-backed memory
- Monochrome chat UI and keypad navigation

## Installation

See [docs/INSTALL.md](docs/INSTALL.md). The ready-made TNS document is included in the downloadable project bundle.

## Validation status

The automated test harness uses mocked TI window and variable APIs. Local package validation checks the TNS container, XML entries, CRCs, method-13 payloads, and embedded Lua source. **The original handheld has not yet been physically tested.** Actual keypad mapping, rendering, performance, and persistence must be confirmed on the calculator.

See [docs/STATUS.md](docs/STATUS.md) and [docs/TESTING.md](docs/TESTING.md).

## Development principles

- Preserve the monochrome Clickpad target and Lua API 2.4 compatibility.
- Do not describe the offline rule-based assistant as a full language model.
- Keep resource usage bounded for the handheld.
- Keep a regression test for every new feature.
- Treat physical-device verification as a separate requirement from simulated tests.
