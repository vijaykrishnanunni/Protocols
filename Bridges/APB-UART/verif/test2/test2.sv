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

    logic [31:0] rdata;
    logic [4:0]  tdata;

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
    always #5 CLK = ~CLK;

    initial begin
        RSTN    = 0;
        PADDR   = 0;
        PWDATA  = 0;
        PWRITE  = 0;
        PSEL    = 0;
        PENABLE = 0;
        rx_i    = 1;
        rdata   = 0;
        tdata   = 5'b11010;

        repeat (2) @(negedge CLK);
        RSTN = 1;

        @(negedge CLK);
        rx_i = 0;

        for (int i = 0; i < 5; i++) begin
            @(negedge CLK);
            rx_i = tdata[i];
        end

        @(negedge CLK);
        rx_i = 1;

        @(negedge CLK);
        PADDR = 12'h005;
        PSEL  = 1;

        repeat (16) begin
            @(negedge CLK);
            PENABLE = 1;

            @(posedge CLK);
            rdata = PRDATA;

            @(negedge CLK);
            PENABLE = 0;

            if (rdata[0] === 1'b1)
                break;
        end

        if (rdata[0] !== 1'b1)
            $fatal(1, "RX timeout");

        PADDR = 12'h000;

        @(negedge CLK);
        PENABLE = 1;

        @(posedge CLK);
        rdata = PRDATA;

        @(negedge CLK);
        PENABLE = 0;
        PSEL    = 0;

        if (rdata[4:0] === tdata)
            $display("Receiver passed: %b", rdata[4:0]);
        else
            $fatal(1, "Expected %b, received %b",
                   tdata, rdata[4:0]);

        $finish;
    end

endmodule
