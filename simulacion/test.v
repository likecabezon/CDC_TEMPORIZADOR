`timescale 1ns/10ps

module tb_contador;

  
  reg clk;
  reg [2:0] key;

  wire [1:0] led;
  wire [6:0] hex0;
  wire [6:0] hex1;

  
  contador Dut (
    clk,
    key,
    led,
    hex0,
    hex1
  );

  initial clk = 0;
  always begin
    #2 clk = 1;
    #2 clk = 0;
  end


  initial begin
    // Setup VCD waveform dumping for HDLsim / GTKWave
    $sdf_annotate("delays.sdf", tb_contador.Dut,,"sdf.log","MAXIMUM"); // Añadido
    $monitor("t=%6.3f keys=%d hex0=%d hex1=%d",$realtime, key,hex0,hex1);
    $dumpfile("contador.vcd");
    $dumpvars();
    

    // 
    clk = 0;
    key = 3'b111;

    // Reset 
    #100;
    key[0] = 0;
    #200;
    key[0] = 1; 
    #200;

    
    key[1] = 0;
    #40000;       
    key[1] = 1; 
    #500;

    key[1] = 0; 
    #1500;
    key[1] = 1;
    #500;

    
    key[2] = 0;
    #100;
    key[2] = 1;
    #200;

    
    #80000;

    
    $finish;
  end

endmodule