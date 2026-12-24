`include "uvm_macros.svh"

import uvm_pkg::*;

//=============================================================================
// File        : sequence_test.sv
// Description : UVM sequence item, sequence, and standalone testbench example
//               demonstrating factory creation, field automation macros,
//               constrained randomization, and sequence execution macros.
//=============================================================================

`include "uvm_macros.svh"

import uvm_pkg::*;

//=============================================================================
// Class: sequence_item
// Description: Transaction object representing a single read/write operation.
//=============================================================================
class sequence_item extends uvm_sequence_item;

    // -------------------------------------------------------------------------
    // Control and Address Fields
    // -------------------------------------------------------------------------
    rand bit [3:0] addr;
    rand bit wr_en;
    rand bit rd_en;

    // -------------------------------------------------------------------------
    // Payload Fields
    // -------------------------------------------------------------------------
    rand bit [7:0] wdata;

    // -------------------------------------------------------------------------
    // Analysis / Response Fields
    // -------------------------------------------------------------------------
    bit [7:0] rdata;

    // -------------------------------------------------------------------------
    // UVM Factory Registration and Field Automation Macros
    // -------------------------------------------------------------------------
    // Registers sequence_item with the UVM factory and enables built-in
    // copy, compare, print, sprint, record, pack, and unpack for listed fields.
    // (See UVM Field Automation Reference Notes below this class.)
    `uvm_object_utils_begin(sequence_item)
        `uvm_field_int(addr, UVM_ALL_ON)        // UVM_ALL_ON: include the field in every operation
        `uvm_field_int(wr_en, UVM_ALL_ON)
        `uvm_field_int(rd_en, UVM_ALL_ON)
        `uvm_field_int(wdata, UVM_ALL_ON)
    `uvm_object_utils_end

    // -------------------------------------------------------------------------
    // Constructor
    // -------------------------------------------------------------------------
    function new (string name = "sequence_item");
        super.new(name);
    endfunction

    // -------------------------------------------------------------------------
    // Constraints
    // -------------------------------------------------------------------------
    // Exactly one of wr_en and rd_en is 1 after randomize(): never both, never neither.
    constraint wrd_rd_c {wr_en != rd_en; };

    //=============================================================================
    // UVM Field Automation Reference Notes
    // -----------------------------------------------------------------------------
    // Registration Syntax:
    //   Without field macros : `uvm_object_utils(TYPE)
    //   With field macros    : `uvm_object_utils_begin(TYPE)
    //                            `uvm_field_*(FIELD, FLAG)
    //                          `uvm_object_utils_end
    //   Components (driver, monitor, env, test) use `uvm_component_utils*.
    //
    // Field Macro Suffixes:
    //   _int, _enum, _string, _object, _real, _event,
    //   _array_*, _sarray_*, _queue_*, _aa_*
    //
    // Operation Flags (FLAG argument):
    //   UVM_ALL_ON      : Enable all field operations (copy, compare, print,
    //                     record, pack/unpack).
    //   UVM_DEFAULT     : Use the default flag settings (same as UVM_ALL_ON).
    //   UVM_NOCOPY      : Do not copy this field.
    //   UVM_NOCOMPARE   : Do not compare this field.
    //   UVM_NOPRINT     : Do not print this field.
    //   UVM_NODEFPRINT  : Do not print the field if it equals its default value.
    //   UVM_NOPACK      : Do not pack or unpack this field.
    //   UVM_NORECORD    : Do not record this field.
    //   UVM_PHYSICAL    : Treat as a physical field (uses physical policy setting).
    //   UVM_ABSTRACT    : Treat as an abstract field (uses abstract policy setting).
    //   UVM_READONLY    : Disallow setting this field via set_*_local methods.
    //
    // Radix Flags (OR with an operation flag, e.g. UVM_ALL_ON | UVM_HEX):
    //   UVM_BIN         : Print/record in binary (base-2).
    //   UVM_DEC         : Print/record in signed decimal (base-10).
    //   UVM_UNSIGNED    : Print/record in unsigned decimal (base-10).
    //   UVM_OCT         : Print/record in octal (base-8).
    //   UVM_HEX         : Print/record in hexadecimal (base-16).
    //   UVM_STRING      : Print/record in string format.
    //   UVM_TIME        : Print/record in time format.
    //=============================================================================

endclass

