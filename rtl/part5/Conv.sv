module Conv #(
    parameter WIDTH = 24,
    parameter R = 16,
    parameter C = 17,
    parameter K = 9,
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam MAXS = ((R > C) ? R : C) - K + 1,
    localparam S_BITS = $clog2(MAXS+1),
    localparam ACCW = $clog2(K*K*(128'd1 << (2*WIDTH-2)) + (1<<(WIDTH-1)))+1,
    localparam WIN_MAX = (R - K + 1) * (C - K + 1),
    localparam DEPTH = (WIN_MAX > 16) ? WIN_MAX : 16,
    // mac_array: capture, multiply, then the adder tree. The pipe stalls,
    // so the FIFO does not have to reserve extra slots.
    localparam PIPE = 0,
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
    logic image_go, image_start, memory_fetched, win_valid, step, stall_bar;
    logic [X_ADDR_BITS-1:0] x_addr [N];
    logic signed [WIDTH-1:0] x_data [N];
    logic signed [WIDTH-1:0] w_data [N];
    logic [S_BITS-1:0] S;
    logic signed [WIDTH-1:0] B;
    logic [6:0] Q;
    logic signed [WIDTH-1:0] out;
    logic out_valid;

    // The output FIFO leaves PIPE empty slots, so a stall freezes the pipe
    // before those in-flight window results are dropped.
    assign step = stall_bar;

    control #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) FSM_ctrl (
        .clk(clk), .reset(reset),
        .image_go(image_go), .image_start(image_start), .step(step),
        .S(S),
        .win_valid(win_valid),
        .memory_fetched(memory_fetched),
        .x_addr(x_addr)
    );

    input_mems #(
        .WIDTH(WIDTH), .R(R), .C(C), .K(K)
    ) axis_in (
        .clk(clk), .reset(reset),
        .AXIS_TDATA(INPUT_TDATA),
        .AXIS_TVALID(INPUT_TVALID),
        .AXIS_TUSER(INPUT_TUSER),
        .AXIS_TREADY(INPUT_TREADY),
        .x_addr(x_addr),
        .x_data(x_data),
        .w_data(w_data),
        .S(S), .B(B), .Q(Q),
        .image_go(image_go),
        .image_start(image_start),
        .memory_fetched(memory_fetched)
    );

    mac_array #(
        .WIDTH(WIDTH), .K(K), .ACCW(ACCW)
    ) mac_unit (
        .clk(clk), .reset(reset), .step(step),
        .x_in(x_data), .w_in(w_data),
        .bias(B), .Q(Q),
        .in_valid(win_valid),
        .out(out),
        .out_valid(out_valid)
    );

    fifo_out #(
        .WIDTH(WIDTH), .DEPTH(DEPTH), .PIPE_SLOTS(PIPE)
    ) axis_out (
        .clk(clk), .reset(reset),
        .IN_AXIS_TDATA(out),
        .IN_AXIS_TVALID(out_valid),
        .IN_AXIS_TREADY(stall_bar),
        .OUT_AXIS_TDATA(OUTPUT_TDATA),
        .OUT_AXIS_TVALID(OUTPUT_TVALID),
        .OUT_AXIS_TREADY(OUTPUT_TREADY)
    );
endmodule
