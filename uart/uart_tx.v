module uart_tx #(
  parameter integer bits = 8,
  parameter integer stop_bits = 1,
  parameter integer baud_rate = 9600,
  parameter integer clock_freq = 50_000_000
) (
  input wire clock,
  input wire [bits-1:0] data_in,
  input wire reset_n,
  input wire fifo_empty,
  output reg data_out,
  output reg pop_fifo
);

localparam integer PERIOD = clock_freq / baud_rate;

localparam s_IDLE      = 2'd0;
localparam s_START     = 2'd1;
localparam s_SEND      = 2'd2;
localparam s_STOP      = 2'd3;

reg [$clog2(PERIOD+1)-1:0] period_counter;
reg [$clog2(bits):0] sent_counter;
reg [$clog2(stop_bits)+1:0] stop_counter;
reg p_counter_en;

reg [1:0] s_current;

always @ (posedge clock or negedge reset_n) begin
  if (!reset_n) begin
    s_current      <= s_IDLE;
    period_counter <= 'd0;
    stop_counter   <= 'd0;
    sent_counter   <= 'd0;
    p_counter_en   <= 1'b0;
    pop_fifo       <= 1'b0;
    data_out       <= 1'b1;
  end else begin

    if (p_counter_en) begin
      period_counter <= period_counter + 1;
    end

    case(s_current)

    s_IDLE: begin 
      pop_fifo <= 1'b0;
      if (!fifo_empty) begin
        period_counter <= 'd0;
        p_counter_en   <= 1'b1;
        data_out       <= 1'b0;
        s_current      <= s_START;
      end
    end

    s_START: begin
      if (period_counter == PERIOD-1) begin
        period_counter   <= 'd0;
        sent_counter     <= 'd0;
        stop_counter     <= 'd0;
        s_current        <= s_SEND;
      end
    end

    s_SEND: begin
      if (sent_counter == bits) begin
        s_current <= s_STOP;
        data_out  <= 1'b1;
      end else if (period_counter == 0) begin
        data_out     <= data_in[sent_counter];
        sent_counter <= sent_counter + 1;
      end else if (period_counter == PERIOD-1) begin
        period_counter <= 'd0;
      end
    end

    s_STOP: begin
      data_out <= 1'b1;
      if (stop_counter == stop_bits &&
          period_counter == PERIOD-1)  begin
        period_counter   <= 'd0;
        sent_counter     <= 'd0;
        p_counter_en     <= 1'b0;
        stop_counter     <= 'd0;
        pop_fifo         <= 1'b1;
        s_current        <= s_IDLE;
      end else if (period_counter == PERIOD-1) begin
        stop_counter   <= stop_counter + 1;
        period_counter <= 'd0;
      end
    end

    default: begin

    end
  endcase

end

end

endmodule
