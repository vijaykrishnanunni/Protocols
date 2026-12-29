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
  //  logic        rx_i;
//    logic        tx_o;
    logic [7:0] status, received;

    logic        event_o;

    localparam logic [7:0] D1 = 8'hBA;
    localparam logic [4:0] D2 = 5'h15;
wire tx_o;
wire rx_i;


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


	assign rx_i = tx_o;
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




  task automatic apb_read(
        input logic [11:0] addr,
        output logic [7:0] value
    );
        PADDR   = addr;
        PWRITE  = 0;
        PSEL    = 1;
        PENABLE = 0;

        @(negedge CLK);
        PENABLE = 1;

        @(posedge CLK);
        value = PRDATA[7:0];

        @(negedge CLK);
        PENABLE = 0;
        PSEL    = 0;
    endtask

    initial begin

        RSTN    = 0;
        PADDR   = 0;
        PWDATA  = 0;
        PWRITE  = 0;
        PSEL    = 0;
        PENABLE = 0;
    //    rx_i    = 1;

        @(negedge CLK);
        RSTN = 1;
        
        @(negedge CLK);

        // conf baud 
        apb_write(12'h003, 32'h83);
 	 apb_write(12'h000, 32'h09);
        apb_write(12'h001, 32'h00);
        apb_write(12'h003, 32'h03);

        apb_write(12'h000, {24'b0, D1});
 	

        repeat (64) begin

    
		// LSR read
		apb_read(12'h005, status);

            if (status[0] && status[6])
                break;
        end

 if ({status[6], status[0]} !== 2'b11)
            $fatal(1, "Loopback failed: LSR=%02h", status);


    	//read rx 
            apb_read(12'h000, received);

        assert (received === D1)
            else $fatal(1, "Mismatch: TX=%02h RX=%02h",
                        D1, received);

        $display("Loopback passed: TX=%02h RX=%02h",
                 D1, received);



















        $finish;

    end

endmodule
