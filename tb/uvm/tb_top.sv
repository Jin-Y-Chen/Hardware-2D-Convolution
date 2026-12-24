`include "uvm_macros.svh"
import uvm_pkg::*;

interface protocol(input logic clk, input logic reset);
  // Internal protocol signals (not in the port list)
  logic       wr_en;
  logic [7:0] wdata;

  // Clocking block to synchronize driving signals to the clock edge
  clocking driver_cb @(posedge clk);
    default input #1 output #1;
    output wr_en;
    output wdata;
  endclocking

  // Modport defining signal access for the driver
  modport DRIVER (clocking driver_cb, input clk, input reset);

endinterface

module tb_top;
    logic clk;
    logic reset;

    //clock generation 
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //reset
    initial begin 
        reset = 1;
        #20 reset = 0;
    end

    //static interface instance connecting DUT and UVM
    protocol intf(clk, reset);

    //DUT instatiation wired directly to the physical interface 
    DUT module_name (
        .clk        (intf.clk),
        .reset      (intf.reset),
        .wr_en      (intf.wr_en),
        .wdata      (intf.wdata)  
    );

    //store intf handle globally under key protocol for UVM
    initial begin 
        uvm_config_db#(virtual protocol)::set(null, "*", "protocol", intf);
        run_test();
    end 

endmodule