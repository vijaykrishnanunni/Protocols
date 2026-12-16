module apb_master (

    // Clock and reset
    input  logic        PCLK,
    input  logic        PRESETn,

    // CPU-side interface
    input  logic        start,
    input  logic        write,
    input  logic [31:0] addr,
    input  logic [31:0] wdata,

    output logic [31:0] rdata,
    output logic        busy,
    output logic        done,
    output logic        error,

    // APB master outputs
    output logic [31:0] PADDR,
    output logic [31:0] PWDATA,
    output logic        PWRITE,
    output logic        PSEL,
    output logic        PENABLE,

    // APB slave responses
    input  logic [31:0] PRDATA,
    input  logic        PREADY,
    input  logic        PSLVERR
);


// 1. State declaration


typedef enum logic [1:0] {
    IDLE,
    SETUP,
    ACCESS
} staten;

staten state, nstate;


// 2. State register


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn)
        state <= IDLE;
    else
        state <= nstate;

end


// 3. Next-state logic


always_comb begin

    nstate = state;

    case (state)

        IDLE: begin
            if (start)
                nstate = SETUP;
        end

        SETUP: begin
            nstate = ACCESS;
        end

        ACCESS: begin
            if (PREADY)
                nstate = IDLE;
        end

        default: nstate = IDLE;

    endcase

end


// 4. APB control signal generation


always_comb begin

    PSEL    = 0;
    PENABLE = 0;
    busy    = 0;

    case (state)

        IDLE: begin
            PSEL    = 0;
            PENABLE = 0;
            busy    = 0;
        end

        SETUP: begin
            PSEL    = 1;
            PENABLE = 0;
            busy    = 1;
        end

        ACCESS: begin
            PSEL    = 1;
            PENABLE = 1;
            busy    = 1;
        end

        default: begin
            PSEL    = 0;
            PENABLE = 0;
            busy    = 0;
        end

    endcase

end


// 5. Address and write data registers


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        PADDR  <= 32'b0;
        PWDATA <= 32'b0;
        PWRITE <= 1'b0;

    end

    else if (state == IDLE && start) begin

        PADDR  <= addr;
        PWDATA <= wdata;
        PWRITE <= write;

    end

end

// 6. Read data and response handling


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        rdata <= 32'b0;
        done  <= 1'b0;
        error <= 1'b0;

    end

    else begin

        done  <= 1'b0;
        error <= 1'b0;

        if (state == ACCESS && PREADY) begin

            done  <= 1'b1;
            error <= PSLVERR;

            if (!PWRITE && !PSLVERR)
                rdata <= PRDATA;

        end

    end

end

endmodule
