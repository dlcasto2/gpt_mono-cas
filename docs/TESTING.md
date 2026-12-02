# Testing GPT-MONO 2.6

## Automated logic checks

The test harness runs under LuaTeX 1.18.0 in the build environment. It mocks `platform.window`, graphics drawing, and TI `var.*` storage; it is not the TI handheld runtime.

Reported passing suites:

- 2.0 compatibility suite
- 2.1 compatibility suite
- 2.3 regression suite
- 2.6 current feature/regression suite

Covered current features include function evaluation traces, ascending/descending function tables, statistics, mode detection, sample/population standard deviation fields, ten-row table limits, malformed data rejection, equation solving, linear systems, polynomial calculus, inference, and memory behavior.

## TNS package checks

Local checks verify the two XML entries, method-13 payload structure, CRC32 values, ScriptApp XML, embedded Lua source, TIXC XML round-trip, central-directory offsets, and TIPD end record.

## Physical-device checklist

- [ ] Open GPT-MONO-2.6.tns on the original CAS Clickpad.
- [ ] Confirm the title and interface render correctly in monochrome.
- [ ] Confirm Enter sends a message.
- [ ] Confirm arrows scroll and move the input cursor as intended.
- [ ] Run `evaluate x^2+1 at x=3`.
- [ ] Run `solve system: 2*x+3*y=7; x-y=1`.
- [ ] Save a named memory item, save the TI document, close it, reopen it, and recall the item.
- [ ] Observe responsiveness and stability during normal use.

Record device model, OS version, exact steps, and any error text for failures.