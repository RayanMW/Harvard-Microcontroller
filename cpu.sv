`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/08/2024
// Design Name: Top-Level CPU Wrapper
// Module Name: cpu_wrapper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Top-level wrapper integrating program counter, control logic, 
//              register file, ALU, data memory, block ROM, IO register, and LED driver.
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module cpu_wrapper (
  input  logic        clk,          // Clock signal
  input  logic        rst,          // Reset signal
  input  logic [7:0]  io_in,        // Input from IO peripherals
  output logic [7:0]  io_out,       // Output to IO peripherals
  output logic [7:0]  led_out       // Output to LED driver
);

  // Internal Signals
  logic [7:0]  pc_addr;             // Program Counter address
  logic [7:0]  instruction;         // Instruction from Block ROM
  logic [7:0]  reg_data_rd;         // Data from register file (source 1)
  logic [7:0]  reg_data_rr;         // Data from register file (source 2)
  logic [7:0]  alu_result;          // ALU result
  logic [7:0]  data_rd;             // Data read from data memory
  logic [7:0]  data_wr;             // Data to write to data memory
  logic [7:0]  opcode;              // Opcode for control logic
  logic        carry_out;           // Carry-out from ALU
  logic        zero_out;            // Zero flag from ALU
  logic        neg_out;             // Negative flag from ALU
  logic        pc_inc;              // Program Counter increment signal
  logic        pc_ld;               // Program Counter load signal
  logic [7:0]  pc_ld_addr;          // Address to load into Program Counter
  logic        reg_we;              // Register file write enable
  logic [7:0]  reg_data_wr;         // Data to write to register file
  logic [3:0]  reg_addr_rd;         // Read address for register file (source 1)
  logic [3:0]  reg_addr_rr;         // Read address for register file (source 2)
  logic [3:0]  reg_addr_wr;         // Write address for register file
  logic [7:0]  data_mem_addr;       // Address for data memory
  logic        data_we;             // Write enable for data memory
  logic        io_we;               // Write enable for IO register
  logic [7:0]  io_data;             // Data for IO register
  logic [7:0]  led_data;            // Data for LED driver

  // Instantiation of Program Counter
  program_counter u_program_counter (
    .clk(clk),
    .rst(rst),
    .inc(pc_inc),
    .ld(pc_ld),
    .ld_addr(pc_ld_addr),
    .addr(pc_addr)
  );

  // Instantiation of Block ROM (Instruction Memory)
  block_rom u_block_rom (
    .addr(pc_addr),
    .instruction(instruction)
  );

  // Instantiation of Control Logic
  control_logic u_control_logic (
    .clk(clk),
    .rst(rst),
    .instruction(instruction),
    .pc_inc(pc_inc),
    .pc_ld(pc_ld),
    .pc_ld_addr(pc_ld_addr),
    .reg_we(reg_we),
    .reg_addr_rd(reg_addr_rd),
    .reg_addr_rr(reg_addr_rr),
    .reg_addr_wr(reg_addr_wr),
    .data_mem_addr(data_mem_addr),
    .data_we(data_we),
    .io_we(io_we),
    .opcode(opcode)
  );

  // Instantiation of Register File
  register_file u_register_file (
    .clk(clk),
    .rst(rst),
    .we(reg_we),
    .addr_rd(reg_addr_rd),
    .addr_rr(reg_addr_rr),
    .addr_wr(reg_addr_wr),
    .data_wr(reg_data_wr),
    .data_rd(reg_data_rd),
    .data_rr(reg_data_rr)
  );

  // Instantiation of ALU
  alu u_alu (
    .clk(clk),
    .rst(rst),
    .data_rd(reg_data_rd),
    .data_rr(reg_data_rr),
    .opcode(opcode),
    .ci(carry_out),
    .data_o(alu_result),
    .co(carry_out),
    .zo(zero_out),
    .no(neg_out)
  );

  // Instantiation of Data Memory
  data_memory u_data_memory (
    .clk(clk),
    .rst(rst),
    .addr(data_mem_addr),
    .data_in(data_wr),
    .we(data_we),
    .data_out(data_rd)
  );

  // Instantiation of IO Register
  io_register u_io_register (
    .clk(clk),
    .rst(rst),
    .we(io_we),
    .data_in(alu_result), // Data output from ALU to IO register
    .io_in(io_in),
    .io_out(io_out),
    .data_out(io_data)
  );

  // Instantiation of LED Driver
  led_driver u_led_driver (
    .clk(clk),
    .rst(rst),
    .data(io_data),       // Data from IO register to LED driver
    .led_out(led_out)
  );

endmodule
