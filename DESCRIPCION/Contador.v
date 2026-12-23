// Lab 1, temporizador de cuenta atras para el simulador HDLsim
// https://hdlsim.uv.es/

`timescale 1ms/1ms

module contador(
  input clk,
  input [2:0] key,
  output [1:0] led,
  output [6:0] hex0,
  output [6:0] hex1
);


reg [7:0] cuenta; // lleva la cuenta que se muestra en los displays
reg [8:0] contclk; // contador para contar 500 ciclos de clk500Hz (1 segundo)
reg [8:0] prescaler; //div ratio

reg led_out;

wire reset, prog, start_stop; // declaradas explícitamente (LibreLane usa `default_nettype none)

assign reset=key[0];
assign prog=key[1];
assign start_stop=key[2];

assign led[0]=led_out;
assign led[1]=cuenta==0;

assign hex0=dec7seg(cuenta[3:0]);
assign hex1=dec7seg(cuenta[7:4]);

reg [2:0] estado;
localparam PARADO = 3'b000, PARADO_LISTO = 3'b001, CORRIENDO_LISTO = 3'b101 , PARADO_SUMANDO = 3'b010, CORRIENDO = 3'b100, SUMANDO = 3'b110;
// La descripcion va aqui

always @(posedge clk, negedge reset)
begin
  if (reset==1'b0) begin
    estado <= PARADO_LISTO;
  end
  else if (estado == PARADO) begin
    if (start_stop == 1) begin
      estado <= PARADO_LISTO;
    end
    else estado <= PARADO;
    if (prog == 1'b0) begin
      estado <= PARADO_SUMANDO;
    end
  end

  else if (estado == PARADO_SUMANDO) begin
    if (prog == 1'b0) begin
      estado <= PARADO_SUMANDO;
    end
    else estado <= PARADO;
  end

  else if (estado == PARADO_LISTO) begin
    if (start_stop == 0) begin
      estado <= CORRIENDO;
    end
    else estado <= PARADO_LISTO;
    if (prog == 1'b0) begin
      estado <= PARADO_SUMANDO;
    end
  end

  else if (estado == CORRIENDO) begin
    if (start_stop == 1) begin
      estado <= CORRIENDO_LISTO;
    end
    else estado <= CORRIENDO;
    if (prog == 1'b0) begin
      estado <= SUMANDO;
    end
    if (cuenta==0 && contclk==0) begin
      estado <= PARADO;
    end
  end

  else if (estado == CORRIENDO_LISTO) begin
    if (start_stop == 0) begin
      estado <= PARADO;
    end
    else estado <= CORRIENDO_LISTO;
    if (prog == 1'b0) begin
      estado <= SUMANDO;
    end
    else estado <= CORRIENDO_LISTO;
    if (cuenta==0 && contclk == 0) begin
      estado <= PARADO;
    end
    else estado <= CORRIENDO_LISTO;
  end
  else if (estado == SUMANDO) begin
    if (prog == 1'b0) estado <= SUMANDO;
    else estado <= CORRIENDO;
  end
  else estado <= PARADO;
end



always @(posedge clk, negedge reset)
begin
    if (reset==1'b0) begin
      cuenta <= 8'b0000000;
      contclk <= 1;
      led_out <=1'b0;
    end
    else if (contclk != 0) begin
      if (estado == CORRIENDO || estado == CORRIENDO_LISTO) begin
        contclk <= contclk - 1;
      end
      else if (estado == SUMANDO || estado == PARADO_SUMANDO) begin
        contclk <= contclk + 1;
      end
      else begin
        contclk <= contclk;
      end
    end
    else begin
      led_out <= ~led_out;
      if (estado == CORRIENDO || estado == CORRIENDO_LISTO) begin
        if (cuenta != 0) begin
          cuenta <= cuenta - 1;
          contclk <= 499;
        end
      end
      else if (estado == SUMANDO || estado == PARADO_SUMANDO) begin
        cuenta <= cuenta + 1;
        contclk <= 450;
      end
    end
end



 
function [6:0] dec7seg(input [3:0] val);
  begin
    case (val)
      0: dec7seg=7'b1000000;
      1: dec7seg=7'b1111001;
      2: dec7seg=7'b0100100;
      3: dec7seg=7'b0110000;
      4: dec7seg=7'b0011001;
      5: dec7seg=7'b0010010;
      6: dec7seg=7'b0000010;
      7: dec7seg=7'b1111000;
      8: dec7seg=7'b0000000;
      9: dec7seg=7'b0011000;
      10: dec7seg=7'b0001000;
      11: dec7seg=7'b0000011;
      12: dec7seg=7'b1000110;
      13: dec7seg=7'b0100001;
      14: dec7seg=7'b0000110;
      15: dec7seg=7'b0001110;
      default: dec7seg=7'b1111111;
    endcase
  end
endfunction

endmodule
