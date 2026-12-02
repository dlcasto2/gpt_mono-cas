# Project status — GPT-MONO 2.6

## Implemented in the current build

- Offline arithmetic and supported symbolic expression parsing
- Linear and quadratic equation solving
- Unique 2x2 and 3x3 linear systems via Gauss-Jordan elimination
- Polynomial differentiation/integration for supported polynomial forms
- Function evaluation and bounded function tables
- Statistics for up to 16 numeric values
- Fact/rule inference, contradiction checks, and named memory
- Monochrome conversation interface with keypad input/navigation

## Validation

- Lua logic tests were run in LuaTeX 1.18.0 with mocked TI display and variable APIs.
- Regression coverage includes the earlier 2.0, 2.1, and 2.3 feature suites.
- The generated TNS container passed local structural, CRC, embedded-script, and XML round-trip checks.

## Not yet verified

- Launch and rendering on the physical original TI-Nspire CAS Clickpad
- Actual key event mapping and editing behavior on the handheld
- Runtime speed and memory use on the handheld
- Persistence after save, close, and reopen on the handheld

Do not treat simulated checks as proof of on-device compatibility.