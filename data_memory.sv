module data_memory (
  input  logic       clk,          // Clock
  input  logic       rst,          // Reset
  input  logic       mem_write,    // Write enable
  input  logic       mem_read,     // Read enable
  input  logic [7:0] addr,         // Memory address
  input  logic [7:0] write_data,   // Data to write
  output logic [7:0] read_data     // Data read from memory
);

  logic [7:0] mem [0:255]; // 256x8 memory

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      // Reset memory contents to 0
      for (int i = 0; i < 256; i++) begin
        mem[i] <= 8'd0;
      end
    end else if (mem_write) begin
      mem[addr] <= write_data;
    end
  end

  assign read_data = (mem_read) ? mem[addr] : 8'd0;

endmodule
