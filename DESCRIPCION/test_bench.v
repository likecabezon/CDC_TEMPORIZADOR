`timescale 1ms/1ms

module tb_contador;

  
  reg clk;
  reg [2:0] key;

  wire [1:0] led;
  wire [6:0] hex0;
  wire [6:0] hex1;

  
  contador Dut (
    .clk(clk),
    .key(key),
    .led(led),
    .hex0(hex0),
    .hex1(hex1)
  );

  initial clk = 0;
  always begin
    #1 clk = 1;
    #1 clk = 0;
  end


  initial begin
    // Setup VCD waveform dumping for HDLsim / GTKWave
    $dumpfile("contador.vcd");
    $dumpvars();
    

    // 
    clk = 0;
    key = 3'b111;

    // Reset 
    #10;
    key[0] = 0;
    #20;
    key[0] = 1; 
    #20;

    
    key[1] = 0;
    #400;       
    key[1] = 1; 
    #50;

    key[1] = 0; 
    #150;
    key[1] = 1;
    #50;

    
    key[2] = 0;
    #10;
    key[2] = 1;
    #20;

    
    #8000;

    
    $finish;
  end

endmodule