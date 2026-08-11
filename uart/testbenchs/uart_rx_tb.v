`include "../uart_rx.v"

module tb;

reg clk;
reg data;
reg reset_n;
wire [7:0] out;
wire ready;
integer i;

localparam stop_bits = 3;
localparam bits = 8;

uart_rx #(
  .bits (bits),
  .stop_bits (stop_bits),
  .baud_rate (10),
  .clock_freq (1000)
) dut (
  .clock      (clk),
  .data_in    (data),
  .reset_n    (reset_n),
  .data_out   (out),
  .data_ready (ready)
);

always begin
  #1 clk = ~clk;
end

task init;
  begin
    clk = 1'b0;
    data = 1'b1;
    reset_n = 1'b0;
  end
endtask

task reset_release;
  #10 reset_n = 1;
endtask

task send_byte(input [7:0] value);
  begin
    #200;
    data = 1'b0;
    #200;
    for (i = 0; i < bits; i=i+1) begin
      data = value[i];
      #200;
    end
    data = 1'b1;
    for (i = 0; i < stop_bits; i=i+1) begin
      #200;
    end
  end
endtask

initial begin
  $dumpfile("uart_rx.vcd");
  $dumpvars(0, tb);
  $monitor ("reset_n=%0b data=%b, clk=%0b, ready=%0b, out=%b", reset_n, data, clk, ready, out);
  init();
  reset_release();
  #10;
  send_byte(8'hFE);
  send_byte(8'hA7);
  send_byte(8'h99);
  $finish;
end


endmodule