//=============================================================================
// Class: seqeuence
// Description: Example UVM sequence that runs a write sub-sequence and then a
//              read sub-sequence on the same sequencer.
//
// Reference Base Class:
//   virtual class uvm_sequence #(
//       type REQ = uvm_sequence_item,
//       type RSP = REQ
//   ) extends uvm_sequence_base;
//   REQ is the item type sent to the driver; RSP is the optional response type.
//
// Notes:
//   - The user writes body(). The hooks pre_start, pre_body, post_body, and
//     post_start are optional overrides. start() calls them automatically, so
//     the user never calls them directly.
//   - pre_body and post_body run only when start() is called with
//     call_pre_post = 1 (the default for a top-level sequence started from a
//     test). They are skipped for sub-sequences started by `uvm_do.
//   - write_sequence and read_sequenc must be declared before this class.
//=============================================================================
class seqeuence extends uvm_sequence#(sequence_item);

    // Sub-sequence handles
    // write_sequence wr_seq;
    // read_sequence rd_seq;

    // UVM factory registration. Sequences are objects, so they use
    // `uvm_object_utils. The argument must be this class's own name.
    `uvm_object_utils(sequence)

    // Constructor
    function new (string name = "sequence");
        super.new(name);
    endfunction

    // -------------------------------------------------------------------------
    // Task: body
    // Description: Generates the stimulus. Here, each `uvm_do creates,
    //              randomizes, and runs one sub-sequence to completion on
    //              this sequence's sequencer, so wr_seq finishes before rd_seq
    //              starts.
    // -------------------------------------------------------------------------
    virtual task body();

        `uvm_do(req); //req is automatically declared

        // For a sequence item, `uvm_do(req) expands to roughly:
        //   req = sequence_item::type_id::create("req"); // Create the item
        //   start_item(req);          // wait_for_grant(), then pre_do()
        //   assert(req.randomize());  // Randomize the item
        //   finish_item(req);         // mid_do(), send_request(),
        //                             // wait_for_item_done(), post_do()
        //
        // `uvm_do does not call get_response(). If the driver returns a
        // response, call get_response(rsp) yourself after the item is sent.
        //
        // The explicit start_item()/finish_item() form above is the style most
        // UVM guidelines recommend over the `uvm_do family.
        //
        // Common UVM sequence macros:
        //   `uvm_do(req)                                 // Create, randomize, send
        //
        //   `uvm_create(req);                            // Create only
        //   assert(req.randomize());
        //   `uvm_send(req);                              // Send without randomizing
        //
        //   `uvm_create(req);
        //   `uvm_rand_send(req);                         // Randomize, then send
        //
        //   `uvm_do_with(req, { wr_en == 1; })           // With inline constraints
        //   `uvm_do_pri(req, PRIORITY)                   // With arbitration priority
        //   `uvm_do_pri_with(req, PRIORITY, { wr_en == 1; }) // Priority, then constraints
        //
        //   `uvm_send_pri(req, PRIORITY)
        //   `uvm_rand_send_with(req, { rd_en == 1; })
        //   `uvm_rand_send_pri(req, PRIORITY)
        //   `uvm_rand_send_pri_with(req, PRIORITY, { rd_en == 1; })
        //
        // Virtual sequences use the _on variants to choose a sequencer, e.g.
        //   `uvm_do_on(req, SEQR), `uvm_do_on_with(req, SEQR, { ... }),
        //   `uvm_do_on_pri_with(req, SEQR, PRIORITY, { ... }), `uvm_create_on(req, SEQR).
        //
        // PRIORITY only matters when the sequencer arbitration mode uses
        // priority (e.g. UVM_SEQ_ARB_STRICT_FIFO). Higher values win; the
        // default is -1, meaning the sequence's own priority.

    endtask

    //=============================================================================
    // UVM Sequence Reference Notes
    // -----------------------------------------------------------------------------
    // Key Properties:
    //   - body()      : Defines the stimulus generation behavior of the sequence.
    //   - m_sequencer : Generic uvm_sequencer_base handle to the sequencer running
    //                   this sequence. start(sequencer) sets it automatically.
    //   - p_sequencer : Handle with the user's sequencer type, used to reach
    //                   fields of that sequencer. `uvm_declare_p_sequencer(TYPE)
    //                   declares it and casts m_sequencer to TYPE at start().
    //
    // Execution Flow (triggered via sequence_name.start(sequencer_name)):
    //   1. pre_start()
    //   2. pre_body()             // only if call_pre_post = 1
    //   3. body()
    //        For each item sent in body():
    //        - start_item():  wait_for_grant(), pre_do()
    //        - randomize()
    //        - finish_item(): mid_do(), send_request(), wait_for_item_done(),
    //                         post_do()
    //   4. post_body()            // only if call_pre_post = 1
    //   5. post_start()
    //
    // start() blocks until body() returns. pre_do, mid_do, and post_do are hooks
    // on the parent sequence and run for every item or sub-sequence it sends.
    //=============================================================================

endclass

