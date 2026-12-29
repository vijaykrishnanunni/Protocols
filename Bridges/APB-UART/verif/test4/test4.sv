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

    localparam logic [7:0] D1 = 8'hFF;
    localparam logic [7:0] D2 = 8'b10101010;

    logic [3:0] ptr_before;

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

        apb_write(12'h003, 32'h83);  // C3-C4: LCR - Enable DLAB, select 8-bit data
        apb_write(12'h000, 32'h09);  // C5-C6: DLL - Set lower byte of baud divisor to 9
        apb_write(12'h001, 32'h00);  // C7-C8: DLM - Set upper byte of baud divisor to 0
        apb_write(12'h003, 32'h03);  // C9-C10: LCR - Disable DLAB, configure 8N1

        // C11-C42
        repeat (16) begin
            apb_write(12'h000, {24'b0, D1});
        end

        assert (dut.uart_tx_fifo_i.pointer_in === 4'd0)
            else $fatal(1, "Write pointer did not wrap");

        // C43-C44
        apb_write(12'h000, {24'b0, D1});

        ptr_before = dut.uart_tx_fifo_i.pointer_in;

        $display("Before extra write: count=%0d full=%b ptr=%0d",
                 dut.tx_elements,
                 dut.uart_tx_fifo_i.full,
                 ptr_before);

        assert (dut.uart_tx_fifo_i.full === 1'b1)
            else $fatal(1, "TX FIFO not full");

        assert (dut.tx_elements === 5'd16)
            else $fatal(1, "Incorrect FIFO occupancy");

        // C45-C46
        apb_write(12'h000, {24'b0, D2});

        $display("After extra write: count=%0d full=%b ptr=%0d",
                 dut.tx_elements,
                 dut.uart_tx_fifo_i.full,
                 dut.uart_tx_fifo_i.pointer_in);

        assert (dut.uart_tx_fifo_i.full === 1'b1)
            else $fatal(1, "Full flag changed");

        assert (dut.tx_elements === 5'd16)
            else $fatal(1, "FIFO occupancy changed");

        assert (dut.uart_tx_fifo_i.pointer_in === ptr_before)
            else $fatal(1, "Write pointer changed while full");

        for (int i = 0; i < 16; i++) begin
            assert (dut.uart_tx_fifo_i.buffer[i] === D1)
                else $fatal(1, "FIFO entry %0d overwritten", i);
        end

        $display("TX FIFO overflow verification passed");

        $finish;

    end

endmodule
