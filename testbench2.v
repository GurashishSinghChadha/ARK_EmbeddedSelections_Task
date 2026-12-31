module testbench;
  reg signed [7:0] A, B;
  reg Cin, mode;
  wire signed [7:0] S;
  wire Cout, overflow;

  adder8bit dut (A, B, Cin, mode, S, Cout, overflow);

  initial begin;
    $dumpfile("8BitAdderSubtractor.vcd"); //creates simulation file
    $dumpvars(0, testbench); //dump all variables in testbench
    $display("Op | A | B | Cin | Mode | S | Cout | Overflow");
    $display("-----------------------------------------------");
    $display("-----------------Directed Tests----------------");

    $monitor("%b | %d | %d | %b | %b | %d | %b | %b", mode, A, B, Cin, mode, S, Cout, overflow);
    //Directed Test 1
    A = 8'd0;
    B = 8'd0;
    Cin = 1'b0;
    mode = 1'b0; // Addition
    #10;

    //Directed Test 2
    A = 8'd255;
    B = 8'd1;
    Cin = 1'b0;
    mode = 1'b0; // Addition
    #10;

    //Directed Test 3
    A = 8'd127;
    B = 8'd1;
    Cin = 1'b0;
    mode = 1'b0; // Addition
    #10;

    //Directed Test 4
    A = 8'd128; //this is consider -128 due to signed representation
    B = 8'd1;
    Cin = 1'b0;
    mode = 1'b1; // Subtraction
    #10;
    
    $display("------------------Random Tests-----------------");
    for (integer i = 0; i < 10; i = i + 1) 
    begin
      A = $random % 256; // Generates random 8-bit signed number
      B = $random % 256; 
      Cin = $random % 2; // Generates either 0 or 1
      mode = $random % 2;
      #10;
    end
    
    $finish;
    end
endmodule
