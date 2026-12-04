# GPT-MONO C/C++ optimization

The calculator can review short real C/C++ source files and export a build recipe. The host SDK builder actually compiles and packages optimized ARM code. It is not an on-device C/C++ compiler and cannot optimize an already compiled TNS without source.

## Calculator

Transfer a plain-text source file as Demo.c.tns or Demo.cpp.tns to the root of My Documents. This is a raw source transfer, not a normal TI document. With compatible Ndless and the updated monodocs module, enter:

    open cpp Demo
    review source
    make it faster
    make it smaller
    export build

The current source is limited to 8192 bytes on the calculator. The review is a pattern-based heuristic, not a semantic analyzer. It may flag comments or strings and does not claim to prove a program correct. The original source is never modified.

## Computer

Install the compatible Ndless SDK and Python 3.9 or later. Transfer the source and exported Demo-build.tns back to your computer. Run:

    python3 scripts/optimize_ndless.py Demo.cpp.tns --recipe Demo-build.tns --compare --output Demo-optimized.tns

Multiple source files and --include directories are supported. Alternatively select --profile size, speed, memory or balanced. Size and memory use -Os; speed and balanced use -O2. The memory profile is not a guarantee of lower peak RAM. All builds use section garbage collection and collect compiler stack-usage reports. No fast-math or CPU-specific extensions are enabled.

For projects with special libraries or custom linker scripts, retain their existing build system and integrate the flags manually. Compare compiler reports and run original/optimized applications on the intended hardware before relying on the result. The builder only compiles trusted source; it does not execute the output on the host. The generated TNS is not guaranteed to run on OS 3.9.0.463 until tested on that device.
