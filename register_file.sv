module reg_file (
  input   logic       clk,
  input   logic       rst,
  input   logic [1:0] wr_addr,
  input   logic [7:0] wr_data,
  input   logic       wr_en,
  input   logic [1:0] ra_addr,
  input   logic [1:0] rb_addr,
  output  logic [7:0] ra_data,
  output  logic [7:0] rb_data
);

  int i;
  logic [7:0] reg_data_d [0:3];
  logic [7:0] reg_data_q [0:3];
  logic       wr_en_q;
  logic [1:0] wr_addr_q;
  logic [7:0] wr_data_q;
  logic [1:0] ra_addr_q;
  logic [1:0] rb_addr_q;

  // Read data from register file
  always_comb begin
    ra_data = reg_data_q[ra_addr_q];
    rb_data = reg_data_q[rb_addr_q];
  end

  // Write data to the register file
  always_comb begin
      reg_data_d = reg_data_q;
      if (wr_en_q == 1'b1) begin
        reg_data_d[wr_addr_q] = wr_data_q;
      end
  end
  
  // Register write and read control signals  
  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      wr_en_q   <= 1'b0;
      wr_addr_q <= 2'b00;
      wr_data_q <= 8'h00;
      ra_addr_q <= 2'b00;
      rb_addr_q <= 2'b00;
      for (i=0; i<4; i++) 
        reg_data_q[i] <= 8'h00;
    end else begin
      wr_en_q   <= wr_en;
      wr_addr_q <= wr_addr;
      wr_data_q <= wr_data;
      ra_addr_q <= ra_addr;
      rb_addr_q <= rb_addr;
      reg_data_q <= reg_data_d;
    end
  end
    
endmodule
