module alias_table #(
    parameter WIDTH = 16;
    parameter R = 16,
    parameter C = 16,
    parameter K = 2,
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam W_ADDR_BITS = $clog2(K*K),
    localparam SIZE = (X_ADDR_BITS > W_ADDR_BITS) ? X_ADDR_BITS : W_ADDR_BITS
) (
    input clk, reset,
    input [X_ADDR_BITS-1:0] X_read_addr,
    output logic [X_ADDR_BITS-1:0] X_read_tag,

    input [X_ADDR_BITS-1:0] X_retire_tag,


    input retire_en;

);
    logic [X_ADDR_BITS] retire_head, retire_tail; 


    //hash-map or renaming counter value to map to memory address 
    memory #(.WIDTH(X_ADDR_BITS), .SIZE(R*C)) X_alias (
        .clk(clk),                  //address by counter value, stores memory_address on rising clk
        .wr_en(retire_en),
        .addr(X_read_addr), 
        .data_in(X_retire_tag),      
        .data_out(X_read_tag)       //data_out port of the W memory should connect directly to the W_data
    );

    alaways_ff @(posedge clk) begin
        if (reset) begin
            retire_head = 0;
            retire_tail = 0;
        end
        else if (retire_en) begin
            retire_tail = retire_tail + S; 

        end 
    end 
    always_comb begin
        
    end 


endmodule

