Simulation support, in the same part folders as `rtl/` and `tb/`.

`genParamsN` is the only writer of that part's `params.sv`. `simParamsN` calls it, compiles that part's default named `rtl/` and `tb/` files (plus DesignWare multipliers where needed), then simulates. From the repo root, `vsim` runs that script on CAD.

```bash
source scr/env.sh
link && vsim mac_tb mac_pipe   # Part 1 default (mac_pipe only)
link && vsim mac_tb mac        # Part 1 non-pipelined mac only
link && vsim Conv_tb Conv_mod
```

Run a part by hand from its `sim/partN` directory, for example `./simParams1 8 24 1 115702978 0` (mac_pipe) or `./simParams4 12 8 8 5 0 0 115702978 0`.
