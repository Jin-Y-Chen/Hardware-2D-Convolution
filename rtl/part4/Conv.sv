// genParams3 writes these defines into sim/part4/params.sv.
`include "../../sim/part4/params.sv"
module Conv #(
    parameter WIDTH = `WIDTHVAL,
    parameter R = `RVAL,
    parameter C = `CVAL,
    parameter K = `KVAL,
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam MAXS = ((R > C) ? R : C) - K + 1,
    localparam S_BITS = $clog2(MAXS+1),
    localparam ACCW = $clog2(K*K*(128'd1 << (2*WIDTH-2)) + (1<<(WIDTH-1)))+1,
    localparam WIN_MAX = (R - K + 1) * (C - K + 1),
    localparam DEPTH = (WIN_MAX > 16) ? WIN_MAX : 16,
    localparam N = K * K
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
    logic image_go, image_start, compute_finished, input_valid, stall_bar;
    logic [X_ADDR_BITS-1:0] X_read_addr [N];
    logic signed [WIDTH-1:0] X_data [N];
    logic signed [WIDTH-1:0] W_data [N];
    logic [S_BITS-1:0] S;
    logic signed [WIDTH-1:0] B;
    logic [6:0] Q;
    logic signed [WIDTH-1:0] X_input0 [N];
    logic signed [WIDTH-1:0] W_input1 [N];
    logic signed [WIDTH-1:0] B1;
    logic [6:0] Q1;
    logic input_valid2;
    logic signed [WIDTH-1:0] out;
    logic y_valid;

    // Cycles in use are 1, 2, 3, 4, and 5. Cycle 3 holds the window before the MAC.
    // stall_bar is the FIFO ready. Low holds the walk and every MAC register.
    // The sums in product_array are past the FIFO, so advancing them would drop a window.

    //cycle 1
    control #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) FSM_ctrl (
        .clk(clk), .reset(reset),
        .en(image_go), .image_start(image_start), .stall_bar(stall_bar), // control does not read en
        .S(S),
        .input_valid(input_valid),
        .memory_fetched(compute_finished),
        .X_read_addr(X_read_addr)
    );

    //cycle 2: memory presents every word of this window with the addresses above
    input_mems #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) axis_in (
        .clk(clk), .reset(reset),
        .AXIS_TDATA(INPUT_TDATA),
        .AXIS_TVALID(INPUT_TVALID),
        .AXIS_TUSER(INPUT_TUSER),
        .AXIS_TREADY(INPUT_TREADY),
        .X_read_addr(X_read_addr),
        .X_data(X_data),
        .W_data(W_data),
        .S(S), .B(B), .Q(Q),
        .image_go(image_go),
        .image_start(image_start),
        .compute_finished(compute_finished)
    );

    //cycle 3: intermediate MEM/MAC register. stall_bar low keeps this window while the FIFO is full.
    always_ff @(posedge clk) begin
        if (reset)
            input_valid2 <= 1'b0;
        else if (stall_bar) begin
            for (int window_tap = 0; window_tap < N; window_tap = window_tap + 1) begin
                X_input0[window_tap] <= X_data[window_tap];
                W_input1[window_tap] <= W_data[window_tap];
            end
            B1 <= B;                         // B1 <= B
            Q1 <= Q;                         // Q1 <= Q
            input_valid2 <= input_valid;     // input_valid2 <= input_valid
        end
    end

    //cycle 4: multiply the held window, then the adder tree
    mac_array #(
        .WIDTH(WIDTH), .K(K), .ACCW(ACCW)
    ) mac_unit (
        .clk(clk), .reset(reset), .stall_bar(stall_bar),
        .input0(X_input0), .input1(W_input1),
        .init_value(B1), .Q(Q1),
        .input_valid(input_valid2),
        .out(out),
        .y_valid(y_valid)
    );

    //cycle 5: memory out register
    fifo_out #(
        .WIDTH(WIDTH), .DEPTH(DEPTH)
    ) axis_out (
        .clk(clk), .reset(reset),
        .IN_AXIS_TDATA(out),
        .IN_AXIS_TVALID(y_valid),          // finished window, aligned with out
        .IN_AXIS_TREADY(stall_bar),
        .OUT_AXIS_TDATA(OUTPUT_TDATA),
        .OUT_AXIS_TVALID(OUTPUT_TVALID),
        .OUT_AXIS_TREADY(OUTPUT_TREADY)
    );
endmodule
