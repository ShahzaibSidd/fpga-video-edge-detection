module frame_buffer #(
    parameter int DEPTH
) (
    input logic                     wr_clk,
    input logic                     wr_en,
    input logic [$clog2(DEPTH)-1:0] wr_addr,
    input logic                     wr_data,

    input  logic                     rd_clk,
    input  logic [$clog2(DEPTH)-1:0] rd_addr,
    output logic                     rd_data
);

  (* ramstyle = "M9K" *) logic mem[DEPTH];

  always_ff @(posedge wr_clk) begin
    if (wr_en) begin
      mem[wr_addr] <= wr_data;
    end
  end


  always_ff @(posedge rd_clk) begin
    rd_data <= mem[rd_addr];
  end

endmodule
