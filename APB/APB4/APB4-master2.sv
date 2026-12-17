
//multi slave
module apb4_master (

    input logic PCLK,
    input logic PRESETn,

    // Custom command interface
    input logic        start,
    input logic [31:0] addr,
    input logic [31:0] wr_data,
    input logic        wr_en,
    input logic [3:0]  strb,
    input logic [2:0]  prot,

    // Custom response interface
    output logic [31:0] rd_data,
    output logic        done,
    output logic        error,
    output logic        busy,

    // Common APB4 signals
    output logic [31:0] PADDR,
    output logic        PENABLE,
    output logic        PWRITE,
    output logic [31:0] PWDATA,
    output logic [3:0]  PSTRB,
    output logic [2:0]  PPROT,

    // Individual slave selection
    output logic [3:0] PSEL,

    // Responses from four slaves
    input logic [3:0][31:0] PRDATA,
    input logic [3:0]       PREADY,
    input logic [3:0]       PSLVERR

);

//----------------------------------------
// 1. State declaration
//----------------------------------------

typedef enum logic [1:0] {
    IDLE,
    SETUP,
    ACCESS
} staten;

staten state, nstate;

// Selected slave response
logic [31:0] selected_prdata;
logic        selected_pready;
logic        selected_pslverr;

logic valid_addr;

// Valid global address: 0x0000 - 0x3FFF
assign valid_addr = (addr[31:14] == 18'b0);

assign busy = (state != IDLE);

//----------------------------------------
// 2. State register
//----------------------------------------

always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn)
        state <= IDLE;
    else
        state <= nstate;

end

//----------------------------------------
// 3. Next-state logic
//----------------------------------------

always_comb begin

    nstate = state;

    case (state)

        IDLE: begin

            if (start && valid_addr)
                nstate = SETUP;
            else
                nstate = IDLE;

        end

        SETUP: begin

            nstate = ACCESS;

        end

        ACCESS: begin

            if (selected_pready)
                nstate = IDLE;
            else
                nstate = ACCESS;

        end

        default: nstate = IDLE;

    endcase

end


// 4. Address decoder and control logic


always_comb begin

    PSEL    = 4'b0000;
    PENABLE = 1'b0;

    case (state)

        IDLE: begin

            PSEL    = 4'b0000;
            PENABLE = 1'b0;

        end

        SETUP, ACCESS: begin

            case (PADDR[31:12])

                20'h00000: PSEL = 4'b0001;
                20'h00001: PSEL = 4'b0010;
                20'h00002: PSEL = 4'b0100;
                20'h00003: PSEL = 4'b1000;

                default: PSEL = 4'b0000;

            endcase

            if (state == ACCESS)
                PENABLE = 1'b1;

        end

        default: begin

            PSEL    = 4'b0000;
            PENABLE = 1'b0;

        end

    endcase

end


// 5. Store incoming command


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        PADDR  <= 0;
        PWRITE <= 0;
        PWDATA <= 0;
        PSTRB  <= 0;
        PPROT  <= 0;

    end

    else if (state == IDLE && start && valid_addr) begin

        PADDR  <= addr;
        PWRITE <= wr_en;
        PWDATA <= wr_data;

        if (wr_en)
            PSTRB <= strb;
        else
            PSTRB <= 4'b0000;

        PPROT <= prot;

    end

end

// 6. Slave response multiplexer

always_comb begin

    selected_prdata  = 32'b0;
    selected_pready  = 1'b0;
    selected_pslverr = 1'b0;

    case (PSEL)

        4'b0001: begin

            selected_prdata  = PRDATA[0];
            selected_pready  = PREADY[0];
            selected_pslverr = PSLVERR[0];

        end

        4'b0010: begin

            selected_prdata  = PRDATA[1];
            selected_pready  = PREADY[1];
            selected_pslverr = PSLVERR[1];

        end

        4'b0100: begin

            selected_prdata  = PRDATA[2];
            selected_pready  = PREADY[2];
            selected_pslverr = PSLVERR[2];

        end

        4'b1000: begin

            selected_prdata  = PRDATA[3];
            selected_pready  = PREADY[3];
            selected_pslverr = PSLVERR[3];

        end

        default: begin

            selected_prdata  = 32'b0;
            selected_pready  = 1'b0;
            selected_pslverr = 1'b0;

        end

    endcase

end


// 7. Capture response


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        rd_data <= 0;
        done    <= 0;
        error   <= 0;

    end

    else begin

        done <= 0;

        // Reject unmapped address
        if (state == IDLE && start && !valid_addr) begin

            error <= 1'b1;
            done  <= 1'b1;

        end

        // Normal APB transaction completion
        else if (state == ACCESS && selected_pready) begin

            if (!PWRITE && !selected_pslverr)
                rd_data <= selected_prdata;

            error <= selected_pslverr;
            done  <= 1'b1;

        end

    end

end

endmodule