//=============================================================================
// Class: sequencer
// Description: Controls the flow of request and response sequence_items
//              between sequences and the driver.
//
// Role of the Sequencer:
//   1. Arbitration       : When multiple sequences run concurrently on one
//                          sequencer, selects which sequence sends the next
//                          item (FIFO by default; configurable via
//                          set_arbitration() to priority, weighted, or random).
//   2. Handshake         : Bridges sequence calls (start_item / finish_item)
//                          to driver calls (get_next_item / item_done).
//   3. State & Responses : Exposes shared state via p_sequencer and routes
//                          optional responses from the driver back to the
//                          originating sequence.
//
// TLM Connection:
//   - Components (not transactions) communicate over TLM interfaces;
//     transactions (uvm_sequence_item) are the data objects carried over them.
//   - uvm_sequencer provides seq_item_export; uvm_driver provides seq_item_port.
//   - Connect them in the parent component's connect_phase() (typically in the
//     uvm_agent, after both are created in build_phase()):
//       drv.seq_item_port.connect(sqr.seq_item_export);
//
// Selecting Which Sequence Runs:
//   - connect() only wires the pipe; it does not pick a sequence.
//   - The test chooses which sequence runs during run_phase() by calling:
//       seq.start(env.agt.sqr);
//   - That binds seq to sqr, runs seq.body(), and feeds its items through
//     seq_item_export to the driver's seq_item_port.
//=============================================================================
class sequencer extends uvm_sequencer#(sequence_item);

    // UVM Factory Registration
    // Note: `uvm_component_utils(sequencer) is preferred in modern UVM
    // (`uvm_sequencer_utils is deprecated in UVM 1.1d/1.2).
    `uvm_sequencer_utils(sequencer);

    // Constructor
    function new (string name, uvm_componentparent);
        super.new(name, parent);
    endfunction

    // Connection belongs in the parent agent's connect_phase():
    //   driver.seq_item_port.connect(sequencer.seq_item_export);

endclass

//=============================================================================
// Module: sequence_item_tb
// Description: Standalone testbench to instantiate, randomize, and print a
//              sequence_item object via the UVM factory.
//=============================================================================
module sequence_item_tb;

    // Handle to the sequence_item transaction object
    sequence_item seq_i;

    initial begin
        // Create a sequence_item instance through the UVM factory
        seq_i = sequence_item::type_id::create();

        // Randomize transaction fields and report an error on failure
        if (!seq_i.randomize())
            `uvm_error("RAND", "sequence_item randomization failed")

        // Display randomized field values using UVM field automation
        seq_i.print();

    end

endmodule

/*

get_next_item : blocks until a req sequence_item is avaailable in the sequencer

try_next_item : non-blocking variatn of the get_next_item() method. 
It will return a nuill pointer if there is no req sequence_item available in the sequencer.

item_done : non-blocking method completes the driver-sequencer handshake and it should be called after a get_next_item() or a sucessful
try_next_item() call

put : non-blocking and is used to place an rsp sequence_item in the sequencer

*/

`define DRIV_IF vif.DRIVER.driver_cb // Shorthand alias for the driver's clocking block

class driver extends uvm_driver #(sequence_item):

    //virtual interface 
    virtual protocol vif; // Virtual(not a copy) interface handle retrieved via uvm_config_db::get

    `uvm_component_utils(driver)

    //uvm_analysos_port #(sequence_item) Drvr2Sb_port;

    //constructor
    function new (string name = "driver", uvm_component parent);
        super.new(name, parent);
    endfunction

    //to be place in the build_phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        //get the interface handle using config_db
        if(!uvm_config_db#(virtual vif_handle)::get(this, "", "clk_reset", vif))
            `uvm_fatal("NO_VIF", {"virtual interface must be set for: ", get_full_name(), ".vif"});
    endfunction

    //run phase: add driving logic, get the seq_item and drive to DUT signals 
    virtual task run_phase(uvm_phase phase);
        forever begin
            seq_item_port.get_next_item(req);
            //respond_to_transfer(req);
            driver();
            seq_item_port.item_done();
        end 
    endtask;

    //drive
    virtual task drive();
        req.print();
        `DRIV_IF.wr_en <= 0;
        `DRIV_IF.rd_en <= 0;
        @(posedge vif.DRIVER.clk);
        `DRIV_IF.addr <= req.addr;

        if (req.wr_en) begin
            `DRIV_IF.wr_en <= req.wr_en;
            `DRIV_IF.wdata <= req.wdata;
            //$display("\tADDR = %0h \tWDATA = %0h", req.addr, trans.wdata);
            @(posedge vif.DRIVER.clk);
        end

        if (req.rd_en) begin
            `DRIV_IF.rd_en <= req.rd_en;
            @(posedge vif.DRIVER.clk);
            `DRIV_IF.rd_en <= 0;
            @(posedge vif.DRIVER.clk);
            req.rdata = 'DRIV_IF.rdata;
            //$display("\tADDR = %0h \tRDATA = %0h", trans.addr, 'DRIV_IF.rdata);
        end

        $display("-------------------------");
    endtask
endclass


endclass

