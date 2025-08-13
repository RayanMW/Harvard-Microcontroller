module program_counter (
  input  logic        clk,
  input  logic        rst,
  input  logic        inc,
  input  logic [7:0]  ld_addr,
  input  logic        ld_jmp,
  input  logic        ld_call,
  input  logic        ld_ret,
  output logic [7:0]  addr
);

  logic [7:0]  prog_count_d;
  logic [7:0]  prog_count_q;
  logic [7:0]  ret_reg_d;
  logic [7:0]  ret_reg_q;

  assign addr = prog_count_q;

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      prog_count_q <= 8'h00;
      ret_reg_q    <= 8'h00;
    end else begin
      prog_count_q <= prog_count_d;
      ret_reg_q    <= ret_reg_d;
    end
  end

  always_comb begin
    if (ld_jmp) begin
      prog_count_d = ld_addr;
    end else if (ld_call) begin
      prog_count_d = ld_addr;
      ret_reg_d    = prog_count_q + 2;
    end else if (ld_ret) begin
      prog_count_d = ret_reg_q;
    end else if (inc) begin
      prog_count_d = prog_count_q + 1;
    end else begin
      prog_count_d = prog_count_q;
      ret_reg_d    = ret_reg_q;
    end
  end

endmodule 
