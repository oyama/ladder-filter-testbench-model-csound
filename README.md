# ladder-filter-testbench-model-csound

Optional Csound model package for `ladder-filter-testbench`.

## Model Summary

This package wraps Csound's built-in `moogladder` opcode and exposes it through
`ladder-filter-testbench`'s `LadderFilter` interface.

Repository contents:
- `ladder_filter.hpp`: wrapper around the Csound opcode
- `CMakeLists.txt`: Csound build and linkage for the testbench model target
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
testbench_register_model(csound NAMESPACE csound_model TARGET csound_model)
```

Finally, re-run CMake in the main repository.

## Notes

- This repository contains the integration layer only.
- The Csound upstream project keeps its own license terms.
