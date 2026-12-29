`timescale 1ns/1ps

module apb_uart_tb;

    logic        CLK;
    logic        RSTN;
    logic [11:0] PADDR;
    logic [31:0] PWDATA;
    logic        PWRITE;
    logic        PSEL;
    logic        PENABLE;
    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;
    logic        rx_i;
    logic        tx_o;
    logic        event_o;

    localparam logic [4:0] D1 = 5'h1A;
    localparam logic [4:0] D2 = 5'h15;

    apb_uart_sv dut (
        .CLK     (CLK),
        .RSTN    (RSTN),
        .PADDR   (PADDR),
        .PWDATA  (PWDATA),
        .PWRITE  (PWRITE),
        .PSEL    (PSEL),
        .PENABLE (PENABLE),
        .PRDATA  (PRDATA),
        .PREADY  (PREADY),
        .PSLVERR (PSLVERR),
        .rx_i    (rx_i),
        .tx_o    (tx_o),
        .event_o (event_o)
    );

    initial CLK = 0;
    always #6 CLK = ~CLK;

    task automatic apb_write(
        input logic [11:0] addr,
        input logic [31:0] value
    );

        PADDR   = addr;
        PWDATA  = value;
        PWRITE  = 1;
        PSEL    = 1;
        PENABLE = 0;

        @(negedge CLK);
        PENABLE = 1;

        @(negedge CLK);
        PENABLE = 0;
        PSEL    = 0;
        PWRITE  = 0;

    endtask

    initial begin

        RSTN    = 0;
        PADDR   = 0;
        PWDATA  = 0;
        PWRITE  = 0;
        PSEL    = 0;
        PENABLE = 0;
        rx_i    = 1;

        @(negedge CLK);
        RSTN = 1;
        
        @(negedge CLK);

        // c3
        apb_write(12'h000, {27'b0, D1});

        // c5
        apb_write(12'h000, {27'b0, D2});

        // c7
        apb_write(12'h001, 32'h02);

        // c9
        apb_write(12'h002, 32'h04);

        // read INTERRUPT IIR
        @(negedge CLK);
        PADDR   = 12'h002;
        PSEL    = 1;
        PWRITE  = 0;
        PENABLE = 0;

        @(negedge CLK);
        PENABLE = 1;

        @(posedge CLK);

        assert (event_o === 1'b1)
            else $fatal(1, "Interrupt not generated");

        assert (PRDATA[3:0] === 4'b0100)
            else $fatal(1, "IIR verification failed");

        @(negedge CLK);
        PENABLE = 0;
        PADDR   = 12'h005;

        @(negedge CLK);
        PENABLE = 1;

        @(posedge CLK);

        assert (PRDATA[5] === 1'b1)
            else $fatal(1, "TX FIFO not empty");

        @(negedge CLK);
        PENABLE = 0;
        PSEL    = 0;

        $display("TX FIFO empty and IIR verification passed");

        $finish;

    end

endmodule
