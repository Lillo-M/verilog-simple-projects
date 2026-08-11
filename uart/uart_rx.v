module uart_rx #(
  parameter integer bits = 8,
  parameter integer stop_bits = 1,
  parameter integer baud_rate = 9600,
  parameter integer clock_freq = 50_000_000
) (
  input wire clock,
  input wire data_in,
  input wire reset_n,
  output reg [bits-1:0] data_out,
  output reg data_ready
);

localparam integer PERIOD = clock_freq / baud_rate;
localparam integer START_DELAY = PERIOD + PERIOD / 2;

localparam s_IDLE      = 2'd0;
localparam s_START     = 2'd1;
localparam s_RECEIVE   = 2'd2;
localparam s_STOP      = 2'd3;

reg [$clog2(START_DELAY+1)-1:0] period_counter;
reg [$clog2(bits):0] received_counter;
reg [$clog2(stop_bits)+1:0] stop_counter;
reg p_counter_en;

reg [1:0] s_current;

always @ (posedge clock or negedge reset_n) begin
  if (!reset_n) begin
    s_current        <= s_IDLE;
    period_counter   <= 'd0;
    stop_counter     <= 'd0;
    received_counter <= 'd0;
    p_counter_en     <= 1'b0;
    data_ready       <= 1'b0;
  end else begin

    if (p_counter_en) begin
      period_counter <= period_counter + 1;
    end

    case(s_current)

      s_IDLE: begin 
      data_ready <= 1'b0;
      if (!data_in) begin
        period_counter <= 'd0;
        p_counter_en   <= 1'b1;
        s_current      <= s_START;
      end
    end

    s_START: begin
      if (period_counter == START_DELAY-1) begin
        period_counter   <= 'd0;
        received_counter <= 'd0;
        stop_counter     <= 'd0;
        s_current        <= s_RECEIVE;
      end
    end

    s_RECEIVE: begin
      if (received_counter == bits) begin
        s_current <= s_STOP;
      end else if (period_counter == 0) begin
        data_out         <= {data_in, data_out[bits-1:1]};
        received_counter <= received_counter + 1;
      end else if (period_counter == PERIOD-1) begin
        period_counter <= 'd0;
      end
    end

    s_STOP: begin
      if (period_counter == PERIOD-1) begin
        if (data_in) begin
          stop_counter   <= stop_counter + 1;
        end else begin
          period_counter   <= 'd0;
          received_counter <= 'd0;
          stop_counter     <= 'd0;
          p_counter_en     <= 1'b0;
          data_ready       <= 1'b0;
          s_current        <= s_IDLE;
        end
        period_counter <= 'd0;
      end else if (stop_counter == stop_bits) begin
        period_counter   <= 'd0;
        received_counter <= 'd0;
        p_counter_en     <= 1'b0;
        stop_counter     <= 'd0;
        data_ready       <= 1'b1;
        s_current        <= s_IDLE;
      end
    end

    default: begin

    end
  endcase

end

end

endmodule
