# APB UART Interface and Register Map

## 1. Design Specifications

| Parameter           | Value                       |
|---------------------|-----------------------------|
| Module Name         | apb_uart_sv                 |
| APB Address Width   | 12 bits                     |
| APB Data Width      | 32 bits                     |
| UART Register Width | 8 bits                      |
| TX FIFO Depth       | 16 entries                  |
| RX FIFO Depth       | 16 entries                  |
| TX FIFO Width       | 8 bits                      |
| RX FIFO Width       | 9 bits (8 data + 1 error)   |
| Baud Rate Divisor   | 16 bits                     |
| Clock Edge          | Positive edge               |
| Reset Type          | Asynchronous active low     |
| Communication       | Full duplex                 |

## 2. DUT Input Signals

| Signal  | Width   | Direction | Description                       |
|---------|---------|-----------|-----------------------------------|
| CLK     | 1 bit   | Input     | System clock                      |
| RSTN    | 1 bit   | Input     | Active-low reset                  |
| PADDR   | 12 bits | Input     | APB register address              |
| PWDATA  | 32 bits | Input     | APB write data                    |
| PWRITE  | 1 bit   | Input     | Read/write selection              |
| PSEL    | 1 bit   | Input     | APB slave selection               |
| PENABLE | 1 bit   | Input     | APB access phase enable           |
| rx_i    | 1 bit   | Input     | UART serial receive data          |

## 3. DUT Output Signals

| Signal  | Width   | Direction | Description                       |
|---------|---------|-----------|-----------------------------------|
| PRDATA  | 32 bits | Output    | APB read data                     |
| PREADY  | 1 bit   | Output    | Transfer completion indication    |
| PSLVERR | 1 bit   | Output    | APB slave error indication        |
| tx_o    | 1 bit   | Output    | UART serial transmit data         |
| event_o | 1 bit   | Output    | UART interrupt output             |

## 4. Complete Register Address Map

| PADDR   | Binary Address | Read (DLAB=0) | Write (DLAB=0) | Read (DLAB=1) | Write (DLAB=1) |
|---------|----------------|---------------|----------------|---------------|----------------|
| 12'h000 | 000000000000   | RBR           | THR            | DLL           | DLL            |
| 12'h001 | 000000000001   | IER           | IER            | DLM           | DLM            |
| 12'h002 | 000000000010   | IIR           | FCR            | IIR           | FCR            |
| 12'h003 | 000000000011   | LCR           | LCR            | LCR           | LCR            |
| 12'h004 | 000000000100   | Zero          | Ignored        | Zero          | Ignored        |
| 12'h005 | 000000000101   | LSR           | Ignored        | LSR           | Ignored        |
| 12'h006 | 000000000110   | Zero          | Ignored        | Zero          | Ignored        |
| 12'h007 | 000000000111   | Zero          | Ignored        | Zero          | Ignored        |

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
## 6. APB Control Signals

| PSEL | PENABLE | PWRITE | Operation          |
|------|---------|--------|--------------------|
| 0    | 0       | X      | Idle               |
| 1    | 0       | 1      | Write setup phase  |
| 1    | 1       | 1      | Write access phase |
| 1    | 0       | 0      | Read setup phase   |
| 1    | 1       | 0      | Read access phase  |

| Signal  | Value | Description              |
|---------|-------|--------------------------|
| PREADY  | 1     | Always ready             |
| PSLVERR | 0     | No APB error reporting   |
| RSTN    | 0     | Reset asserted           |
| RSTN    | 1     | Normal operation         |

## 7. PWDATA and PRDATA

| Signal       | Width   | Purpose                    |
|--------------|---------|----------------------------|
| PWDATA[31:0] | 32 bits | Complete APB write bus     |
| PWDATA[7:0]  | 8 bits  | UART register write data   |
| PWDATA[31:8] | 24 bits | Ignored                    |
| PRDATA[31:0] | 32 bits | Complete APB read bus      |
| PRDATA[7:0]  | 8 bits  | UART register read data    |
| PRDATA[31:8] | 24 bits | Zero padded                |

## 8. Line Control Register (LCR)

Address = 12'h003
Access = Read/Write
Reset = 8'h00

| Bit   | Field          | Description                  |
|-------|----------------|------------------------------|
| [1:0] | Word Length    | Number of data bits          |
| [2]   | Stop Bits      | TX stop bit configuration    |
| [3]   | Parity Enable  | Enable parity                |
| [6:4] | Unused         | No connected function        |
| [7]   | DLAB           | Divisor latch access enable  |

