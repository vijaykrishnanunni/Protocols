
module apb4_slave (

    // Clock and reset
    input logic PCLK,
    input logic PRESETn,

    // Master signals
    input logic [31:0] PADDR,
    input logic        PSEL,
    input logic        PENABLE,
    input logic        PWRITE,
    input logic [31:0] PWDATA,
    input logic [3:0]  PSTRB,
    input logic [2:0]  PPROT,

    // Slave response signals
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR

);


// 1. Internal registers


logic [31:0] regs [0:3];

logic valid_addr;
logic access_allowed;


// 2. Ready signal


assign PREADY = 1'b1;


// 3. Address validation


assign valid_addr = (PADDR == 32'h00) ||
                    (PADDR == 32'h04) ||
                    (PADDR == 32'h08) ||
                    (PADDR == 32'h0C);


// 4. Protection checking


always_comb begin

    access_allowed = 1'b1;

    // Register 3 is protected
    if (PADDR == 32'h0C) begin

        if (PPROT != 3'b001)
            access_allowed = 1'b0;

    end

end


// 5. Error generation


assign PSLVERR = PSEL && PENABLE && PREADY &&
                 (!valid_addr || !access_allowed);


// 6. Write operation


always_ff @(posedge PCLK or negedge PRESETn) begin

    if (!PRESETn) begin

        regs[0] <= 32'b0;
        regs[1] <= 32'b0;
        regs[2] <= 32'b0;
        regs[3] <= 32'b0;

    end

    else if (PSEL && PENABLE && PREADY &&
             PWRITE && !PSLVERR) begin

        if (PSTRB[0])
            regs[PADDR[3:2]][7:0]
                <= PWDATA[7:0];

        if (PSTRB[1])
            regs[PADDR[3:2]][15:8]
                <= PWDATA[15:8];

        if (PSTRB[2])
            regs[PADDR[3:2]][23:16]
                <= PWDATA[23:16];

        if (PSTRB[3])
            regs[PADDR[3:2]][31:24]
                <= PWDATA[31:24];

    end

end


// 7. Read operation


always_comb begin

    PRDATA = 32'b0;

    if (PSEL && PENABLE && !PWRITE &&
        valid_addr && access_allowed) begin

        PRDATA = regs[PADDR[3:2]];

    end

end

endmodule
