// Register map of the I2C master core, checked against the RTL in
// docs/notes/m0-rtl-check.md. Two addresses mean different registers for
// reads and writes: 3 is TXR/RXR and 4 is CR/SR.
localparam bit [2:0] ADDR_PRERLO = 3'd0;
localparam bit [2:0] ADDR_PRERHI = 3'd1;
localparam bit [2:0] ADDR_CTR    = 3'd2;
localparam bit [2:0] ADDR_TXR    = 3'd3;  // write
localparam bit [2:0] ADDR_RXR    = 3'd3;  // read
localparam bit [2:0] ADDR_CR     = 3'd4;  // write
localparam bit [2:0] ADDR_SR     = 3'd4;  // read

// CTR, control register
localparam bit [7:0] CTR_EN   = 8'h80;  // core enable
localparam bit [7:0] CTR_IEN  = 8'h40;  // interrupt enable

// CR, command register
localparam bit [7:0] CR_STA   = 8'h80;  // generate (repeated) START
localparam bit [7:0] CR_STO   = 8'h40;  // generate STOP
localparam bit [7:0] CR_RD    = 8'h20;  // read a byte
localparam bit [7:0] CR_WR    = 8'h10;  // write a byte
localparam bit [7:0] CR_ACK   = 8'h08;  // as receiver: 0 sends ACK, 1 sends NACK
localparam bit [7:0] CR_IACK  = 8'h01;  // clear the interrupt flag

// SR, status register
localparam bit [7:0] SR_RXACK = 8'h80;  // 1 means no acknowledge received
localparam bit [7:0] SR_BUSY  = 8'h40;  // bus busy
localparam bit [7:0] SR_AL    = 8'h20;  // arbitration lost
localparam bit [7:0] SR_TIP   = 8'h02;  // transfer in progress
localparam bit [7:0] SR_IF    = 8'h01;  // interrupt flag