### Word Length Configuration

| LCR[1:0] | Data Bits |
|----------|-----------|
| 2'b00    | 5 bits    |
| 2'b01    | 6 bits    |
| 2'b10    | 7 bits    |
| 2'b11    | 8 bits    |

### Common LCR Configurations

| PWDATA       | Configuration                      |
|--------------|------------------------------------|
| 32'h00000000 | 5 data bits, no parity, 1 stop bit |
| 32'h00000001 | 6 data bits, no parity, 1 stop bit |
| 32'h00000002 | 7 data bits, no parity, 1 stop bit |
| 32'h00000003 | 8 data bits, no parity, 1 stop bit |
| 32'h00000007 | 8 data bits, no parity, 2 stop bits|
| 32'h0000000B | 8 data bits, parity enabled        |
| 32'h00000080 | Enable divisor latch access        |
| 32'h00000083 | Enable DLAB with 8-bit word length |

## 9. Line Status Register (LSR)

Address = 12'h005
Access = Read Only
Reset = 8'h60

| Bit | Name | Value = 0                  | Value = 1                   |
|-----|------|----------------------------|-----------------------------|
| 0   | DR   | No received data           | RX data available           |
| 1   | —    | Unused                     | Unused                      |
| 2   | PE   | No parity error            | Parity error                |
| 3   | —    | Unused                     | Unused                      |
| 4   | —    | Unused                     | Unused                      |
| 5   | THRE | TX FIFO contains data      | TX FIFO empty               |
| 6   | TEMT | Transmission pending       | TX FIFO empty and TX ready  |
| 7   | —    | Unused                     | Unused                      |

## 10. FIFO Control Register (FCR)

Address = 12'h002
Access = Write Only

| Bit   | Description               |
|-------|---------------------------|
| [0]   | Unused                    |
| [1]   | Clear RX FIFO             |
| [2]   | Clear TX FIFO             |
| [5:3] | Unused                    |
| [7:6] | FIFO trigger level        |

| PWDATA       | Operation                       |
|--------------|---------------------------------|
| 32'h00000002 | Clear RX FIFO                   |
| 32'h00000004 | Clear TX FIFO                   |
| 32'h00000006 | Clear both TX and RX FIFOs      |
| 32'h00000040 | Set trigger level to 2'b01      |
| 32'h00000080 | Set trigger level to 2'b10      |
| 32'h000000C0 | Set trigger level to 2'b11      |

## 11. Interrupt Enable Register (IER)

Address = 12'h001
Access = Read/Write
DLAB = 0

| Bit   | Description                              |
|-------|------------------------------------------|
| [2:0] | Interrupt enables sent to uart_interrupt |
| [7:3] | Stored but unused by interrupt module    |

## 12. Interrupt Identification Register (IIR)

Address = 12'h002
Access = Read Only

| Bit   | Description                     |
|-------|---------------------------------|
| [3:0] | Interrupt identification output |
| [5:4] | Fixed at 2'b00                  |
| [7:6] | Fixed at 2'b11                  |

## 13. Baud Rate Divisor Registers

| Register | Address | DLAB | Data         |
|----------|---------|------|--------------|
| DLL      | 12'h000 | 1    | Divisor[7:0] |
| DLM      | 12'h001 | 1    | Divisor[15:8]|

Baud Divisor = {DLM, DLL}

### Configuration Sequence

| Step | PADDR   | PWRITE | PWDATA       | Operation               |
|------|---------|--------|--------------|-------------------------|
| 1    | 12'h003 | 1      | 32'h00000080 | Enable DLAB             |
| 2    | 12'h000 | 1      | 32'h0000000A | Write DLL               |
| 3    | 12'h001 | 1      | 32'h00000000 | Write DLM               |
| 4    | 12'h003 | 1      | 32'h00000003 | Disable DLAB, set 8N1   |

Example divisor = 16'h000A.

## 14. UART TX Operation (APB to Serial)

Address = 12'h000
Register = THR
DLAB = 0
Example Data = 8'hBA
Configuration = 8N1

### Data Flow

APB Master → PWDATA[7:0] → TX FIFO → UART TX → tx_o

### APB Write Transaction

