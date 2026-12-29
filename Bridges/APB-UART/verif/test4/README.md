# TX and RX FIFO Occupancy Verification

## 1. FIFO Specifications

| Parameter | TX FIFO | RX FIFO |
|-----------|---------|---------|
| FIFO depth | 16 | 16 |
| Data width | 8 bits | 9 bits |
| Storage capacity | 128 bits | 144 bits |
| Read pointer width | 4 bits | 4 bits |
| Write pointer width | 4 bits | 4 bits |
| Occupancy counter width | 5 bits | 5 bits |

## 2. FIFO Occupancy Signals

The signals `tx_elements` and `rx_elements` indicate the number
of occupied entries in the TX and RX FIFOs respectively.

Internal declarations in `apb_uart_sv.sv`:

```systemverilog
logic [$clog2(TX_FIFO_DEPTH):0] tx_elements;
logic [$clog2(RX_FIFO_DEPTH):0] rx_elements;
```

Since both FIFO depths are 16:

```systemverilog
logic [4:0] tx_elements;
logic [4:0] rx_elements;
```

A 5-bit counter is required to represent occupancy values
from 0 to 16 inclusive.

## 3. TX FIFO Instantiation

Inside `apb_uart_sv.sv`:

```systemverilog
io_generic_fifo #(
    .DATA_WIDTH   (8),
    .BUFFER_DEPTH (TX_FIFO_DEPTH)
)
uart_tx_fifo_i (
    .elements_o (tx_elements),
    ...
);
```

Inside `io_generic_fifo.sv`:

```systemverilog
assign elements_o = elements;
```

The internal occupancy counter `elements` is connected to
`tx_elements` through the FIFO output port `elements_o`.

## 4. Signal Hierarchy

```text
apb_uart_tb
└── dut (apb_uart_sv)
    ├── tx_elements[4:0]
    ├── rx_elements[4:0]
    ├── uart_tx_fifo_i
    │   ├── elements[4:0]
    │   ├── full
    │   └── elements_o[4:0]
    └── uart_rx_fifo_i
        ├── elements[4:0]
        ├── full
        └── elements_o[4:0]
```

## 5. Occupancy Counter Operation

| Operation | Occupancy counter |
|-----------|-------------------|
| Reset | 0 |
| Successful FIFO write | Increment by 1 |
| Successful FIFO read | Decrement by 1 |
| Simultaneous successful read and write | Unchanged |
| FIFO clear | 0 |
| FIFO full | 16 |
| FIFO empty | 0 |

## 6. FIFO Full and Empty Detection

Inside `io_generic_fifo.sv`:

```systemverilog
assign full = (elements == BUFFER_DEPTH);
assign valid_o = (elements != 0);
assign ready_o = ~full;
```

| Occupancy | full | valid_o | ready_o |
|-----------|------|---------|---------|
| 0 | 0 | 0 | 1 |
| 1-15 | 0 | 1 | 1 |
| 16 | 1 | 1 | 0 |

## 7. Hierarchical References

The UART DUT is instantiated in the testbench as:

```systemverilog
apb_uart_sv dut (
    ...
);
```

Internal DUT signals can be accessed using hierarchical references.

| Hierarchical reference | Purpose |
|------------------------|---------|
| `dut.tx_elements` | TX FIFO occupancy |
| `dut.rx_elements` | RX FIFO occupancy |
| `dut.uart_tx_fifo_i.elements` | Internal TX FIFO occupancy counter |
| `dut.uart_rx_fifo_i.elements` | Internal RX FIFO occupancy counter |
| `dut.uart_tx_fifo_i.full` | TX FIFO full signal |
| `dut.uart_rx_fifo_i.full` | RX FIFO full signal |

## 8. FIFO Verification Using Assertions

### TX FIFO Full

```systemverilog
assert (dut.tx_elements == 5'd16)
    else $fatal(1, "TX FIFO not full");
```

### RX FIFO Full

```systemverilog
assert (dut.rx_elements == 5'd16)
    else $fatal(1, "RX FIFO not full");
```

### TX FIFO Empty

```systemverilog
assert (dut.tx_elements == 5'd0)
    else $fatal(1, "TX FIFO not empty");
```

### RX FIFO Empty

```systemverilog
assert (dut.rx_elements == 5'd0)
    else $fatal(1, "RX FIFO not empty");
```

## 9. External FIFO Status Availability

| Register/Signal | FIFO Full Detection | FIFO Empty Detection |
|-----------------|---------------------|----------------------|
| IER | No | Enables TX empty interrupt |
| IIR | No | Identifies TX empty interrupt |
| LSR[0] | No | RX FIFO empty when 0 |
| LSR[5] | No | TX FIFO empty when 1 |
| event_o | No dedicated full interrupt | TX empty interrupt if enabled |
| PREADY | No | No |
| PSLVERR | No | No |
| tx_elements | Yes | Yes |
| rx_elements | Yes | Yes |

## 10. Verification Approaches

### White-box Verification

Access internal DUT signals through hierarchical references.

```systemverilog
dut.tx_elements
dut.rx_elements
```

This allows direct verification of FIFO occupancy, full
condition, empty condition and FIFO clearing.

### Black-box Verification

Verify FIFO functionality using only external DUT ports,
APB register transactions and UART serial data.

FIFO-full behavior can be tested by filling the FIFO,
attempting additional writes and checking output data
integrity and ordering.

## 11. Important Notes

- TX and RX FIFO depths are 16 entries.
- The physical FIFO depth and width remain unchanged when
  the UART data length is configured for 5, 6, 7 or 8 bits.
- tx_elements and rx_elements are internal signals.
- They are not APB registers or external DUT ports.
- The UART does not provide a dedicated FIFO-full interrupt.
- FIFO-full status is not directly exposed through LSR.
- Hierarchical references allow direct FIFO occupancy
  verification without modifying the RTL.
- Sample occupancy after the relevant clock edge has
  completed its sequential updates.
