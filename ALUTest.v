`timescale 1ns / 1ps

`define STRLEN 32
module ALUTest_v;
	initial //This initial block used to dump all wire/reg values to dump file
     begin
      $dumpfile("ALUTest_.vcd");
      $dumpvars(0,ALUTest_v);
     end
	task passTest;
		input [64:0] actualOut, expectedOut;
		input [`STRLEN*8:0] testType;
		inout [7:0] passed;
	
		if(actualOut == expectedOut) begin $display ("%s passed", testType); passed = passed + 1; end
		else $display ("%s failed: %x should be %x", testType, actualOut, expectedOut);
	endtask
	
	task allPassed;
		input [7:0] passed;
		input [7:0] numTests;
		
		if(passed == numTests) $display ("All tests passed");
		else $display("Some tests failed");
	endtask

	// Inputs
	reg [63:0] BusA;
	reg [63:0] BusB;
	reg [3:0] ALUCtrl;
	reg [7:0] passed;

	// Outputs
	wire [63:0] BusW;
	wire Zero;

	// Instantiate the Unit Under Test (UUT)
	ALU uut (
		.BusW(BusW), 
		.Zero(Zero), 
		.BusA(BusA), 
		.BusB(BusB), 
		.ALUCtrl(ALUCtrl)
	);

	initial begin
		// Initialize Inputs
		BusA = 0;
		BusB = 0;
		ALUCtrl = 0;
		passed = 0;

                // Here is one example test vector, testing the ADD instruction:
		{BusA, BusB, ALUCtrl} = {64'h1234, 64'hABCD0000, 4'h0}; #40; passTest({Zero, BusW}, 65'h10000000000000000, "AND 0x1234, 0xABCD0000", passed);
		{BusA, BusB, ALUCtrl} = {64'hFF1234, 64'hABCD0000, 4'h0}; #40; passTest({Zero, BusW}, 65'hCD0000, "AND 0xFF1234, 0xABCD0000", passed);
		{BusA, BusB, ALUCtrl} = {64'hABCD0000, 64'h1234, 4'h0}; #40; passTest({Zero, BusW}, 65'h10000000000000000, "AND 0xABCD0000, 0x1234", passed);
		
		{BusA, BusB, ALUCtrl} = {64'h1234, 64'hABCD0000, 4'h1}; #40; passTest({Zero, BusW}, 65'hABCD1234, "OR 0x1234,0xABCD0000", passed);
		{BusA, BusB, ALUCtrl} = {64'h2, 64'hFF, 4'h1}; #40; passTest({Zero, BusW}, 65'hFF, "OR 0x2,0xFF", passed);
		{BusA, BusB, ALUCtrl} = {64'hABCD0000, 64'h1234, 4'h1}; #40; passTest({Zero, BusW}, 65'h0ABCD1234, "OR 0xABCD0000,0x1234", passed);
		
		{BusA, BusB, ALUCtrl} = {64'h1234, 64'hABCD0000, 4'h2}; #40; passTest({Zero, BusW}, 65'h0ABCD1234, "ADD 0x1234,0xABCD0000", passed);
		{BusA, BusB, ALUCtrl} = {64'h8AB, 64'hB78, 4'h2}; #40; passTest({Zero, BusW}, 65'h1423, "ADD 0x8AB,0xB78", passed);
		{BusA, BusB, ALUCtrl} = {64'hABCD0000, 64'h1234, 4'h2}; #40; passTest({Zero, BusW}, 65'h0ABCD1234, "ADD 0xABCD0000, 0x1234", passed);
				
		{BusA, BusB, ALUCtrl} = {64'hABCD0000, 64'h1234, 4'h6}; #40; passTest({Zero, BusW}, 65'h0ABCCEDCC, "SUB 0x1234,0xABCCEDCC", passed);
		{BusA, BusB, ALUCtrl} = {64'hABCD0000, 64'h123, 4'h6}; #40; passTest({Zero, BusW}, 65'h0ABCCFEDD, "SUB 0xABCD0000,0x123", passed);
		{BusA, BusB, ALUCtrl} = {64'hABCD000, 64'h1234, 4'h6}; #40; passTest({Zero, BusW}, 65'hABCBDCC, "SUB ABCD000,0x1234", passed);

		{BusA, BusB, ALUCtrl} = {64'h2346, 64'hABCD0000, 4'h7}; #40; passTest({Zero, BusW}, 65'h0ABCD0000, "PassB 0x2346,0xABCD0000", passed);	
		{BusA, BusB, ALUCtrl} = {64'h1234, 64'hABCD0000, 4'h7}; #40; passTest({Zero, BusW}, 65'h0ABCD0000, "PassB 0x1234,0xABCD0000", passed);	
		{BusA, BusB, ALUCtrl} = {64'h1234, 64'hFFFFFF, 4'h7}; #40; passTest({Zero, BusW}, 65'h0FFFFFF, "PassB 0x1234,0xFFFFFF", passed);	
				

		allPassed(passed, 15);
	end
      
endmodule

