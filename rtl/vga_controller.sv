module vga_controller #(
    parameter int DISP_WIDTH  = 640,
    parameter int VGA_WIDTH   = 800,
    parameter int DISP_HEIGHT = 480,
    parameter int VGA_HEIGHT  = 525
) (
    input logic pix_clk,  // MUST BE ~25MHz
    input logic pix_rst,
    input logic rd_data,

    output logic       h_sync,
    output logic       v_sync,
    output logic [3:0] vga_r,
    output logic [3:0] vga_g,
    output logic [3:0] vga_b
);

  typedef enum logic [1:0] {
    SYNC = 2'b00,
    F_PORCH = 2'b01,
    DISP = 2'b10,
    B_PORCH = 2'b11
  } state_t;

  logic [9:0] h_cnt;
  state_t h_state;

  logic [9:0] v_cnt;
  state_t v_state;


  always_ff @(posedge pix_clk or posedge pix_rst) begin
    if (pix_rst) begin
      h_cnt   <= 10'd0;
      v_cnt   <= 10'd0;
      h_state <= SYNC;
      v_state <= SYNC;
    end else begin
      if (h_cnt < 96) h_state <= SYNC;
      else if (h_cnt < 144) h_state <= F_PORCH;
      else if (h_cnt < 784) h_state <= DISP;
      else h_state <= B_PORCH;

      if (v_cnt < 2) v_state <= SYNC;
      else if (v_cnt < 35) v_state <= F_PORCH;
      else if (v_cnt < 515) v_state <= DISP;
      else v_state <= B_PORCH;

      if (h_cnt >= VGA_WIDTH - 1) begin
        h_cnt <= 10'd0;
        v_cnt <= (v_cnt >= VGA_HEIGHT - 1) ? 10'd0 : v_cnt + 1;
      end else begin
        h_cnt <= h_cnt + 1;
      end

    end
  end

  always_ff @(posedge pix_clk or posedge pix_rst) begin
    if (pix_rst) begin
      h_sync <= 1'b0;
      v_sync <= 1'b0;
      vga_r  <= 4'h0;
      vga_g  <= 4'h0;
      vga_b  <= 4'h0;
    end else begin
      vga_r <= 4'h0;
      vga_g <= 4'h0;
      vga_b <= 4'h0;

      case (h_state)
        SYNC: h_sync <= 1'b0;
        default: h_sync <= 1'b1;
      endcase

      case (v_state)
        SYNC: v_sync <= 1'b0;
        default: v_sync <= 1'b1;
      endcase

      if (h_state == DISP && v_state == DISP) begin
        if (rd_data) begin
          vga_r <= 4'hF;
          vga_g <= 4'hF;
          vga_b <= 4'hF;
        end
      end
    end
  end

endmodule
