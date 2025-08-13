`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2024 06:02:36 PM
// Design Name: 
// Module Name: alu
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module alu (
  // Inputs
  input  logic        clk,    // 100 MHz clock
  input  logic        rst,    // asynchronous active high reset
  input  logic [7:0]  data_rd,   // 8-bit input data
  input  logic [7:0]  data_rr,   // 8-bit input data
  input  logic [7:0]  opcode, // 8-bit opcode
  input  logic        ci,     // carry-in
  // Outputs
  output logic [15:0] data_o, // 16-bit output data (8 msb for multiply)
  output logic        co,     // carry out
  output logic        zo,     // set if data_o equals zero
  output logic        no      // set if if msb of data_o indicates negative
);
  
  logic [15:0] data_o_d;  // flop input
  logic [15:0] data_o_q;  // flop output
  logic  [7:0] data_rd_q; // flop output
  logic  [7:0] data_rr_q; // flop output
  logic  [7:0] opcode_q;  // flop output
  logic        ci_q;      // flop output
  logic        co_d;      // flop input
  logic        co_q;      // flop output
  logic        no_d;      // flop input
  logic        no_q;      // flop output
  logic        zo_d;      // flop input
  logic        zo_q;      // flop output
  logic  [7:0] data_neg;

  assign data_o = data_o_q[15:0];
  assign co     = co_q;
  assign no     = no_q;
  assign zo     = zo_q;

  // Register inputs and outputs, synchronize to clk
  // Reset all values to zero
  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      ci_q      <= 1'b0;
      co_q      <= 1'b0;
      no_q      <= 1'b0;
      zo_q      <= 1'b0;
      data_rd_q <= 8'd0;
      data_rr_q <= 8'd0;
      data_o_q  <= 16'd0;
      opcode_q  <= 8'h0;
    end else begin
      ci_q      <= ci;
      opcode_q  <= opcode;
      data_rd_q <= data_rd;
      data_rr_q <= data_rr;
      data_o_q  <= data_o_d;
      co_q      <= co_d;
      no_q      <= no_d;
      zo_q      <= zo_d;
    end
  end

  // case statement to execute alu functions
  always_comb begin
    data_o_d = 16'd0;
    co_d     = co_q;
    no_d     = no_q;
    zo_d     = zo_q;
    casez (opcode_q[7:0])
      8'b0000???? : begin
                      data_o_d = {8'd0, data_rd_q & data_rr_q};               // AND, no carry
		    end
      8'b0001???? : begin
                      data_o_d = {8'd0, data_rd_q | data_rr_q};               // OR, no carry
		    end
      8'b0010???? : begin
                      data_o_d = {8'd0, data_rd_q ^ data_rr_q};               // XOR, no carry
		    end
      8'b0011???? : begin
                      data_o_d = data_rd_q * data_rr_q;                       // MULT
		      co_d  = data_o_d[15];
                      zo_d  = ~|data_o_d;
		    end
      8'b0100???? : begin
                      data_o_d = {8'd0, data_rd_q + data_rr_q};                   // ADD
		      co_d  = (data_rd_q[7] & data_rr_q[7]) | (data_rd_q[7] & ~data_o_d[7]) |  (data_rr_q[7] & ~data_o_d[7]); 
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b0101???? : begin
                      data_o_d = {8'd0, data_rd_q + data_rr_q + ci};              // ADDC
		      co_d  = (data_rd_q[7] & data_rr_q[7]) | (data_rd_q[7] & ~data_o_d[7]) |  (data_rr_q[7] & ~data_o_d[7]); 
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b0110???? : begin
                      data_o_d = {8'd0, data_rd_q - data_rr_q};                   // SUB
		      co_d  = (~data_rd_q[7] & data_rr_q[7]) | (~data_rd_q[7] & data_o_d[7]) |  (data_rr_q[7] & data_o_d[7]); 
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b0111???? : begin
                      data_o_d = {8'd0, data_rd_q - data_rr_q - ci};              // SUBC
		      co_d  = (~data_rd_q[7] & data_rr_q[7]) | (~data_rd_q[7] & data_o_d[7]) |  (data_rr_q[7] & data_o_d[7]); 
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b1000??00 : begin
                      data_o_d = {8'd0, data_rd_q << 1};                          // LSL
		      co_d  = data_rd_q[7];
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
                    end
      8'b1000??01 : begin
                      data_o_d = {8'd0, data_rd_q[7:0] >>> 1};                    // ASR
		      co_d  = data_rd_q[0];
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b1000??10 : begin
                      data_o_d = {8'd0, data_rd_q[6:0], ci_q};                    // ROL
		      co_d  = data_rd_q[7];
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b1000??11 : begin
                      data_o_d = {8'd0, ci_q, data_rd_q[7:1]};                    // ROR
		      co_d  = data_rd_q[0];
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		    end
      8'b1001??00 : begin
	              data_neg =  ~data_rd_q + 1; 
                      data_o_d = {8'd0, data_neg};                                // NEG
                      no_d  = data_o_d[7];
                      zo_d  = ~|data_o_d;
		      co_d  = ~zo_d;
		    end
      default : begin
	            data_o_d = 16'd0;
		end
    endcase
  end

endmodule
