`include "../uart_tx.v"

module tb;

reg clk;
reg [7:0] data;
reg reset_n;
wire out;
reg fifo_empty;
wire pop_fifo;
integer i;

localparam stop_bits = 3;
localparam bits = 8;

uart_tx #(
  .bits (bits),
  .stop_bits (stop_bits),
  .baud_rate (10),
  .clock_freq (1000)
) dut (
  .clock      (clk),
  .data_in    (data),
  .reset_n    (reset_n),
  .data_out   (out),
  .fifo_empty (fifo_empty),
  .pop_fifo   (pop_fifo)
);

always begin
  #1 clk = ~clk;
end

always @ (posedge pop_fifo) begin
  fifo_empty = 1'b1;
end

task init;
  begin
    clk = 1'b0;
    reset_n = 1'b0;
    data = 8'hFF;
    fifo_empty = 1'b1;
  end
endtask

task reset_release;
  #10 reset_n = 1;
endtask

task send_byte(input [7:0] value);
  begin
    data = value;
    fifo_empty = 1'b0;
    #200;
    for (i = 0; i < bits; i=i+1) begin
      #200;
    end
    for (i = 0; i < stop_bits; i=i+1) begin
      #200;
    end
  end
endtask

initial begin
  $dumpfile("uart_tx.vcd");
  $dumpvars(0, tb);
  $monitor ("reset_n=%0b data=%b, clk=%0b, pop_fifo=%0b, out=%0b", reset_n, data, clk, pop_fifo, out);
  init();
  reset_release();
  #10;
  send_byte(8'hFE);
  send_byte(8'hA7);
  send_byte(8'h99);
  $finish;
end


endmodule
