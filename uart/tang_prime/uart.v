`include "../uart_rx.v"
`include "../uart_tx.v"

module uart (
  input wire clock,
  input wire rx,
  output wire tx,
);

reg  [7:0] data;
wire [7:0] rx_out;
reg is_empty = 1'b1;
reg reset_n = 1'b1;
wire pop_fifo;
wire data_ready;

uart_rx #(
  .bits       (8),
  .stop_bits  (1),
  .baud_rate  (9600),
  .clock_freq (27_000_000)
) rx_mod (
  .clock      (clock),
  .data_in    (rx),
  .reset_n    (reset_n),
  .data_out   (rx_out),
  .data_ready (data_ready)
);

always @ (posedge data_ready) begin
  data <= rx_out;
  is_empty <= 1'b0;
end

uart_tx #(
  .bits (8),
  .stop_bits (1),
  .baud_rate (9600),
  .clock_freq (27_000_000)
) tx_mod (
  .clock      (clock),
  .data_in    (data),
  .reset_n    (reset_n),
  .data_out   (tx),
  .fifo_empty (is_empty),
  .pop_fifo   (pop_fifo)
);

always @ (posedge pop_fifo) begin
  is_empty <= 1'b1;
end


endmodule
