// Two copies of X, W, bias, stride, and shift. The load FSM writes the free
// copy while compute reads the other, so it can take a new image immediately.
module input_mems #(
    parameter WIDTH = 16,
    parameter R = 16,
    parameter C = 16,
    parameter K = 3,
    localparam MAXS = ((R > C) ? R : C) - K + 1,
    localparam S_BITS = $clog2(MAXS+1),
    localparam X_ADDR_BITS = $clog2(R*C),
    localparam W_ADDR_BITS = $clog2(K*K),
    localparam SIZE = (X_ADDR_BITS > W_ADDR_BITS) ? X_ADDR_BITS : W_ADDR_BITS,
    localparam N = K * K
) (
    input clk, reset,
    input [WIDTH-1:0] AXIS_TDATA,
    input AXIS_TVALID,
    input [S_BITS+7:0] AXIS_TUSER,
    output logic AXIS_TREADY,

    input [X_ADDR_BITS-1:0] X_read_addr [N], // one address per stored pair from control
    output logic signed [WIDTH-1:0] X_data [N], // bound image bank, combinational read
    output logic signed [WIDTH-1:0] W_data [N], // weight bank selected by rd_w

    output logic [S_BITS-1:0] S, // stride of the bound weight copy
    output logic signed [WIDTH-1:0] B, // bias of the bound weight copy
    output logic [6:0] Q, // shift of the bound weight copy

    output logic image_go, // high while a bank is bound for compute
    output logic image_start, // one-cycle pulse when a full bank is bound
    input compute_finished // last window done; frees the bound image bank
);
    // Same state names as Part 2. input_loaded waits for the next header; the
    // three input_* states write into the free bank.
    enum logic [1:0] {
        input_W,
        input_B,
        input_X,
        input_loaded
    } state, next_state;

    logic new_W; // AXIS_TUSER[0]; 1 loads a new weight bank
    logic rst_addr; // clears address_counter; last word still uses the old mem_addr
    logic [SIZE-1:0] mem_addr; // write address from address_counter

    logic loading_new_w; // header new_W locked when leaving input_loaded
    logic have_w; // at least one weight set is stored for new_W==0 reuse
    logic commit; // last image word this cycle; marks that X bank full
    logic inputs_loaded; // a bank is bound; drives image_go
    logic rd_x; // 0 reads X_memory, 1 reads X_memory1
    logic rd_w; // 0 reads W_memory, 1 reads W_memory1; follows the bound image
    logic wr_x; // 0 writes X_memory, 1 writes X_memory1
    logic wr_w; // 0 writes W_memory, 1 writes W_memory1
    logic x_full0, x_full1; // image bank holds a committed image
    logic rd_w0, rd_w1; // which W bank each full X bank points at
    logic last_w; // W bank used by the most recent new_W==1 load
    logic x_free0, x_free1; // image bank may accept a load
    logic w_free0, w_free1; // weight bank not referenced by a full image
    logic [S_BITS-1:0] S0, S1; // stride stored with each weight copy
    logic signed [WIDTH-1:0] B0, B1; // bias stored with each weight copy
    logic [6:0] Q0, Q1; // shift stored with each weight copy

    logic [W_ADDR_BITS-1:0] W_read_addr [N]; // weight address i equals i
    logic signed [WIDTH-1:0] X_data0 [N], X_data1 [N]; // reads from each X bank
    logic signed [WIDTH-1:0] W_data0 [N], W_data1 [N]; // reads from each W bank

    assign new_W = AXIS_TUSER[0];
    assign x_free0 = !x_full0; // full bank must not be overwritten
    assign x_free1 = !x_full1;
    assign w_free0 = !((x_full0 && !rd_w0) || (x_full1 && !rd_w1)); // busy while an image points here
    assign w_free1 = !((x_full0 && rd_w0) || (x_full1 && rd_w1));
    assign rd_w = rd_x ? rd_w1 : rd_w0; // same role as rd_x, for the weight banks

    // Same address counter as Part 2. rst_addr wins over the increment, so the last word writes at the old address.
    counter #(.SIZE(SIZE)) address_counter (
        .clk(clk), .reset(reset || rst_addr),
        .inc_en(AXIS_TVALID && AXIS_TREADY && ((state == input_W) || (state == input_X))),
        .prev_count(mem_addr),
        .new_count(mem_addr)
    );

    // W matrix (two copies)
    mem_bank #(.WIDTH(WIDTH), .SIZE(K * K), .NREAD(N)) W_memory (
        .clk(clk),
        .wr_en(AXIS_TVALID && AXIS_TREADY && (state == input_W) && !wr_w),
        .wr_addr(mem_addr[W_ADDR_BITS-1:0]),
        .data_in(signed'(AXIS_TDATA)),
        .rd_addr(W_read_addr),
        .rd_data(W_data0)
    );
    mem_bank #(.WIDTH(WIDTH), .SIZE(K * K), .NREAD(N)) W_memory1 (
        .clk(clk),
        .wr_en(AXIS_TVALID && AXIS_TREADY && (state == input_W) && wr_w),
        .wr_addr(mem_addr[W_ADDR_BITS-1:0]),
        .data_in(signed'(AXIS_TDATA)),
        .rd_addr(W_read_addr),
        .rd_data(W_data1)
    );

    // X matrix memory (two copies)
    mem_bank #(.WIDTH(WIDTH), .SIZE(R * C), .NREAD(N)) X_memory (
        .clk(clk),
        .wr_en(AXIS_TVALID && AXIS_TREADY && (state == input_X) && !wr_x),
        .wr_addr(mem_addr[X_ADDR_BITS-1:0]),
        .data_in(signed'(AXIS_TDATA)),
        .rd_addr(X_read_addr),
        .rd_data(X_data0)
    );
    mem_bank #(.WIDTH(WIDTH), .SIZE(R * C), .NREAD(N)) X_memory1 (
        .clk(clk),
        .wr_en(AXIS_TVALID && AXIS_TREADY && (state == input_X) && wr_x),
        .wr_addr(mem_addr[X_ADDR_BITS-1:0]),
        .data_in(signed'(AXIS_TDATA)),
        .rd_addr(X_read_addr),
        .rd_data(X_data1)
    );

    genvar gi;
    generate
        for (gi = 0; gi < N; gi = gi + 1) begin : mem_read
            assign W_read_addr[gi] = W_ADDR_BITS'(gi); // weight i is address i
            assign X_data[gi] = rd_x ? X_data1[gi] : X_data0[gi];
            assign W_data[gi] = rd_w ? W_data1[gi] : W_data0[gi];
        end
    endgenerate

    assign S = rd_w ? S1 : S0;
    assign B = rd_w ? B1 : B0;
    assign Q = rd_w ? Q1 : Q0;
    assign image_go = inputs_loaded; // high while a bank is bound; control does not read en

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= input_loaded;
            wr_x <= 1'b0;
            wr_w <= 1'b0;
            loading_new_w <= 1'b0;
        end else begin
            state <= next_state;
            // Lock the free banks as the header is accepted. Bank 0 wins when both are free.
            if (state == input_loaded && next_state != input_loaded) begin
                wr_x <= x_free0 ? 1'b0 : 1'b1;
                wr_w <= w_free0 ? 1'b0 : 1'b1; // unused when new_W is 0
                loading_new_w <= new_W;        // 0 keeps S, Q, and last_w
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            x_full0 <= 1'b0;
            x_full1 <= 1'b0;
            rd_w0 <= 1'b0;
            rd_w1 <= 1'b0;
            have_w <= 1'b0;
            inputs_loaded <= 1'b0;
            rd_x <= 1'b0;
            image_start <= 1'b0;
            last_w <= 1'b0;
        end else begin
            logic n_full0, n_full1, n_loaded, n_rd;
            image_start <= 1'b0; // one-cycle pulse; set again below only when a bank binds
            n_full0 = x_full0;
            n_full1 = x_full1;
            n_loaded = inputs_loaded;
            n_rd = rd_x; // bank being read; compute_finished clears this one before a new bank is chosen

            if (state == input_loaded && next_state == input_W) begin // sample S and Q with the new-weight header
                if (w_free0) begin
                    S0 <= AXIS_TUSER[S_BITS:1];
                    Q0 <= AXIS_TUSER[S_BITS+7:S_BITS+1];
                end else begin
                    S1 <= AXIS_TUSER[S_BITS:1];
                    Q1 <= AXIS_TUSER[S_BITS+7:S_BITS+1];
                end
            end
            // take in the B (bias) value on the next valid rising edge
            if (AXIS_TVALID && AXIS_TREADY && (state == input_B)) begin
                if (!wr_w)
                    B0 <= signed'(AXIS_TDATA);
                else
                    B1 <= signed'(AXIS_TDATA);
            end
            if (commit) begin // last image word; the address reset still writes it at mem_addr
                if (!wr_x) begin
                    n_full0 = 1'b1;
                    rd_w0 <= loading_new_w ? wr_w : last_w; // W bank this X bank will read
                end else begin
                    n_full1 = 1'b1;
                    rd_w1 <= loading_new_w ? wr_w : last_w;
                end
                if (loading_new_w) begin
                    have_w <= 1'b1;
                    last_w <= wr_w;
                end
            end
            if (n_loaded && compute_finished) begin // release the bank being read before a waiting bank starts
                if (!n_rd)
                    n_full0 = 1'b0;
                else
                    n_full1 = 1'b0;
                n_loaded = 1'b0;
            end
            // A full bank starts at once, including one committed this cycle. Bank 0 wins when both are full.
            if (!n_loaded) begin
                if (n_full0) begin
                    n_loaded = 1'b1;
                    n_rd = 1'b0;
                    image_start <= 1'b1;
                end else if (n_full1) begin
                    n_loaded = 1'b1;
                    n_rd = 1'b1;
                    image_start <= 1'b1;
                end
            end
            x_full0 <= n_full0;
            x_full1 <= n_full1;
            inputs_loaded <= n_loaded;
            rd_x <= n_rd;
        end
    end

    // input_loaded holds TREADY low, but a header with TVALID is still consumed.
    // A new-weight header waits while both weight banks are still referenced.
    always_comb begin
        next_state = state;
        AXIS_TREADY = 1'b0;
        rst_addr = 1'b0;
        commit = 1'b0;
        case (state)
            input_loaded: begin
                if (AXIS_TVALID && (x_free0 || x_free1)) begin
                    if (new_W && (w_free0 || w_free1)) begin
                        rst_addr = 1'b1;
                        next_state = input_W;
                    end else if (!new_W && have_w) begin
                        rst_addr = 1'b1;
                        next_state = input_X;
                    end
                end
            end
            input_W: begin
                AXIS_TREADY = 1'b1;
                if (mem_addr == unsigned'((K * K) - 1) && AXIS_TVALID) begin
                    next_state = input_B;
                    rst_addr = 1'b1;
                end
            end
            input_B: begin
                AXIS_TREADY = 1'b1; // stay ready between W and X
                if (AXIS_TVALID) begin
                    next_state = input_X;
                    rst_addr = 1'b1;
                end
            end
            input_X: begin
                AXIS_TREADY = 1'b1;
                if (mem_addr == unsigned'((R * C) - 1) && AXIS_TVALID) begin
                    commit = 1'b1;
                    rst_addr = 1'b1;
                    next_state = input_loaded;
                end
            end
            default: AXIS_TREADY = 1'b0;
        endcase
    end
endmodule

// Synchronous write, combinational read of every stored pair in the window.
module mem_bank #(
    parameter WIDTH = 16,
    parameter SIZE  = 64,
    parameter NREAD = 1,
    localparam LOGSIZE = $clog2(SIZE)
) (
    input clk, wr_en,
    input [LOGSIZE-1:0] wr_addr,
    input signed [WIDTH-1:0] data_in,
    input [LOGSIZE-1:0] rd_addr [NREAD],
    output logic signed [WIDTH-1:0] rd_data [NREAD]
);
    logic signed [WIDTH-1:0] mem [SIZE];
    genvar g;

    always_ff @(posedge clk) begin
        if (wr_en)
            mem[wr_addr] <= data_in;
    end

    generate
        for (g = 0; g < NREAD; g = g + 1) begin : rd
            assign rd_data[g] = mem[rd_addr[g]];
        end
    endgenerate
endmodule

module counter #(
    parameter SIZE = 32
) (
    input clk, reset, inc_en,
    input [SIZE-1 : 0] prev_count,
    output logic [SIZE-1:0] new_count
);
    always_ff @(posedge clk) begin // same rising edge as the memory write
        if (reset) begin
            new_count <= 0;
        end
        else
            new_count <= prev_count + inc_en;
    end
endmodule