| Cycle | PSEL | PENABLE | PWRITE | PADDR   | PWDATA       | Operation       |
|-------|------|---------|--------|---------|--------------|-----------------|
| C1    | 0    | 0       | X      | X       | X            | Idle            |
| C2    | 1    | 0       | 1      | 12'h000 | 32'h000000BA | Setup           |
| C3    | 1    | 1       | 1      | 12'h000 | 32'h000000BA | Write TX FIFO   |
| C4    | 0    | 0       | X      | X       | X            | Idle            |

### Expected Serial Output

8'hBA = 8'b10111010

UART transmits LSB first.

| Bit Period | Frame Field | tx_o |
|------------|-------------|------|
| Idle       | Idle        | 1    |
| 1          | Start Bit   | 0    |
| 2          | Data[0]     | 0    |
| 3          | Data[1]     | 1    |
| 4          | Data[2]     | 0    |
| 5          | Data[3]     | 1    |
| 6          | Data[4]     | 1    |
| 7          | Data[5]     | 1    |
| 8          | Data[6]     | 0    |
| 9          | Data[7]     | 1    |
| 10         | Stop Bit    | 1    |

## 15. UART RX Operation (Serial to APB)

Address = 12'h000
Register = RBR
DLAB = 0
Example Data = 8'hBA
Configuration = 8N1

### Data Flow

rx_i → UART RX → RX FIFO → PRDATA[7:0] → APB Master

### Serial Input Stimulus

| Bit Period | Frame Field | rx_i |
|------------|-------------|------|
| Idle       | Idle        | 1    |
| 1          | Start Bit   | 0    |
| 2          | Data[0]     | 0    |
| 3          | Data[1]     | 1    |
| 4          | Data[2]     | 0    |
| 5          | Data[3]     | 1    |
| 6          | Data[4]     | 1    |
| 7          | Data[5]     | 1    |
| 8          | Data[6]     | 0    |
| 9          | Data[7]     | 1    |
| 10         | Stop Bit    | 1    |

### APB Read Transaction

Wait until LSR[0] = 1.

| Cycle | PSEL | PENABLE | PWRITE | PADDR   | PRDATA       | Operation       |
|-------|------|---------|--------|---------|--------------|-----------------|
| C1    | 0    | 0       | X      | X       | —            | Idle            |
| C2    | 1    | 0       | 0      | 12'h000 | —            | Setup           |
| C3    | 1    | 1       | 0      | 12'h000 | 32'h000000BA | Read RX FIFO    |
| C4    | 0    | 0       | X      | X       | —            | Idle            |

## 16. Verification Checklist

| Test Case | Test Name              | Expected Result                       |
|-----------|------------------------|---------------------------------------|
| TC_01     | Reset Test             | Registers return to reset values      |
| TC_02     | Register Write Test    | Writable registers update correctly   |
| TC_03     | Register Read Test     | Correct PRDATA returned               |
| TC_04     | TX Test                | PWDATA matches decoded tx_o data      |
| TC_05     | RX Test                | Injected rx_i data matches PRDATA     |
| TC_06     | DLAB Test              | DLL and DLM selected correctly        |
| TC_07     | TX FIFO Test           | Transmission maintains data order     |
| TC_08     | RX FIFO Test           | Reception maintains data order        |
| TC_09     | FIFO Clear Test        | FIFO contents cleared                 |
| TC_10     | Parity Test            | Parity error detected                 |
| TC_11     | Interrupt Test         | event_o asserted as expected          |
| TC_12     | Full Duplex Test       | Simultaneous TX and RX operation      |
| TC_13     | Address Aliasing Test  | Upper address bits ignored            |
| TC_14     | Invalid Register Test  | Reads return zero, writes ignored     |
| TC_15     | Data Width Test        | 5, 6, 7 and 8-bit operation           |
| TC_16     | Stop Bit Test          | Correct TX stop bit duration          |
| TC_17     | Baud Divisor Test      | Correct serial bit duration           |

## 17. Important Implementation Notes

- PADDR is 12 bits wide.
- Only PADDR[2:0] is decoded internally.
- PWDATA and PRDATA are 32 bits wide.
- Only the lower 8 data bits are used.
- PREADY is permanently HIGH.
- PSLVERR is permanently LOW.
- TX and RX FIFOs are always instantiated.
- FIFO clear signals are self-clearing.
- RX and TX serial lines are normally idle HIGH.
- UART data is transmitted LSB first.
- APB address, direction and write data must remain stable
  from the setup phase through the access phase.
- A UART bit period can span multiple system clock cycles.
