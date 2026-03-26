# ladder-filter-testbench-model-csound

Optional Csound model package for `ladder-filter-testbench`.

## Model Summary

This package wraps Csound's built-in `moogladder` opcode and exposes it through
`ladder-filter-testbench`'s `LadderFilter` interface.

Repository contents:
- `ladder_filter.hpp`: wrapper around the Csound opcode
- `CMakeLists.txt`: model target definition plus Csound external integration
- `csound_external.cmake`: helper functions for building and staging Csound
- `.gitmodules`: upstream Csound dependency location under `lib/Csound/`

This repository is intended to be cloned directly into:

```text
models/csound/
```

The upstream Csound source tree is expected at:

```text
lib/Csound/
```

## Using This Model From The Main Repository

From the main `ladder-filter-testbench/` directory:

```bash
git clone https://github.com/oyama/ladder-filter-testbench-model-csound models/csound
git -C models/csound submodule update --init --recursive
```

Then add or uncomment the corresponding model registration in the main
repository's top-level `CMakeLists.txt`:

```cmake
testbench_register_model(csound)
```

Finally, re-run CMake in the main repository.

## Notes

- This repository contains the integration layer only.
- The Csound upstream project keeps its own license terms.
- The testbench builds the upstream Csound library into `build/models/csound/`
  and stages the runtime files under `build/models/csound/_stage/`.
- The wrapper only uses Csound's built-in `moogladder` opcode. External plugin
  directory scanning is disabled in the wrapper so that the model does not
  depend on platform-specific plugin search paths.
