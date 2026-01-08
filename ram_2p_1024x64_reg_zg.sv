// Verilog model for a synthesizable Synchronous Two-Port Register File
// Functionally mimicking the interface of s40rf_2p_256x64 for DC synthesis.
// NOTE: This is a REGISTER FILE, not an SRAM. Timing, power, and area
//       will differ significantly from an actual SRAM macro.
//       Removed non-synthesizable constructs and ports.

`timescale 1 ns/1 ps

module ram_2p_1024x64_reg (
    // Port A (Read)
    output reg [63:0] QA,          // Read Data Output
    input             CLKA,        // Read Clock
    input             CENA,        // Read Chip Enable (Active Low)
    input      [9:0]  AA,          // Read Address

    // Port B (Write)
    input             CLKB,        // Write Clock
    input             CENB,        // Write Chip Enable (Active Low)
    input             WENB,        // Write Enable (Bitwise, Active Low)
    input      [9:0]  AB,          // Write Address
    input      [63:0] DB           // Write Data Input
);

    // Parameters matching the original configuration
    parameter BITS  = 64;
    parameter WORDS = 1024;
    parameter ADDR_WIDTH = 10; // $clog2(WORDS)

    // --- Synthesizable Register File Array ---
    // Declare the core storage element as a register array
    // DC will synthesize this into flip-flops.
    reg [BITS-1:0] register_file [0:WORDS-1];

    // --- Port A Read Logic ---
    // Synchronous read operation on Port A
    always @(posedge CLKA) begin
        if (~CENA) begin // CENA is active low
            QA <= register_file[AA];
        end
        // If CENA is high, QA retains its previous value.
    end

    // --- Port B Write Logic ---
    // Synchronous write operation on Port B with bitwise write enable
    always @(posedge CLKB) begin
        if ((~CENB) && (~WENB)) begin // CENB is active low
            // Use WENB (active low) as a bitmask
            register_file[AB] <= DB; // Perform the masked write
        end
    end

    // --- Optional: Memory Initialization (for simulation, ignored by synthesis) ---
`ifdef INITIALIZE_MEMORY_TO_ZERO
    integer j;
    initial begin
        for (j = 0; j < WORDS; j = j + 1) begin
            register_file[j] = {BITS{1'b0}};
        end
    end
`endif

endmodule