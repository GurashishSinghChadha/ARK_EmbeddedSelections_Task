`timescale 1ps/1ps
module testbench;
  reg clk, reset, ped_request;
  wire [2:0] main, side;
  wire [3:0] timer;
  wire [3:0] state, next_state;
  wire pedestrian;

  traffic_light dut 
  (
    .clk(clk),
    .reset(reset),
    .ped_request(ped_request),
    .main(main),
    .side(side)
  );

  assign state = dut.state;
  assign next_state = dut.next_state;
  assign timer = dut.timer;
  assign pedestrian = dut.pedestrian;

  initial begin
    //to generate waveforms,
    $dumpfile("TrafficLight.vcd");
    $dumpvars(0, testbench);

    //to begin with,
    clk = 0;
    reset = 1;
    ped_request = 0;

    $display("Time | State | Next State| Timer | Main | Side | Pedestrian Request | Pedestrian Walking");
    /*Pedestrian request will show any active requests
    pedestrian walking signifies if the pedestrian may cross the road or not*/
    $monitor("%t | %b | %b | %d | %b | %b | %b | %b", $time, state, next_state, timer, main, side, ped_request, pedestrian);

    //Applying reset
    #5 reset = 0;

    //Simulating pedestrian button press after some time
    #20 ped_request = 1;
    #10 ped_request = 0;

    #580 ped_request = 1;
    #10 ped_request = 0;

    //Run simulation for a while
    #400 $finish;
  end

//Basic safety checks
  always @(negedge clk)
    begin
      if (!reset)
      begin
        //1. Both roads should never be green
        if (main == 3'b000 && side == 3'b000)
        begin
          $display("Both roads can't be green!");
          $finish;
        end
        
        //2. Unsafe Pedestrian Crossing
        if (pedestrian && (main != 3'b100 || side != 3'b100))
        begin
          $display("Unsafe Pedestrian Crossing!");
          $finish;
        end

        //3. No conflicting green and yellow
        if ((main == 3'b000 && side == 3'b010)||(main == 3'b010 && side == 3'b000))
        begin
          $display("Conflicting Green and Yellow signals!");
          $finish;
        end
      end 
    end
  always #5 clk = ~clk; //Clock generation
endmodule
