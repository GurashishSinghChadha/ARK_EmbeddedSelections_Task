// 1 bit full adder.
module carry(A, B, Cin, S, Cout);
  input A, B, Cin;
  output S, Cout;

  assign S = A ^ B ^ Cin;
  assign Cout = (A & B) | (B & Cin) | (A & Cin);
endmodule

//complete 8-bit adder-subtractor using 1-bit full adders
module adder8bit(A, B, Cin, mode, S, Cout, overflow);
  input [7:0] A, B;
  input Cin;
  input mode; //mode = 0 for addition, mode = 1 for subtraction
  output [7:0] S;
  output Cout;
  output overflow;
 
  wire [7:0] C; //Internal carry wires and their variables  
  wire [7:0] B_new; //Modified B input based on mode
  wire initial_carry; //Initial carry for subtraction

  assign B_new = B ^ {8{mode}}; 
  //Inverts all bits of B if mode is 1, otherwise keeps B unchanged
  assign initial_carry = mode ? 1'b1 : Cin; 
  /*initial_carry for subtraction(we can treat it as A + ~B + 1 in two's complement) is 1
  for addition is Cin*/

  //Instantiating 8 copies of a full adder
  carry B0(A[0], B_new[0], initial_carry, S[0], C[0]);
  carry B1(A[1], B_new[1], C[0], S[1], C[1]);
  carry B2(A[2], B_new[2], C[1], S[2], C[2]);
  carry B3(A[3], B_new[3], C[2], S[3], C[3]);
  carry B4(A[4], B_new[4], C[3], S[4], C[4]);
  carry B5(A[5], B_new[5], C[4], S[5], C[5]);
  carry B6(A[6], B_new[6], C[5], S[6], C[6]);
  carry B7(A[7], B_new[7], C[6], S[7], C[7]);

  assign Cout = C[7]; //Final carry out
  assign overflow = (A[7] & B_new[7] & ~S[7]) | (~A[7] & ~B_new[7] & S[7]); 
  //Overflow occurs if the final value is not between the range of -128 to 127
endmodule
