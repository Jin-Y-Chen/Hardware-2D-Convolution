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
    localparam P = K * K
) (
    input clk, reset,
    input [WIDTH-1:0] AXIS_TDATA,
    input AXIS_TVALID,
    input [S_BITS+7:0] AXIS_TUSER,
    output logic AXIS_TREADY,

    input [X_ADDR_BITS-1:0] x_addr [P],
    output logic signed [WIDTH-1:0] x_data [P],
    output logic signed [WIDTH-1:0] w_data [P],

    output logic [S_BITS-1:0] S,
    output logic signed [WIDTH-1:0] B,
    output logic [6:0] Q,

    output logic image_go,
    output logic image_start,
    input memory_fetched
);
    enum logic [1:0] { cfg, load_w, load_b, load_x } state, next_state;

    logic new_w_bit, loading_new_w, have_w, commit, rst_addr;
    logic computing, rd_x, wr_x, wr_w;
    logic x_full0, x_full1;
    logic w_sel0, w_sel1;
    logic last_w;
    logic x_free0, x_free1, w_free0, w_free1, can_take;
    logic [SIZE-1:0] addr;
    logic [S_BITS-1:0] S0, S1;
    logic signed [WIDTH-1:0] B0, B1;
    logic [6:0] Q0, Q1;
    logic w_bank;

    logic [W_ADDR_BITS-1:0] w_addr [P];
    logic signed [WIDTH-1:0] x0_rd [P], x1_rd [P];
    logic signed [WIDTH-1:0] w0_rd [P], w1_rd [P];

    assign new_w_bit = AXIS_TUSER[0];
    // A full bank, or the one being computed, is not free to overwrite.
    assign x_free0 = !x_full0;
    assign x_free1 = !x_full1;
    // A weight bank is busy while a full image still points at it.
    assign w_free0 = !((x_full0 && !w_sel0) || (x_full1 && !w_sel1));
    assign w_free1 = !((x_full0 && w_sel0) || (x_full1 && w_sel1));

    mem_bank #(.WIDTH(WIDTH), .SIZE(K*K), .NREAD(P)) W0 (
        .clk(clk), .wr_en(AXIS_TVALID && AXIS_TREADY && state == load_w && !wr_w),
        .wr_addr(addr[W_ADDR_BITS-1:0]), .data_in(signed'(AXIS_TDATA)),
        .rd_addr(w_addr), .rd_data(w0_rd)
    );
    mem_bank #(.WIDTH(WIDTH), .SIZE(K*K), .NREAD(P)) W1 (
        .clk(clk), .wr_en(AXIS_TVALID && AXIS_TREADY && state == load_w && wr_w),
        .wr_addr(addr[W_ADDR_BITS-1:0]), .data_in(signed'(AXIS_TDATA)),
        .rd_addr(w_addr), .rd_data(w1_rd)
    );
    mem_bank #(.WIDTH(WIDTH), .SIZE(R*C), .NREAD(P)) X0 (
        .clk(clk), .wr_en(AXIS_TVALID && AXIS_TREADY && state == load_x && !wr_x),
        .wr_addr(addr[X_ADDR_BITS-1:0]), .data_in(signed'(AXIS_TDATA)),
        .rd_addr(x_addr), .rd_data(x0_rd)
    );
    mem_bank #(.WIDTH(WIDTH), .SIZE(R*C), .NREAD(P)) X1 (
        .clk(clk), .wr_en(AXIS_TVALID && AXIS_TREADY && state == load_x && wr_x),
        .wr_addr(addr[X_ADDR_BITS-1:0]), .data_in(signed'(AXIS_TDATA)),
        .rd_addr(x_addr), .rd_data(x1_rd)
    );

    genvar gi;
    generate
        for (gi = 0; gi < P; gi = gi + 1) begin : tap_read
            assign w_addr[gi] = W_ADDR_BITS'(gi);
            assign x_data[gi] = rd_x ? x1_rd[gi] : x0_rd[gi];
            assign w_data[gi] = w_bank ? w1_rd[gi] : w0_rd[gi];
        end
    endgenerate

    assign w_bank = rd_x ? w_sel1 : w_sel0;
    assign S = w_bank ? S1 : S0;
    assign B = w_bank ? B1 : B0;
    assign Q = w_bank ? Q1 : Q0;
    assign image_go = computing;

    always_ff @(posedge clk) begin
        if (reset || rst_addr)
            addr <= '0;
        else if (AXIS_TVALID && AXIS_TREADY && (state == load_w || state == load_x))
            addr <= addr + 1'b1;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            state <= cfg;
            wr_x <= 1'b0;
            wr_w <= 1'b0;
            loading_new_w <= 1'b0;
        end else begin
            state <= next_state;
            // Lock the free banks as the header is accepted.
            if (state == cfg && next_state != cfg) begin
                wr_x <= x_free0 ? 1'b0 : 1'b1;
                wr_w <= w_free0 ? 1'b0 : 1'b1;
                loading_new_w <= new_w_bit;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            x_full0 <= 1'b0;
            x_full1 <= 1'b0;
            w_sel0 <= 1'b0;
            w_sel1 <= 1'b0;
            have_w <= 1'b0;
            computing <= 1'b0;
            rd_x <= 1'b0;
            image_start <= 1'b0;
            last_w <= 1'b0;
        end else begin
            logic n_full0, n_full1, n_comp, n_rd;
            image_start <= 1'b0;
            n_full0 = x_full0;
            n_full1 = x_full1;
            n_comp = computing;
            n_rd = rd_x;

            if (state == cfg && next_state == load_w) begin
                if (w_free0) begin
                    S0 <= AXIS_TUSER[S_BITS:1];
                    Q0 <= AXIS_TUSER[S_BITS+7:S_BITS+1];
                end else begin
                    S1 <= AXIS_TUSER[S_BITS:1];
                    Q1 <= AXIS_TUSER[S_BITS+7:S_BITS+1];
                end
            end
            if (state == load_b && AXIS_TVALID && AXIS_TREADY) begin
                if (!wr_w)
                    B0 <= signed'(AXIS_TDATA);
                else
                    B1 <= signed'(AXIS_TDATA);
            end
            if (commit) begin
                if (!wr_x) begin
                    n_full0 = 1'b1;
                    w_sel0 <= loading_new_w ? wr_w : last_w;
                end else begin
                    n_full1 = 1'b1;
                    w_sel1 <= loading_new_w ? wr_w : last_w;
                end
                if (loading_new_w) begin
                    have_w <= 1'b1;
                    last_w <= wr_w;
                end
            end
            if (n_comp && memory_fetched) begin
                if (!n_rd)
                    n_full0 = 1'b0;
                else
                    n_full1 = 1'b0;
                n_comp = 1'b0;
            end
            // A full bank starts at once, including one committed this cycle.
            if (!n_comp) begin
                if (n_full0) begin
                    n_comp = 1'b1;
                    n_rd = 1'b0;
                    image_start <= 1'b1;
                end else if (n_full1) begin
                    n_comp = 1'b1;
                    n_rd = 1'b1;
                    image_start <= 1'b1;
                end
            end
            x_full0 <= n_full0;
            x_full1 <= n_full1;
            computing <= n_comp;
            rd_x <= n_rd;
        end
    end

    // cfg holds TREADY low for the header. Every load state is ready, even
    // while the other bank is being convolved. Both banks full is the only wait.
    always_comb begin
        next_state = state;
        AXIS_TREADY = 1'b0;
        rst_addr = 1'b0;
        commit = 1'b0;
        case (state)
            cfg: begin
                // Header cycle: TREADY stays low. Take it only when a buffer can hold it.
                if (AXIS_TVALID && (x_free0 || x_free1)) begin
                    if (new_w_bit && (w_free0 || w_free1)) begin
                        rst_addr = 1'b1;
                        next_state = load_w;
                    end else if (!new_w_bit && have_w) begin
                        rst_addr = 1'b1;
                        next_state = load_x;
                    end
                end
            end
            load_w: begin
                AXIS_TREADY = 1'b1;
                if (AXIS_TVALID && addr == unsigned'((K*K)-1)) begin
                    next_state = load_b;
                    rst_addr = 1'b1;
                end
            end
            load_b: begin
                AXIS_TREADY = 1'b1;
                if (AXIS_TVALID) begin
                    next_state = load_x;
                    rst_addr = 1'b1;
                end
            end
            load_x: begin
                AXIS_TREADY = 1'b1;
                if (AXIS_TVALID && addr == unsigned'((R*C)-1)) begin
                    commit = 1'b1;
                    rst_addr = 1'b1;
                    next_state = cfg;
                end
            end
            default: AXIS_TREADY = 1'b0;
        endcase
    end
endmodule

// Synchronous write, combinational read of every tap in the window.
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
