module traffic_light(clk, reset, ped_request, main, side);
  input clk, reset, ped_request;
  output reg [2:0] main, side;
  reg [3:0] timer;
  reg [3:0] state, next_state;
  reg pedestrian, ped_store;

  //defining lights
  localparam green = 3'b000;
  localparam yellow = 3'b010;
  localparam red = 3'b100;

  //defining states
  localparam S0 = 4'b0000;
  localparam S1 = 4'b0001;
  localparam S2 = 4'b0010;
  localparam S3 = 4'b0011;
  localparam S4 = 4'b0100;

  //defining timer values
  localparam Tgreen = 15;       //green lights last 15 time units
  localparam Tyellowred = 5;    //yellow lights and pedestrian cross last 5 time units

  //state transition logic
  always @(*) 
  begin
    next_state = state;
    case (state)
      S0: 
      begin
        if (timer == Tgreen - 1)
        begin
          next_state = S1;
        end
      end
      S1: 
      begin
        if (timer == Tyellowred - 1)
        begin
          next_state = S2;
        end
      end
      S2: 
      begin
        if (timer == Tgreen - 1)
        begin 
          next_state = S3;
        end
      end
      S3: 
      begin
        if (timer == Tyellowred - 1) 
        begin
          if (ped_store || ped_request)
          begin
            next_state = S4;
          end
          else
          begin
            next_state = S0;
          end
        end
      end
      S4: 
      begin
        if (timer == Tyellowred - 1)
        begin 
          next_state = S0;
        end
      end
      default:
      begin 
        next_state = S0; //Default state
      end
    endcase
  end

  //setting the reset condition, and state transition
  always @(posedge clk or posedge reset) 
  begin
    if (reset) 
    begin
      state <= S0;
      ped_store <= 0;
      timer <= 0;
    end 
    else
    begin
      state <= next_state;

      //Timer resets when state changes
      if (state != next_state)
      begin
        timer <= 0;
      end
      else
      begin
        timer <= timer + 1;
      end

      //To store pedestrian request
      if (state == S3 && timer == Tyellowred - 1 && (ped_store || ped_request))
      begin
        ped_store <= 0;
      end

      else if (ped_request)
      begin
        ped_store <= 1;
      end
    end 
  end

  //Moore output logic
  always @(*)
  begin
    //Default
    main = red;
    side = red;
    pedestrian = 1'b0;

    case (state)
      S0:
      begin
        main = green;
        side = red;
      end

      S1:
      begin
        main = yellow;
        side = red;
      end

      S2:
      begin
        main = red;
        side = green;
      end

      S3:
      begin
        main = red;
        side = yellow;
      end

      S4:
      begin
        main = red;
        side = red;
        pedestrian = 1'b1;
      end
      
      default:
      begin
        main = red;
        side = red;
        pedestrian = 1'b0;
      end
    endcase
  end

endmodule
