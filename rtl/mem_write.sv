module mem_write #(
    parameter int SCREEN_WIDTH,
    parameter int SCREEN_HEIGHT,
    parameter int DEPTH         = SCREEN_WIDTH * SCREEN_HEIGHT
) (
    input  logic                     clk,
    input  logic                     rst,
    input  logic                     valid_in,
    output logic [$clog2(DEPTH)-1:0] wr_addr
);

  localparam int AW = $clog2(DEPTH);

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_addr <= AW'(SCREEN_WIDTH);
    end else if (valid_in) begin
      wr_addr <= (wr_addr == AW'(DEPTH - 1)) ? '0 : wr_addr + 1'b1;
    end
  end
endmodule
