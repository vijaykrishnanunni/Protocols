
# Test 3 - TX FIFO Clear and TX Empty Interrupt Verification

## 1. Objective

- Verify TX FIFO clear functionality.
- Verify TX FIFO empty interrupt generation.
- Verify interrupt identification through IIR.
- Verify TX FIFO empty status through LSR.

## 2. UART Configuration

Default reset configuration is used.

| Parameter | Value |
|-----------|-------|
| Data bits | 5 |
| Parity | Disabled |
| Stop bits | 1 |
| DLAB | 0 |
| Baud rate divisor | 0 |
| LCR | 8'h00 |
| TX FIFO depth | 16 |

## 3. Test Data

| Data | Hexadecimal | Binary |
|------|-------------|--------|
| D1 | 5'h1A | 11010 |
| D2 | 5'h15 | 10101 |

D1 is loaded into the TX shift register for serial transmission.
D2 remains in the TX FIFO while D1 is being transmitted.

The TX FIFO is cleared before D2 enters the shift register.

## 4. Registers Used

| Register | PADDR | PWRITE | PWDATA | Purpose |
|----------|-------|--------|--------|---------|
| THR | 12'h000 | 1 | 32'h1A | Write D1 |
| THR | 12'h000 | 1 | 32'h15 | Write D2 |
| IER | 12'h001 | 1 | 32'h02 | Enable TX empty interrupt |
| FCR | 12'h002 | 1 | 32'h04 | Clear TX FIFO |
| IIR | 12'h002 | 0 | X | Identify interrupt source |
| LSR | 12'h005 | 0 | X | Check TX FIFO empty status |

## 5. Cycle-by-Cycle Operation

| Cycle | RSTN | PADDR | PSEL | PENABLE | PWRITE | PWDATA | Operation |
|-------|------|-------|------|---------|--------|--------|-----------|
| C1 | 0 | X | 0 | 0 | 0 | X | Reset |
| C2 | 1 | 000 | 1 | 0 | 1 | 1A | THR setup |
| C3 | 1 | 000 | 1 | 1 | 1 | 1A | Write D1 |
| C4 | 1 | 000 | 1 | 0 | 1 | 15 | THR setup |
| C5 | 1 | 000 | 1 | 1 | 1 | 15 | Write D2 |
| C6 | 1 | 001 | 1 | 0 | 1 | 02 | IER setup |
| C7 | 1 | 001 | 1 | 1 | 1 | 02 | Enable TX empty interrupt |
| C8 | 1 | 002 | 1 | 0 | 1 | 04 | FCR setup |
| C9 | 1 | 002 | 1 | 1 | 1 | 04 | Request TX FIFO clear |
| C10 | 1 | X | 0 | 0 | 0 | X | TX FIFO clears |
| C11 | 1 | 002 | 1 | 0 | 0 | X | IIR setup |
| C12 | 1 | 002 | 1 | 1 | 0 | X | Read IIR |
| C13 | 1 | 005 | 1 | 0 | 0 | X | LSR setup |
| C14 | 1 | 005 | 1 | 1 | 0 | X | Read LSR |

## 6. TX FIFO Operation

| Cycle | TX FIFO | TX Shift Register |
|-------|---------|-------------------|
| C1 | Empty | Empty |
| C2 | Empty | Empty |
| C3 | D1 | Empty |
| C4 | Empty | D1 |
| C5 | D2 | D1 |
| C6 | D2 | Transmitting D1 |
| C7 | D2 | Transmitting D1 |
| C8 | D2 | Transmitting D1 |
| C9 | D2 | Transmitting D1 |
| C10 | Empty | Transmitting D1 |

## 7. Expected Results

| Cycle | Signal | Expected Value | Description |
|-------|--------|----------------|-------------|
| C7 negedge | event_o | 1'b0 | TX FIFO contains D2 |
| C11 negedge | event_o | 1'b1 | TX empty interrupt generated |
| C12 posedge | PRDATA[3:0] | 4'b0100 | TX empty interrupt identified |
| C14 posedge | PRDATA[5] | 1'b1 | TX FIFO empty |

## 8. Pass Criteria

- TX FIFO contains D2 before the clear operation.
- TX FIFO becomes empty after the FCR write.
- D1 completes its serial transmission.
- D2 is discarded without being transmitted.
- event_o is asserted after the TX FIFO becomes empty.
- IIR[3:0] returns 4'b0100.
- LSR[5] returns 1'b1.

## 9. Important Notes

- All APB input signals are driven at the negative clock edge.
- APB read data is sampled at the positive clock edge.
- PREADY is permanently HIGH.
- PSLVERR is permanently LOW.
- rx_i remains HIGH throughout the test.
- No LCR, DLL or DLM configuration is required.
- TX FIFO clear does not abort an ongoing serial transmission.
- Additional monitoring of tx_o is required to confirm that D1
  completes transmission and D2 is never transmitted.
