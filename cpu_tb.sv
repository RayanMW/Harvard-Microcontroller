`timescale 1ns / 1ps

module cpu_tb();
    // Clock and reset generation
    logic clk;
    logic btnr;
    logic [7:0] sw_in;
    logic [15:0] display_sel;
    logic [7:0] prog_count;
    logic [7:0] an;
    logic ca, cb, cc, cd, ce, cf, cg, dp;

    // Clock generation (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10ns period for 100MHz
    end

    // Instantiate CPU module
    cpu dut (
        .clk(clk),
        .btnr(btnr),
        .sw_in(sw_in),
        .display_sel(display_sel),
        .prog_count(prog_count),
        .an(an),
        .ca(ca),
        .cb(cb),
        .cc(cc),
        .cd(cd),
        .ce(ce),
        .cf(cf),
        .cg(cg),
        .dp(dp)
    );

    // Test program memory simulation
    // This represents what would be in your .coe file
    logic [7:0] expected_memory [0:255];
    logic [7:0] expected_registers [0:3];
    int errors = 0;

    // Task to check register values
    task check_register_value(input int reg_num, input logic [7:0] expected_value);
        logic [7:0] actual_value;
        actual_value = dut.reg_file.registers[reg_num];
        if (actual_value !== expected_value) begin
            $display("ERROR: Register R%0d = %h, Expected = %h", reg_num, actual_value, expected_value);
            errors++;
        end else begin
            $display("SUCCESS: Register R%0d = %h matches expected value", reg_num, actual_value);
        end
    endtask

    // Task to check memory values
    task check_memory_value(input logic [7:0] addr, input logic [7:0] expected_value);
        logic [7:0] actual_value;
        actual_value = dut.data_mem.memory[addr];
        if (actual_value !== expected_value) begin
            $display("ERROR: Memory[%h] = %h, Expected = %h", addr, actual_value, expected_value);
            errors++;
        end else begin
            $display("SUCCESS: Memory[%h] = %h matches expected value", addr, actual_value);
        end
    endtask

    // Task to perform reset
    task perform_reset;
        btnr = 1;
        repeat(5) @(posedge clk);
        btnr = 0;
        repeat(5) @(posedge clk);
    endtask

    // Task to wait for instruction completion
    task wait_instruction;
        repeat(5) @(posedge clk);  // Wait for instruction to complete
    endtask

    // Main testbench sequence
    initial begin
        // Initialize all inputs
        btnr = 0;
        sw_in = 8'h00;
        display_sel = 16'h0000;

        // File for saving test results
        $timeformat(-9, 2, " ns", 20);
        
        // Display test start
        $display("\n=== CPU Testbench Started at %t ===\n", $time);

        // Test 1: Reset Sequence
        $display("\n--- Test 1: Reset Sequence ---");
        perform_reset();
        check_register_value(0, 8'h00);  // Check if registers are cleared
        check_register_value(1, 8'h00);
        check_register_value(2, 8'h00);
        check_register_value(3, 8'h00);
        
        // Test 2: Load Immediate Values
        $display("\n--- Test 2: Load Immediate Values ---");
        wait_instruction();
        // LD R1, 0xD5 instruction should be at address 0
        check_register_value(1, 8'hD5);
        
        // Test 3: ALU Operations
        $display("\n--- Test 3: ALU Operations ---");
        wait_instruction();
        // ADD R1, R2 instruction
        check_register_value(1, 8'h0F);  // Result of addition
        
        // Test 4: Memory Operations
        $display("\n--- Test 4: Memory Operations ---");
        display_sel = 16'h8000;  // Select SRAM display
        sw_in = 8'h00;  // Set memory address
        wait_instruction();
        // Check memory write operation
        check_memory_value(8'h00, 8'h0F);
        
        // Test 5: IO Operations
        $display("\n--- Test 5: IO Operations ---");
        display_sel = 16'h0000;  // Select IO display
        wait_instruction();
        // Verify IO register value
        if (dut.io_reg.io_data !== 8'h0F) begin
            $display("ERROR: IO Register = %h, Expected = %h", dut.io_reg.io_data, 8'h0F);
            errors++;
        end else begin
            $display("SUCCESS: IO Register value matches expected");
        end
        
        // Test 6: Program Counter Operations
        $display("\n--- Test 6: Program Counter Operations ---");
        wait_instruction();
        // Check if program counter incremented correctly
        if (prog_count !== 8'h04) begin
            $display("ERROR: Program Counter = %h, Expected = %h", prog_count, 8'h04);
            errors++;
        end else begin
            $display("SUCCESS: Program Counter value matches expected");
        end

        // Test 7: Jump Operations
        $display("\n--- Test 7: Jump Operations ---");
        wait_instruction();
        // Verify jump operation
        if (prog_count !== 8'h0A) begin
            $display("ERROR: Jump Operation - PC = %h, Expected = %h", prog_count, 8'h0A);
            errors++;
        end else begin
            $display("SUCCESS: Jump operation successful");
        end

        // Test 8: Conditional Operations
        $display("\n--- Test 8: Conditional Operations ---");
        // Set up condition flags through ALU operation
        wait_instruction();
        // Verify conditional execution
        check_register_value(0, 8'h48);  // Expected value after conditional execution

        // Final Test Results
        $display("\n=== CPU Testbench Completed at %t ===", $time);
        if (errors == 0) begin
            $display("All tests passed successfully!");
        end else begin
            $display("Tests completed with %d errors.", errors);
        end
        
        // End simulation
        #100 $finish;
    end

    // Monitor program execution
    always @(posedge clk) begin
        if (!btnr) begin
            $display("Time=%t PC=%h Instruction=%h", 
                    $time, prog_count, dut.instruction);
        end
    end

    // Timeout watchdog
    initial begin
        #1000000 // 1ms timeout
        $display("ERROR: Testbench timeout!");
        $finish;
    end

    // Additional debug monitoring
    initial begin
        $monitor("Time=%t PC=%h R1=%h R2=%h R3=%h",
                $time, prog_count,
                dut.reg_file.registers[1],
                dut.reg_file.registers[2],
                dut.reg_file.registers[3]);
    end

endmodule