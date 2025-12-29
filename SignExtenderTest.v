`timescale 1ns / 1ps
`define STRLEN 15

module SignExtenderTest_v;

	task passTest;
		input [63:0] actualOut, expectedOut;
		input [`STRLEN*8:0] testType;
		inout [7:0] passed;
	
		if(actualOut == expectedOut) begin $display ("%s passed", testType); passed = passed + 1; end
		else $display ("%s failed: %d should be %d", testType, actualOut, expectedOut);
	endtask
	
	task allPassed;
		input [7:0] passed;
		input [7:0] numTests;
		
		if(passed == numTests) $display ("All tests passed");
		else $display("Some tests failed");
	endtask
	
	task stim;
		input [25:0] newImm26;
		input [1:0] newCtrl;
		output [25:0] setImm26;
		output [1:0] setCtrl;
		
		begin
			#90;
			setImm26 = newImm26;
			setCtrl = newCtrl;
		end
	endtask
	
	// Inputs
	reg [25:0] Imm26;
	reg [1:0] Ctrl;
	reg [7:0] passed;

	// Outputs
	wire [63:0] BusImm;

	// Instantiate the Unit Under Test (UUT)
	SignExtender uut (
		.BusImm(BusImm), 
		.Imm26(Imm26), 
		.Ctrl(Ctrl)
	);

	initial begin
		// Initialize Inputs
		Imm26 = 26'b0;
		Ctrl = 2'b00;
		passed = 8'b0;
		
		//Immediate Test
		stim(26'b01111111111111111111111111, 2'b00, Imm26, Ctrl); #10; passTest(BusImm, {52'b0, Imm26[21:10]}, "Immediate test", passed);
		stim(26'b01111111111111111111111111, 2'b00, Imm26, Ctrl); #10; passTest(BusImm, {52'b0, Imm26[21:10]}, "Immediate test", passed);
		
		//D test
		stim(26'b01111111111111111111111111, 2'b01, Imm26, Ctrl); #10; passTest(BusImm, {{55{Imm26[20]}}, Imm26[20:12]}, "D type Postive", passed);
		stim(26'b11111111111111111111111111, 2'b01, Imm26, Ctrl); #10; passTest(BusImm, {{55{Imm26[20]}}, Imm26[20:12]}, "D type Negative", passed);
		
		//B test
		stim(26'b01111111111111111111111111, 2'b10, Imm26, Ctrl); #10; passTest(BusImm, {{38{Imm26[25]}}, Imm26[25:0]}, "B type Postive", passed);
		stim(26'b11111111111111111111111111, 2'b10, Imm26, Ctrl); #10; passTest(BusImm, {{38{Imm26[25]}}, Imm26[25:0]}, "B type Negative", passed);
		
		//CB test
		stim(26'b01111111111111111111111111, 2'b11, Imm26, Ctrl); #10; passTest(BusImm, {{45{Imm26[23]}}, Imm26[23:5]}, "CB type Positive", passed);
		stim(26'b11111111111111111111111111, 2'b11, Imm26, Ctrl); #10; passTest(BusImm, {{45{Imm26[23]}}, Imm26[23:5]}, "CB type Negative", passed);
		#10;
		
		allPassed(passed, 8);
	end
      
endmodule

