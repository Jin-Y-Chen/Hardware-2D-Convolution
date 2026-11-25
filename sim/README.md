Simulation support, in the same part folders as `rtl/` and `tb/`.

`genParamsN` is the only writer of that part's `params.sv`. `simParamsN` calls it, compiles that part's `rtl/` and `tb/` plus the DesignWare multiplier models, then simulates. From the repo root, `vsim` runs that script on CAD.

```bash
source scr/env.sh
link && vsim Conv_tb Conv_mod
```

Run a part by hand from its `sim/partN` directory, for example `./simParams1 8 24 0 0`.
