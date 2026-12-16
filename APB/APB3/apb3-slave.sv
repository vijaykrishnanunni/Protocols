module apb_slave (

    // Clock and reset
    input  logic        PCLK,
    input  logic        PRESETn,

    // Master signals
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic        PWRITE,
    input  logic        PSEL,
    input  logic        PENABLE,

    // Slave response signals
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR
);


// 1. Internal registers


logic [31:0] reg0;
logic [31:0] reg1;
logic [31:0] reg2;
logic [31:0] reg3;

logic valid_addr;


// 2. Ready signal

assign PREADY = 1'b1;


// 3. Address validation


assign valid_addr = (PADDR == 32'h00) ||
                    (PADDR == 32'h04) ||
                    (PADDR == 32'h08) ||
                    (PADDR == 32'h0C);


// 4. Write operation


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        reg0 <= 32'b0;
        reg1 <= 32'b0;
        reg2 <= 32'b0;
        reg3 <= 32'b0;

    end

    else if (PSEL && PENABLE && PWRITE && PREADY) begin

        case (PADDR)

            32'h00: reg0 <= PWDATA;
            32'h04: reg1 <= PWDATA;
            32'h08: reg2 <= PWDATA;
            32'h0C: reg3 <= PWDATA;

            default: begin
                // Invalid address: no write
            end

        endcase

    end

end


// 5. Read operation


always_comb begin

    PRDATA = 32'b0;

    if (PSEL && !PWRITE) begin

        case (PADDR)

            32'h00: PRDATA = reg0;
            32'h04: PRDATA = reg1;
            32'h08: PRDATA = reg2;
            32'h0C: PRDATA = reg3;

            default: PRDATA = 32'b0;

        endcase

    end

end


// 6. Error handling


assign PSLVERR = PSEL && PENABLE &&
                 PREADY && !valid_addr;

endmodule
