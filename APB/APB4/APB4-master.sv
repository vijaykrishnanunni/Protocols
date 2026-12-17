
module apb4_master (

    input logic PCLK,
    input logic PRESETn,

    // Command interface
    input logic        start,
    input logic [31:0] addr,
    input logic [31:0] wr_data,
    input logic        wr_en,
    input logic [3:0]  strb,
    input logic [2:0]  prot,

    // Response interface
    output logic [31:0] rd_data,
    output logic        done,
    output logic        error,

    // APB4 outputs
    output logic [31:0] PADDR,
    output logic        PSEL,
    output logic        PENABLE,
    output logic        PWRITE,
    output logic [31:0] PWDATA,
    output logic [3:0]  PSTRB,
    output logic [2:0]  PPROT,

    // APB4 inputs
    input logic [31:0] PRDATA,
    input logic        PREADY,
    input logic        PSLVERR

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
            else
                nstate = IDLE;
        end

        SETUP: begin
            nstate = ACCESS;
        end

        ACCESS: begin
            if (PREADY)
                nstate = IDLE;
            else
                nstate = ACCESS;
        end

        default: nstate = IDLE;

    endcase

end


// 4. Output logic

always_comb begin

    PSEL    = 0;
    PENABLE = 0;

    case (state) 

        IDLE: begin
            PSEL    = 0;
            PENABLE = 0;
        end

        SETUP: begin
            PSEL    = 1;
            PENABLE = 0;
        end

        ACCESS: begin
            PSEL    = 1;
            PENABLE = 1;
        end

        default: begin
            PSEL    = 0;
            PENABLE = 0;
        end

    endcase

end

//--------------------------------------
// 5. Store incoming command
//--------------------------------------

always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        PADDR  <= 0;
        PWRITE <= 0;
        PWDATA <= 0;
        PSTRB  <= 0;
        PPROT  <= 0;

    end

    else if (state == IDLE && start) begin

        PADDR  <= addr;
        PWRITE <= wr_en;
        PWDATA <= wr_data;

        // APB4 additional signals

        if (wr_en)
            PSTRB <= strb;
        else
            PSTRB <= 4'b0000;

        PPROT <= prot;

    end

end

//--------------------------------------
// 6. Receive slave response
//--------------------------------------

always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        rd_data <= 0;
        done    <= 0;
        error   <= 0;

    end

    else begin

        done <= 0;

        if (state == ACCESS && PREADY) begin

            if (!PWRITE && !PSLVERR)
                rd_data <= PRDATA;

            error <= PSLVERR;
            done  <= 1;

        end

    end

end

endmodule
