// One multiply, then one retiming register. One of these runs for every tap in the K by K window.
module mul_node #(
    parameter W = 8
) (
    input clk, reset, stall_bar,
    input signed [W-1:0] input0, input1,
    output logic signed [2*W-1:0] product
);
    logic signed [2*W-1:0] product_n;

    always_ff @(posedge clk) begin
        if (reset)
            product_n <= '0;
        else if (stall_bar) begin
            product_n <= input0 * input1; // plain multiply
            product <= product_n;         // product_d reset clears this on the next stall_bar cycle
        end
    end
endmodule

// K*K multipliers, then half-sum rows, then shift and saturate.
module mac_array #(
    parameter WIDTH = 24,
    parameter K     = 9,
    parameter ACCW  = 54,
    localparam WINDOW_N = K * K,
    localparam integer STAGES = (WINDOW_N <= 1) ? 0 :
        (((WINDOW_N & (WINDOW_N - 1)) == 0) ? $clog2(WINDOW_N) : ($clog2(WINDOW_N) - 1)), // how many times K*K can be halved to 1
    localparam signed [ACCW-1:0] MAXOUT = (1 <<< (WIDTH-1)) - 1,
    localparam signed [ACCW-1:0] MINOUT = -(1 <<< (WIDTH-1))
) (
    input clk, reset, stall_bar,
    input signed [WIDTH-1:0] input0 [WINDOW_N],
    input signed [WIDTH-1:0] input1 [WINDOW_N],
    input signed [WIDTH-1:0] init_value,
    input [6:0] Q,
    input input_valid,
    output logic signed [WIDTH-1:0] out,
    output logic y_valid
);
    logic signed [2*WIDTH-1:0] product [WINDOW_N]; // mul_node output; one product per window tap
    logic signed [WIDTH-1:0] B2;                 // B2 <= B1; lines up with input0_n
    logic signed [WIDTH-1:0] B3;                 // B3 <= B2; lines up with product
    logic [6:0] Q2;                              // Q2 <= Q1; lines up with input0_n
    logic [6:0] Q3;                              // Q3 <= Q2; lines up with product
    logic y_valid2;                              // y_valid2 <= input_valid2; lines up with input0_n
    logic y_valid3;                              // y_valid3 <= y_valid2; lines up with product
    logic signed [ACCW-1:0] product_wide [WINDOW_N]; // ACCW view of product; continuous, not registered
    logic signed [ACCW-1:0] product_array [1:((STAGES < 1) ? 1 : STAGES)][0:WINDOW_N-1]; // registered half-sums; [STAGES][0] one sum
    // bias_aligned stores the Part 3 init_acc bias (init_value through B2/B3). It is not
    // loaded into an accumulator on a separate init_acc cycle each window; it is added
    // directly in sum_with_bias with the finished product sum. That saves one cycle per new window.
    logic signed [WIDTH-1:0] bias_aligned;       // bias that arrives with product_array[STAGES]
    logic [6:0] shift_aligned;                   // Q that arrives with product_array[STAGES]
    logic valid_aligned;                         // valid that arrives with product_array[STAGES]
    logic signed [ACCW-1:0] sum_with_bias;       // last sum plus bias_aligned; no per-window init_acc cycle
    logic signed [ACCW-1:0] sum_reg;             // registered sum, ready to shift
    logic [6:0] shift_reg;                       // registered Q for that sum
    genvar tap, s, lv;                           // tap: mul_node; s: bias/Q/valid delay; lv: half-sum stage

    // Row length after `stage` floor-halves of WINDOW_N. Constant, so indices stay in range.
    function automatic integer level_len(input integer stage);
        integer v, k;
        begin
            v = WINDOW_N;
            for (k = 0; k < stage; k = k + 1)
                v = v >> 1;
            level_len = v;
        end
    endfunction

    generate
        for (tap = 0; tap < WINDOW_N; tap = tap + 1) begin : window_product
            mul_node #(.W(WIDTH)) mul (
                .clk(clk), .reset(reset), .stall_bar(stall_bar),
                .input0(input0[tap]), .input1(input1[tap]),
                .product(product[tap])
            );
        end
    endgenerate

    // Two cycles, matching the held operands and then the product.
    always_ff @(posedge clk) begin
        if (reset)
            y_valid2 <= 1'b0;
        else if (stall_bar) begin
            B2 <= init_value;        // hold init_acc/bias with the window; not a separate load cycle
            Q2 <= Q;                 // Q2 <= Q1
            y_valid2 <= input_valid; // y_valid2 <= input_valid2, lines up with product_d
            B3 <= B2;                // B3 <= B2; later bias_aligned; lines up with the retimed product
            Q3 <= Q2;                // Q3 <= Q2
            y_valid3 <= y_valid2;    // y_valid2 reset clears this on the next stall_bar cycle
        end
    end

    // Widen each product so the halves below add at the accumulator width.
    generate
        for (tap = 0; tap < WINDOW_N; tap = tap + 1) begin : wide_product
            assign product_wide[tap] = ACCW'(product[tap]);
        end
    endgenerate

    // The next row adds the upper half to the lower half. Length is floor(CUR_N / 2).
    // Row 0 is product_wide. An odd tail is added into the last sum. stall_bar low holds every row.
    // CUR_N / NEXT_N are localparams so the tool does not analyze product_wide[WINDOW_N].
    generate
        if (STAGES != 0) begin : reduce
            for (lv = 0; lv < STAGES; lv = lv + 1) begin : sum_level
                localparam integer CUR_N  = level_len(lv);      // length of this row
                localparam integer NEXT_N = CUR_N >> 1;         // length of the next row
                localparam integer ODD    = CUR_N % 2;          // 1 when CUR_N is odd

                if (lv == 0) begin : from_wide
                    always_ff @(posedge clk) begin
                        if (stall_bar) begin
                            for (int i = 0; i < NEXT_N; i++) begin
                                if (ODD != 0 && (i == NEXT_N - 1))
                                    product_array[1][i] <= product_wide[i]
                                        + product_wide[NEXT_N + i]
                                        + product_wide[CUR_N - 1]; // odd tail, added once
                                else
                                    product_array[1][i] <= product_wide[i]
                                        + product_wide[NEXT_N + i];
                            end
                        end
                    end
                end else begin : from_array
                    always_ff @(posedge clk) begin
                        if (stall_bar) begin
                            for (int i = 0; i < NEXT_N; i++) begin
                                if (ODD != 0 && (i == NEXT_N - 1))
                                    product_array[lv + 1][i] <= product_array[lv][i]
                                        + product_array[lv][NEXT_N + i]
                                        + product_array[lv][CUR_N - 1]; // odd tail, added once
                                else
                                    product_array[lv + 1][i] <= product_array[lv][i]
                                        + product_array[lv][NEXT_N + i];
                            end
                        end
                    end
                end
            end
        end
    endgenerate

    // One register per adder level: Q4 <= Q3, then Q5 <= Q4, and the same for B and y_valid.
    // The first of these copies Q3 on the same edge the first half-sum reads the products.
    // One extra register would add the next window's Q.
    generate
        if (STAGES == 0) begin : flat
            assign bias_aligned = B3;           // one tap has no adder levels to wait for
            assign shift_aligned = Q3;
            assign valid_aligned = y_valid3;
        end else begin : align
            for (s = 0; s < STAGES; s = s + 1) begin : stage
                logic signed [WIDTH-1:0] bias_q;
                logic [6:0] Q_q;
                logic valid_q;
                if (s == 0) begin : first
                    always_ff @(posedge clk) begin
                        if (stall_bar) begin
                            bias_q <= B3;        // B4 <= B3
                            Q_q <= Q3;           // Q4 <= Q3
                            valid_q <= y_valid3; // y_valid2 reset reaches this row through the pipe
                        end
                    end
                end else begin : next
                    always_ff @(posedge clk) begin
                        if (stall_bar) begin
                            bias_q <= stage[s-1].bias_q; // B5 <= B4
                            Q_q <= stage[s-1].Q_q;       // Q5 <= Q4
                            valid_q <= stage[s-1].valid_q; // previous valid_q already follows the reset
                        end
                    end
                end
            end
            assign bias_aligned = stage[STAGES-1].bias_q; // same cycle as product_array[STAGES]
            assign shift_aligned = stage[STAGES-1].Q_q;
            assign valid_aligned = stage[STAGES-1].valid_q;
        end
    endgenerate

    // One element remains. Add bias_aligned (held init_acc value) directly; no init_acc cycle per window.
    assign sum_with_bias = ((STAGES == 0) ? product_wide[0] : product_array[STAGES][0])
        + ACCW'(bias_aligned);

    always_ff @(posedge clk) begin
        if (reset)
            y_valid <= 1'b0; // FIFO write flag; the sum is used only when this is high
        else if (stall_bar) begin
            sum_reg <= sum_with_bias;       // product sum plus bias, ready to shift
            shift_reg <= shift_aligned;
            y_valid <= valid_aligned;
        end
    end

    always_comb begin
        if ((sum_reg >>> shift_reg) > MAXOUT)
            out = signed'(MAXOUT[WIDTH-1:0]);      // positive result past the WIDTH-bit range
        else if ((sum_reg >>> shift_reg) < MINOUT)
            out = signed'(MINOUT[WIDTH-1:0]);      // negative result past the WIDTH-bit range
        else
            out = signed'((sum_reg >>> shift_reg)); // shift by Q, then keep the WIDTH-bit result
    end
endmodule

//https://stackoverflow.com/questions/14467617/verilog-generic-adder-tree
