# Install GPT-MONO 2.6

## Target

Original monochrome TI-Nspire CAS Clickpad. The Lua source requests scripting API 2.4 and is intended for the OS 3.9-era target.

## Install the ready-made document

1. Download and extract the GPT-MONO 2.6 bundle.
2. Transfer `GPT-MONO-2.6.tns` to the calculator using TI-Nspire Student Software, TI-Nspire Computer Link, or your normal transfer method.
3. Open the document from My Documents.
4. Open the page containing the GPT-MONO ScriptApp.
5. Type `HELP` to see available commands.

## Example commands

```text
evaluate x^2+1 at x=3
table x^2 from -2 to 4 step 1
stats: 2,4,4,6,8
solve system: 2*x+3*y=7; x-y=1
differentiate x^3+2*x^2+5*x+7
remember project=DevonCraft
save
memory status
```

## Memory

GPT-MONO stores named notes/facts/rules in TI document variables. Enter `SAVE`, then save the TI-Nspire document itself. To verify persistence, close and reopen the saved document and use the recall or memory-status command.

## Edit the source

Open a TI-Nspire document, choose Insert → Script Editor → Insert Script, paste the Lua source, choose Set Script, and save the document. Editing is not required when using the ready-made TNS document.

## Current limitation

The project is offline and deterministic. It is not the full ChatGPT model and has no built-in web access or remote model connection. Physical Clickpad testing is still required.

## Expanded preview and optional knowledge pack

From the successful GPT-MONO Build workflow, download GPT-MONO-2.7-calculator-preview. For the optional external dictionary, also download GPT-MONO-native-tools from a successful native workflow.

- Transfer GPT-MONO-2.7.tns to My Documents and open it normally.
- With working, OS-compatible Ndless, install monodocs.luax.tns where nrequire can load it.
- Transfer MonoKnowledge.tns to the root of My Documents. It is a raw sorted database with a TNS suffix for transfer, not an application to open.
- Keep WORDNET-LICENSE.txt on the host with the distribution. The pack contains selected WordNet definitions and original curated reference entries.
- To create standalone native programs, also transfer MonoProgramTemplate.tns to My Documents.

The database contains 24,576 fixed-size records (6 MiB), selected from WordNet and curated references. Lookup uses a 256-byte record buffer and binary search. Try lookup computer, define language, or lookup ndless build. Built-in references work without the optional pack. The dictionary selects one short gloss per key, not all word senses and not a language model.

The native workflow cross-compiles against a checksum-pinned SDK; this does not establish compatibility with classic OS 3.9.0.463. Test on the intended device before relying on it. If a native workflow fails, the core preview remains independently usable.


## Single-file installer

When the all-in-one build succeeds, transfer only GPT-MONO-All-in-One.tns to the root of My Documents with that exact filename. Open it using a working compatible Ndless installation. It installs the assistant, native extension, native program template and database. It refuses to overwrite existing files; move or back them up first. Once installation succeeds, open GPT-MONO-2.7.tns and delete the installer manually to reclaim storage. The installer stores dictionary records compactly and expands them using bounded buffers. WordNet notices are included in the installer payload and the accompanying host artifact.

This is one transfer file, not one runtime file. The installed assistant uses separate files for low-RAM lookup. The installer requires working Ndless and needs free space for both itself and the expanded files during installation. Physical classic compatibility, including whether the loader accepts appended payloads on the target OS, remains unverified.


## Contextual native app projects

Use HELP APP. Start with new app NAME, enter app code set 5; add 3; mul 2; show, then make it faster, show me the code, or what will it output. Use build it or build app as NAME to export a native TNS through monodocs. Existing files are not overwritten. Use save app and save the TI document, then restore app to resume. Forget app clears the draft. One draft and one undo snapshot are held in memory. Starting another project replaces the active draft.

The optimizer simulates bounded integer instructions and folds constant operations while preserving displayed output and the final accumulator. It does not rewrite arbitrary C, Lua, or installed TNS binaries. The size/speed/memory profiles provide targeted advice; they use the same safe instruction-folding pass and do not reduce the fixed native executable template size.
