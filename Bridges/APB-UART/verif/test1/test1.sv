// Send data via PWDATA port and obtain at tx_o and compare 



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

    logic [7:0] expected;
    logic start1;
    logic start2;
    logic stop;
    logic [7:0] tdata;

    // DUT Instantiation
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

        // clk 0
        RSTN     = 0;
        PADDR    = 12'b0;
        PWDATA   = 32'b0;
        PWRITE   = 0;
        PSEL     = 0;
        PENABLE  = 0;
        rx_i     = 1;
        expected = 0;

        repeat (2) @(negedge CLK);
        RSTN = 1;

        // clk 1
        @(negedge CLK);
        PADDR   = 12'h003;
        PWDATA  = 32'h03;
        PSEL    = 1'b1;
        PWRITE  = 1'b1;

        // clk 2
        @(negedge CLK);
        PENABLE = 1;

        // clk 3
        @(negedge CLK);
        PADDR   = 12'h000;
        PWDATA  = 32'hFF;
        PENABLE = 0;

        // clk 4
        @(negedge CLK);
        PENABLE  = 1;
        expected = PWDATA[7:0];

        // clk 5
        @(negedge CLK);
        PADDR   = 12'h000;
        PWDATA  = 32'h00000000;
        PSEL    = 1'b0;
        PWRITE  = 1'b0;
        PENABLE = 1'b0;

        @(negedge CLK);
        start1 = tx_o;

        @(negedge CLK);
        start2 = tx_o;

        for (int i = 0; i < 8; i = i + 1) begin
            @(negedge CLK);
            tdata[i] = tx_o;
        end

        @(negedge CLK);
        stop = tx_o;

        if (tdata === expected) begin
            $display("data passed");
        end
        else begin
            $error("data failed");
        end

        if ({start1, start2} === 2'b00) begin
            $display("start bit passed");
        end
        else begin
            $error("start bit failed");
        end

        if (stop === 1'b1) begin
            $display("stop passed");
        end
        else begin
            $error("stop failed");
        end

        $finish;

    end

endmodule
