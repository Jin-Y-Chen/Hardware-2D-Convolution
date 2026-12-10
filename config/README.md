`config/design.toml` lists the source files for each `vlog`, `vsim`, and `vsyn` name. `config/param.json` is the file for widths, probabilities, and the clock period. `vlog`, `vsim`, `vsyn`, and `link` read it.

- `vlog`, `vsim`, and `vsyn` write one `sim/partN/params.sv` for the module and compile it. Part 1 (`mac`, `mac_pipe`, `mac_tb`) is package `params` (`WIDTH`, `ACCW`, `PIPELINED`). Part 2 (`input_mems`, `input_mems_tb`) writes `sim/part2/params.sv`. Part 3 (`control`, `Conv`, `Conv_tb`) writes `sim/part3/params.sv`. Those two are `` `define `` files, and the testbench `` `include "params.sv" `` finds that part's file.
- `sim.TVALID_PROB`, `sim.TREADY_PROB`, and `sim.STAGE` are written into the part 2 and part 3 files as `TVPR`, `TRPR`, and `STAGEVAL`. `vsim` also passes `TVALID_PROB` and `STAGE` to `input_mems_tb`. A probability of `0` randomizes that rate. `STAGE` is `1`, `2`, or `3`.
- `syn.period_ns` is written into `CLK_PERIOD` in `syn/runsynth.tcl` on CAD by `vsyn`. `CLK_NAME` and `RST_NAME` stay in that file. `link` syncs `syn/` both ways the same way as `rtl/`, `tb/`, and `sim/`, and skips `params.sv`.

`vsyn --period` writes `syn.period_ns`. Set `"period_ns": "min"` in `config/param.json`, or run `vsyn TOP -period_ns min`: both binary-search the shortest period that meets timing and leave that value in `param.json`. `CLK_NAME` and `RST_NAME` stay in `syn/runsynth.tcl`.

`scr/libaray/cad_common.sh` is the shared host library. `scr/libaray/remote.py` runs on CAD: it rewrites the matching `sim/partN/params.sv` in place, runs `vlog` and console `vsim`, fills `syn/runsynth.tcl`, and runs `dc_shell -f runsynth.tcl`. `link` does not copy `params.sv`.
