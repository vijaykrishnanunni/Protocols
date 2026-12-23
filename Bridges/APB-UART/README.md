## 5. Register Description

| Register | Full Form                         | Address | Access | DLAB | Reset Value   | Register Use |
|----------|-----------------------------------|---------|--------|------|---------------|--------------|
| RBR | Receiver Buffer Register          | 12'h000 | RO | 0 | FIFO data     | Read received data from RX FIFO through PRDATA[7:0] |
| THR | Transmitter Holding Register      | 12'h000 | WO | 0 | FIFO empty    | Write PWDATA[7:0] into TX FIFO for serial transmission |
| DLL | Divisor Latch Low                 | 12'h000 | RW | 1 | 8'h00         | Configure lower 8 bits of baud rate divisor [7:0] |
| IER | Interrupt Enable Register         | 12'h001 | RW | 0 | 8'h00         | Enable or disable UART interrupt sources |
| DLM | Divisor Latch High                | 12'h001 | RW | 1 | 8'h00         | Configure upper 8 bits of baud rate divisor [15:8] |
| IIR | Interrupt Identification Register | 12'h002 | RO | X | Dynamic       | Identify the source of a pending interrupt |
| FCR | FIFO Control Register             | 12'h002 | WO | X | Controls=0    | Clear TX/RX FIFOs and configure FIFO trigger level |
| LCR | Line Control Register             | 12'h003 | RW | X | 8'h00         | Configure data length, parity, stop bits and DLAB |
| MCR | Modem Control Register            | 12'h004 | —  | X | Unimplemented | Modem control functionality unavailable in this RTL |
| LSR | Line Status Register              | 12'h005 | RO | X | 8'h60         | Check RX data availability, TX FIFO empty, transmission completion and parity errors |
| MSR | Modem Status Register             | 12'h006 | —  | X | Unimplemented | Modem status functionality unavailable in this RTL |
| SCR | Scratch Register                  | 12'h007 | —  | X | Unimplemented | Temporary software storage unavailable in this RTL |

### Access Types

- RO = Read Only (PWRITE = 0)
- WO = Write Only (PWRITE = 1)
- RW = Read/Write (PWRITE = 0 or 1)
- X = Don't care
- Unimplemented = Reads return zero and writes are ignored

### DLAB (Divisor Latch Access Bit)

- DLAB is bit 7 of the Line Control Register (LCR[7]).
- DLAB = 0 → Access THR, RBR and IER.
- DLAB = 1 → Access DLL and DLM.
- Default DLAB value = 0.
- Default baud divisor = 16'h0000.
- Baud divisor = {DLM, DLL}.

### Register Selection Based on Requirement

| Requirement                       | Register | PADDR   | PWRITE | DLAB | Data / Condition |
|-----------------------------------|----------|---------|--------|------|------------------|
| Transmit data                     | THR      | 12'h000 | 1      | 0    | PWDATA[7:0] |
| Receive data                      | RBR      | 12'h000 | 0      | 0    | PRDATA[7:0] |
| Enable divisor access (8-bit)     | LCR      | 12'h003 | 1      | X    | PWDATA = 32'h83 |
| Disable divisor access (8N1)      | LCR      | 12'h003 | 1      | X    | PWDATA = 32'h03 |
| Set baud divisor lower byte       | DLL      | 12'h000 | 1      | 1    | PWDATA[7:0] |
| Set baud divisor upper byte       | DLM      | 12'h001 | 1      | 1    | PWDATA[7:0] |
| Configure interrupt enables       | IER      | 12'h001 | 1      | 0    | PWDATA[2:0] |
| Disable all interrupts            | IER      | 12'h001 | 1      | 0    | PWDATA = 32'h00 |
| Identify interrupt source         | IIR      | 12'h002 | 0      | X    | PRDATA[3:0] |
| Clear RX FIFO                     | FCR      | 12'h002 | 1      | X    | PWDATA = 32'h02 |
| Clear TX FIFO                     | FCR      | 12'h002 | 1      | X    | PWDATA = 32'h04 |
| Clear both FIFOs                  | FCR      | 12'h002 | 1      | X    | PWDATA = 32'h06 |
| Configure FIFO trigger level      | FCR      | 12'h002 | 1      | X    | PWDATA[7:6] |
| Configure data length             | LCR      | 12'h003 | 1      | X    | PWDATA[1:0] |
| Configure TX stop bits            | LCR      | 12'h003 | 1      | X    | PWDATA[2] |
| Configure parity enable           | LCR      | 12'h003 | 1      | X    | PWDATA[3] |
| Check RX data availability        | LSR      | 12'h005 | 0      | X    | PRDATA[0] == 1 |
| Check parity error                | LSR      | 12'h005 | 0      | X    | PRDATA[2] == 1 |
| Check TX FIFO empty               | LSR      | 12'h005 | 0      | X    | PRDATA[5] == 1 |
| Check transmission completion     | LSR      | 12'h005 | 0      | X    | PRDATA[6] == 1 |
