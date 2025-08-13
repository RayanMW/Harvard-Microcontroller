module io_register_file (
  input  logic        clk,          // Clock
  input  logic        rst,          // Reset
  input  logic [3:0]  io_addr,      // IO Register address (4-bit)
  input  logic        io_write,     // IO Write enable
  input  logic        io_read,      // IO Read enable
  input  logic [7:0]  write_data,   // Data to write to IO register
  output logic [7:0]  read_data     // Data read from IO register
);

  logic [7:0] io_regs [0:15]; // 16x8 IO registers

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      for (int i = 0; i < 16; i++) begin
        io_regs[i] <= 8'd0;
      end
    end else if (io_write) begin
      io_regs[io_addr] <= write_data;
    end
  end

  assign read_data = (io_read) ? io_regs[io_addr] : 8'd0;

endmodule
