
// genParams1 writes these defines into sim/part1/params.sv.
module pre_accum_ff #(
    parameter WIDTH = 16,
    parameter ACCW  = 24
)(
    input clk, reset, 

    input in_valid,
    input signed [2*WIDTH-1:0] in_product,
    input [6:0] in_Q,

    output logic out_valid,
    output logic signed [2*WIDTH-1:0] out_product,
    output logic [6:0] out_Q
);
    
    always_ff @(posedge clk) begin
        if (reset) begin
            out_product <= '0;
            out_valid <= 1'b0;
            out_Q <= '0;
        end else begin
            // valid must update every cycle so an idle cycle clears en
            out_valid <= in_valid;
            //if (in_valid) begin -- remove to reduce slack(MET) at 1.19ns
            out_product <= in_product;
            out_Q <= in_Q;
            //end
        end
    end 

endmodule 

module accum_post_ff #(
    parameter WIDTH = 16,
    parameter ACCW  = 24
) (
    input clk, reset, en, load_init,
    input [6:0] in_Q,
    input logic signed [WIDTH-1:0] init_value,
    input logic signed [ACCW-1:0] in_accum,

    output logic [6:0] out_Q,
    output logic signed [ACCW-1:0] out_accum
);

    always_ff @(posedge clk) begin
        if (reset)
            out_accum <= '0;
        else if (load_init)
            out_accum <= init_value;
        else if (en)
            out_accum <= in_accum;
    end 

    // Q is loaded aslong as input_vaild is asserted
    always_ff @(posedge clk) begin
        if (reset)
            out_Q <= '0;
        else if (en)
            out_Q <= in_Q;
    end


endmodule

/*
 When both init_acc and input_valid is asser, the product is discarded, though: the Q presented on that
cycle is still captured, since input_valid was 1, and it scales the newly initialized accumulator value.)
This is one rule (init_acc takes effect in one cycle and has priority over accumulation) producing two
different behaviors at two different latencies.

*/
`include "../../sim/part1/params.sv"
module mac_pipe #(
    parameter WIDTH = `WIDTHVAL,
    parameter ACCW  = `ACCWVAL,
    localparam signed [ACCW-1:0] MAXOUT = (1 <<< (WIDTH-1)) - 1,
    localparam signed [ACCW-1:0] MINOUT = -(1 <<< (WIDTH-1))
)(
    input logic signed [WIDTH-1:0] input0, input1, init_value,
    input [6:0] Q,
    output logic signed [WIDTH-1:0] out,
    input clk, reset, init_acc, input_valid
);

    logic signed [2*WIDTH-1:0] product1;
    logic input_valid1;
    logic [6:0] Q1, Q2;
    logic signed [ACCW-1:0] accum, next_accum;

    //pre_accum stage
    //assign product = input0 * input1;
    // DW02_mult_6_stage #(WIDTH, WIDTH) multinstance( //n = 2
    //     input0, 
    //     input1, 
    //     1'b1, 
    //     clk, 
    //     product_n
    // );

    //pre_accum stage by register retimingh instatuation
    logic signed [2*WIDTH-1:0] product_n8, product_n7, product_n6, product_n5, product_n4, product_n3, product_n2, product_n1, product_n;
    always_ff @(posedge clk) begin
        product_n8 <= input0 * input1;
        product_n7 <= product_n8;
        product_n6 <= product_n7;
        product_n5 <= product_n6;
        product_n4 <= product_n5;
        product_n3 <= product_n4;
        product_n2 <= product_n3;
        product_n1 <= product_n2;
        product_n  <= product_n1;
    end
    
    logic input_valid_n8, input_valid_n7, input_valid_n6, input_valid_n5, 
    input_valid_n4, input_valid_n3, input_valid_n2, input_valid_n1, input_valid_n;

    logic [6:0] Q_n8, Q_n7, Q_n6, Q_n5, Q_n4, Q_n3, Q_n2, Q_n1, Q_n;
    logic init_acc_n8, init_acc_n7, init_acc_n6, init_acc_n5, init_acc_n4, init_acc_n3, init_acc_n2, init_acc_n1, init_acc_n;
    logic [WIDTH-1:0] init_value_n8, init_value_n7, init_value_n6, init_value_n5, init_value_n4, init_value_n3, init_value_n2, init_value_n1, init_value_n;
    // N-1 register for pipeline multiple flow through 
    always_ff @(posedge clk) begin 
        input_valid_n8 <= input_valid;
        input_valid_n7 <= input_valid_n8;
        input_valid_n6 <= input_valid_n7;
        input_valid_n5 <= input_valid_n6;
        input_valid_n4 <= input_valid_n5;
        input_valid_n3 <= input_valid_n4;
        input_valid_n2 <= input_valid_n3;
        input_valid_n1 <= input_valid_n2;
        input_valid_n  <= input_valid_n1;

        Q_n8 <= Q;
        Q_n7 <= Q_n8;
        Q_n6 <= Q_n7;
        Q_n5 <= Q_n6;
        Q_n4 <= Q_n5;
        Q_n3 <= Q_n4;
        Q_n2 <= Q_n3;
        Q_n1 <= Q_n2;
        Q_n  <= Q_n1;

        init_acc_n8 <= init_acc;
        init_acc_n7 <= init_acc_n8;
        init_acc_n6 <= init_acc_n7;
        init_acc_n5 <= init_acc_n6;
        init_acc_n4 <= init_acc_n5;
        init_acc_n3 <= init_acc_n4;
        init_acc_n2 <= init_acc_n3;
        init_acc_n1 <= init_acc_n2;
        init_acc_n  <= init_acc_n1;

        init_value_n8 <= init_value;
        init_value_n7 <= init_value_n8;
        init_value_n6 <= init_value_n7;
        init_value_n5 <= init_value_n6;
        init_value_n4 <= init_value_n5;
        init_value_n3 <= init_value_n4;
        init_value_n2 <= init_value_n3;
        init_value_n1 <= init_value_n2;
        init_value_n  <= init_value_n1;
    end

    //intermediate register from pre -> accum
    pre_accum_ff #(.WIDTH(WIDTH), .ACCW(ACCW)) reg1 (
        .clk(clk),
        .reset(reset),
        .in_valid(input_valid_n),
        .in_product(product_n),
        .in_Q(Q_n),

        .out_valid(input_valid1),
        .out_product(product1),
        .out_Q(Q1)
    );
    //accum stage
    assign next_accum = product1 + accum;

    //intermediate register from accum -> post
    accum_post_ff #(.WIDTH(WIDTH), .ACCW(ACCW)) reg2 (
        .clk(clk),
        .reset(reset),
        .en(input_valid1),
        .in_Q(Q1),
        .load_init(init_acc_n),
        .init_value(init_value_n),
        .in_accum(next_accum),

        .out_Q(Q2),
        .out_accum(accum)
    );

    //post_accum stage
    always_comb begin : com_output
        if (accum >>> Q2 > MAXOUT)
            out = signed'(MAXOUT[WIDTH-1:0]);
        else if (accum >>> Q2 < MINOUT)
            out = signed'(MINOUT[WIDTH-1:0]);
        else
            out = accum >>> Q2;
    end

endmodule
