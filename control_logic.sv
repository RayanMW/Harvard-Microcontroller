module control_logic (
  input  logic       clk,          // Clock
  input  logic       rst,          // Reset
  input  logic [7:0] opcode,       // 8-bit instruction opcode
  output logic       reg_write,    // Enable write to registers
  output logic       mem_write,    // Enable write to memory
  output logic       alu_src,      // ALU input source select
  output logic       mem_to_reg,   // Memory to Register select
  output logic       branch,       // Branch enable
  output logic [3:0] alu_op        // ALU operation select
);

  always_comb begin
    // Default values
    reg_write  = 1'b0;
    mem_write  = 1'b0;
    alu_src    = 1'b0;
    mem_to_reg = 1'b0;
    branch     = 1'b0;
    alu_op     = 4'd0;

    case (opcode[7:4]) // Decode based on higher nibble
      4'b0000: begin // ALU Operations
        reg_write = 1'b1;
        alu_src   = 1'b1;
        alu_op    = opcode[3:0];
      end
      4'b0001: begin // Memory Store
        mem_write = 1'b1;
        alu_op    = 4'd2; // Add for address calculation
      end
      4'b0010: begin // Memory Load
        reg_write  = 1'b1;
        mem_to_reg = 1'b1;
        alu_op     = 4'd2; // Add for address calculation
      end
      4'b0011: begin // Branch
        branch  = 1'b1;
        alu_op  = 4'd6; // Subtract for comparison
      end
      default: ; // No operation
    endcase
  end

endmodule
