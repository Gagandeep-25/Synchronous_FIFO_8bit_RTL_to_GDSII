module fifo(
  input [7:0] data_in,
  input clk, rst, wr, rd,
  output empty, full,
  output reg [3:0] fifo_cnt,
  output reg [7:0] data_out
);

  reg [7:0] mem [0:7];

  reg [2:0] wr_ptr, rd_ptr;

  wire wr_en, rd_en;

  assign empty = (fifo_cnt == 0);
  assign full  = (fifo_cnt == 8);

  assign rd_en = rd && !empty;
  assign wr_en = wr && (!full || rd_en);

  always @(posedge clk) begin
    if(!rst) begin
      fifo_cnt <= 0;
    end
    else begin
      case({wr_en, rd_en})
        2'b10: fifo_cnt <= fifo_cnt + 1'b1;
        2'b01: fifo_cnt <= fifo_cnt - 1'b1;
        default: fifo_cnt <= fifo_cnt;
      endcase
    end
  end

  always @(posedge clk) begin
    if(!rst) begin
      wr_ptr <= 0;
      rd_ptr <= 0;
    end
    else begin
      if(wr_en) begin
        wr_ptr <= wr_ptr + 1'b1;
      end

      if(rd_en) begin
        rd_ptr <= rd_ptr + 1'b1;
      end
    end
  end

  always @(posedge clk) begin
    if(rst && wr_en) begin
      mem[wr_ptr] <= data_in;
    end
  end

  always @(posedge clk) begin
    if(!rst) begin
      data_out <= 0;
    end
    else if(rd_en) begin
      data_out <= mem[rd_ptr];
    end
  end

endmodule
