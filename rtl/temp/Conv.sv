module memory #(
    parameter WIDTH=16, SIZE=64,
    localparam LOGSIZE=$clog2(SIZE)
)(
    input clk, wr_en, // clock and write enable
    input [LOGSIZE-1:0] addr, // address input
    input [WIDTH-1:0]   data_in, // data input
    output logic [WIDTH-1:0] data_out // data output
);
    logic [SIZE-1:0][WIDTH-1:0] mem;

    always_ff @(posedge clk) begin
        data_out <= mem[addr];

        if (wr_en)
            mem[addr] <= data_in;
    end

endmodule

module counter #(
    parameter SIZE = 32
) (
    input clk, reset, inc_en,
    input [SIZE-1 : 0] prev_count,
    output logic [SIZE-1:0] new_count
);
    always_ff @(posedge clk) begin //same rising edge as the memory write
        if (reset) begin
            new_count <= 0;
        end
        else
            new_count <= prev_count + inc_en;
    end 

endmodule

module Conv #(
    parameter WIDTH = 24,
    parameter R = 16,
    parameter C = 17,
    parameter K = 9,
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam W_ADDR_BITS = $clog2(K*K),
    localparam MAXS = ((R > C) ? R : C) - K + 1,
    localparam S_BITS = $clog2(MAXS+1),
    localparam ACCW = $clog2(K*K*(128'd1 << (2*WIDTH-2)) + (1<<(WIDTH-1)))+1,
    localparam DEPTH = C - K + 1,
    localparam SIZE = (X_ADDR_BITS > W_ADDR_BITS) ? X_ADDR_BITS : W_ADDR_BITS
) (
    input clk, reset,
    // AXI-stream input. Order matches Conv_tb's positional port list.
    input [WIDTH-1:0] INPUT_TDATA,
    input INPUT_TVALID,
    input [S_BITS+7:0] INPUT_TUSER,
    output logic INPUT_TREADY,

    // FIFO-queue output
    output logic [WIDTH-1:0] OUTPUT_TDATA,
    output logic OUTPUT_TVALID,
    input OUTPUT_TREADY
);
    // interconnects
    logic input_loaded, compute_finished, stall_bar;
    logic input_valid, input_valid1, input_valid2;
    logic y_valid, y_valid1, y_valid2, y_valid3, y_valid4;
    logic init_acc, init_acc1, init_acc2, init_acc3;
    logic [W_ADDR_BITS-1:0] W_read_addr;
    logic [X_ADDR_BITS-1:0] X_read_addr;
    logic [S_BITS-1:0] S;
    logic signed [WIDTH-1:0] B, B1, X_data, W_data, X_input0, W_input1;
    logic [6:0] Q, Q1;
    logic signed [WIDTH-1:0] out;

    //cycle 1
    counter #(.SIZE(SIZE)) address_counter (
        .clk(clk), .reset(reset || rst_addr),
        .inc_en(AXIS_TVALID && AXIS_TREADY && ((state == input_W) || (state == input_X))),  
        .prev_count(mem_addr),
        .new_count(mem_addr)
    );

    counter #(
        .SIZE(X_ADDR_BITS)
    ) x_ptr (
        .clk(clk), .reset(reset || reset_X_addr), //reset assert before the next clk when X_read_addr is the last address in the R by C matrix
        .inc_en(input_valid && stall_bar && !set_X_addr),
        .prev_count(X_next_addr),
        .new_count(X_read_addr) // register only; always_comb is what X_read_addr shows
    );

    control #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) FSM_ctrl(
        //shared control
        .clk(clk), .reset(reset), 

        //intermediate input
        .en(input_loaded), .stall_bar(stall_bar),
        .S(S),
        
        .init_acc(init_acc),                    //initate flag 
        .X_read_addr(X_read_addr),
        .W_read_addr(W_read_addr),
        .input_valid(input_valid),
        .memory_fetched(compute_finished),
        .y_valid(y_valid)                       //output to fifo flag
    );

    //cycle 2: control register
    always_ff @(posedge clk) begin 
        init_acc1 <= init_acc;
        input_valid1 <= input_valid;        //move with data read from memory to pre_accum register
        y_valid1 <= y_valid;
    end 

    //cycle 2 : memory register
    input_mems #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) axis_in (
        //shared control
        .clk(clk), .reset(reset),
        //external input
        .AXIS_TDATA(INPUT_TDATA),
        .AXIS_TVALID(INPUT_TVALID),
        .AXIS_TUSER(INPUT_TUSER),
        .AXIS_TREADY(INPUT_TREADY),

        //intermediate output 
        .inputs_loaded(input_loaded),
        .S(S), .B(B), .Q(Q),
        .X_data(X_data),
        .W_data(W_data), 

        //intermediate input
        .compute_finished(compute_finished),
        .X_read_addr(X_read_addr), //drive X_data
        .W_read_addr(W_read_addr) //drive W_data
    );

    //cycle 3: intermediate MEM/MAC register
    always_ff @(posedge clk) begin //intermeidate register MEM/MAC
        init_acc2 <= init_acc1;
        X_input0 <= X_data;
        W_input1 <= W_data;
        B1 <= B;
        Q1 <= Q;
        input_valid2 <= input_valid1;
        y_valid2 <= y_valid1;
    end

    //cycle 4: register to hold init_acc, necessary to not accumulate too fast
    always_ff @(posedge clk) begin
        init_acc3 <= init_acc2;  //cycle 4: inital accumulator 
    end
    
    //cycle 4/m: m stage mac_pipe, where m = 3+n-1
    mac_pipe #(
        .WIDTH(WIDTH), .ACCW(ACCW)
    ) mac_unit (
        //shared control
        .clk(clk), .reset(reset),
        //intermediate input
        .init_acc(init_acc3), .input_valid(input_valid2), .Q(Q1), // .Q(Q1),
        .input0(X_input0), .input1(W_input1), .init_value(B1), //.input0(X_input0), .input1(W_input1), .init_value(B1),
        //intermediate ouput
        .out(out)
    );

    logic y_valid_n8, y_valid_n7, y_valid_n6, y_valid_n5, y_valid_n4, y_valid_n3, y_valid_n2, y_valid_n1, y_valid_n;
    //cycle m: y_valid pipe through
    always_ff @(posedge clk) begin
        y_valid_n3 <= y_valid2;   //n addition cycle
        //y_valid_n3 <= y_valid_n4;   //n addition cycle
        y_valid_n2 <= y_valid_n3;   //n addition cycle
        y_valid_n1 <= y_valid_n2;   //n addition cycle
        y_valid_n <= y_valid_n1;   //n addition cycle
        y_valid3 <= y_valid_n;     //flow along pre_accum register
        y_valid4 <= y_valid3;      //flow along post_accum register   
    end

    //cycle m+1: memory out register
    fifo_out #(
        .WIDTH(WIDTH), .DEPTH(DEPTH)
    ) axis_out (
        //shared control
        .clk(clk), .reset(reset),
        //intermediate input
        .IN_AXIS_TDATA(out),
        .IN_AXIS_TVALID(y_valid4),          //.IN_AXIS_TVALID(y_valid4), // finished sum, aligned with out

        //intermediate output
        .IN_AXIS_TREADY(stall_bar),         // stall is asserted low or IN_AXIS_TREADY = stall_bar

        //external output
        .OUT_AXIS_TDATA(OUTPUT_TDATA),
        .OUT_AXIS_TVALID(OUTPUT_TVALID),
        //external input
        .OUT_AXIS_TREADY(OUTPUT_TREADY)
    );

endmodule