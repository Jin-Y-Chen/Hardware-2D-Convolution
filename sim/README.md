Simulation support, in the same part folders as `rtl/` and `tb/`.

`genParamsN` is the only writer of that part's `params.sv`. `simParamsN` calls it, then runs Questa on a library you already compiled. From the repo root, `vlog` runs the same `genParamsN` for the part it compiles, and `vsim` simulates that library.

```bash
source scr/env.sh
link && vlog Conv_tb Conv && vsim
```

Run a part by hand from its `sim/partN` directory, for example `./simParams1 8 24 0 0`.
