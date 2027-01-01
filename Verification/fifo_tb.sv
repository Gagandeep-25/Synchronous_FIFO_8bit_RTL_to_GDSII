`timescale 1ns/1ps

module fifo_tb;

  logic clk, rst, wr, rd;
  logic [7:0] data_in;
  logic [7:0] data_out;
  logic [3:0] fifo_cnt;
  logic empty, full;

  wire wr_en, rd_en;

  assign rd_en = rd && (fifo_cnt != 0);
  assign wr_en = wr && ((fifo_cnt != 8) || rd_en);

  logic [7:0] queue[$];
  logic [7:0] expected_data;

  int errors = 0;
  int reads_checked = 0;

  fifo dut(
    .clk      (clk),
    .rst      (rst),
    .wr       (wr),
    .rd       (rd),
    .data_in  (data_in),
    .data_out (data_out),
    .fifo_cnt (fifo_cnt),
    .full     (full),
    .empty    (empty)
  );

  initial clk = 0;

  always #5 clk = ~clk;

  default clocking cb @(posedge clk);
  endclocking

  function automatic void report_error(
    input string message
  );
    errors++;
    $error("Time = %0t | %s", $time, message);
  endfunction

  property reset;
    !rst |=> (dut.wr_ptr == 0 &&
              dut.rd_ptr == 0 &&
              fifo_cnt   == 0 &&
              data_out   == 0 &&
              !full && empty);
  endproperty

  RESET_CHECK: assert property(reset)
    else report_error("Reset failed");

  property fifo_full;
    disable iff(!rst)
    full == (fifo_cnt == 8);
  endproperty

  FULL_CHECK: assert property(fifo_full)
    else report_error("Incorrect full flag");

  property fifo_empty;
    disable iff(!rst)
    empty == (fifo_cnt == 0);
  endproperty

  EMPTY_CHECK: assert property(fifo_empty)
    else report_error("Incorrect empty flag");

  property count_range;
    disable iff(!rst)
    fifo_cnt <= 8;
  endproperty

  RANGE_CHECK: assert property(count_range)
    else report_error("Counter exceeded FIFO depth");

  property count_increment;
    disable iff(!rst)
    (wr_en && !rd_en) |=>
    (fifo_cnt == $past(fifo_cnt) + 1'b1);
  endproperty

  INCREMENT_CHECK: assert property(count_increment)
    else report_error("Counter increment failed");

  property count_decrement;
    disable iff(!rst)
    (rd_en && !wr_en) |=>
    (fifo_cnt == $past(fifo_cnt) - 1'b1);
  endproperty

  DECREMENT_CHECK: assert property(count_decrement)
    else report_error("Counter decrement failed");

  property count_stable;
    disable iff(!rst)
    (wr_en == rd_en) |=> $stable(fifo_cnt);
  endproperty

  COUNT_STABLE_CHECK: assert property(count_stable)
    else report_error("Counter changed unexpectedly");

  property write_pointer;
    disable iff(!rst)
    wr_en |=>
    (dut.wr_ptr == $past(dut.wr_ptr) + 3'd1);
  endproperty

  WR_PTR_CHECK: assert property(write_pointer)
    else report_error("Write pointer increment failed");

  property read_pointer;
    disable iff(!rst)
    rd_en |=>
    (dut.rd_ptr == $past(dut.rd_ptr) + 3'd1);
  endproperty

  RD_PTR_CHECK: assert property(read_pointer)
    else report_error("Read pointer increment failed");

  property write_pointer_stable;
    disable iff(!rst)
    !wr_en |=> $stable(dut.wr_ptr);
  endproperty

  WR_STABLE_CHECK: assert property(write_pointer_stable)
    else report_error("Write pointer changed illegally");

  property read_pointer_stable;
    disable iff(!rst)
    !rd_en |=> $stable(dut.rd_ptr);
  endproperty

  RD_STABLE_CHECK: assert property(read_pointer_stable)
    else report_error("Read pointer changed illegally");

  property overflow;
    disable iff(!rst)
    (full && wr && !rd) |=>
    (full &&
     $stable(fifo_cnt) &&
     $stable(dut.wr_ptr) &&
     $stable(dut.rd_ptr));
  endproperty

  OVERFLOW_CHECK: assert property(overflow)
    else report_error("Overflow protection failed");

  property underflow;
    disable iff(!rst)
    (empty && rd && !wr) |=>
    (empty &&
     $stable(fifo_cnt) &&
     $stable(dut.rd_ptr) &&
     $stable(data_out));
  endproperty

  UNDERFLOW_CHECK: assert property(underflow)
    else report_error("Underflow protection failed");

  property simultaneous_rw;
    disable iff(!rst)
    (wr && rd && !empty) |=>
    $stable(fifo_cnt);
  endproperty

  SIMULTANEOUS_CHECK: assert property(simultaneous_rw)
    else report_error("Simultaneous operation failed");

  property simultaneous_empty;
    disable iff(!rst)
    (empty && wr && rd) |=>
    (fifo_cnt == 1 &&
     $stable(dut.rd_ptr) &&
     $stable(data_out));
  endproperty

  EMPTY_RW_CHECK: assert property(simultaneous_empty)
    else report_error("Simultaneous operation at empty failed");

  property output_stable;
    disable iff(!rst)
    !rd_en |=> $stable(data_out);
  endproperty

  OUTPUT_CHECK: assert property(output_stable)
    else report_error("Data output changed without valid read");

  property unknown_check;
    disable iff(!rst)
    !$isunknown({full, empty, fifo_cnt,
                 dut.wr_ptr, dut.rd_ptr, data_out});
  endproperty

  UNKNOWN_CHECK: assert property(unknown_check)
    else report_error("Unknown X or Z detected");

  COVER_FULL: cover property(
    disable iff(!rst) full
  );

  COVER_EMPTY: cover property(
    disable iff(!rst) empty
  );

  COVER_OVERFLOW: cover property(
    disable iff(!rst) full && wr && !rd
  );

  COVER_UNDERFLOW: cover property(
    disable iff(!rst) empty && rd && !wr
  );

  COVER_SIMULTANEOUS: cover property(
    disable iff(!rst) wr && rd && !empty && !full
  );

  COVER_FULL_RW: cover property(
    disable iff(!rst) full && wr && rd
  );

  COVER_EMPTY_RW: cover property(
    disable iff(!rst) empty && wr && rd
  );

  COVER_WR_WRAP: cover property(
    disable iff(!rst)
    (dut.wr_ptr == 7 && wr_en) ##1
    (dut.wr_ptr == 0)
  );

  COVER_RD_WRAP: cover property(
    disable iff(!rst)
    (dut.rd_ptr == 7 && rd_en) ##1
    (dut.rd_ptr == 0)
  );

  always @(posedge clk) begin

    if(!rst) begin
      queue.delete();
    end

    else begin : scoreboard

      bit valid_read;
      bit valid_write;

      valid_read = rd && (queue.size() > 0);

      valid_write = wr &&
                    ((queue.size() < 8) || valid_read);

      if(valid_read) begin
        expected_data = queue.pop_front();
      end

      if(valid_write) begin
        queue.push_back(data_in);
      end

      #1;

      if(valid_read) begin

        reads_checked++;

        if(data_out !== expected_data) begin
          report_error(
            $sformatf("Data mismatch: Expected=%0h Actual=%0h",
                      expected_data, data_out)
          );
        end

      end

      if(fifo_cnt !== queue.size()) begin
        report_error(
          $sformatf("Count mismatch: Expected=%0d Actual=%0d",
                    queue.size(), fifo_cnt)
        );
      end

    end
  end

  task automatic drive(
    input logic write,
    input logic read,
    input logic [7:0] data
  );

    @(negedge clk);

    wr      = write;
    rd      = read;
    data_in = data;

  endtask

  initial begin

    rst     = 0;
    wr      = 0;
    rd      = 0;
    data_in = 0;

    repeat(2) @(negedge clk);
    rst = 1;

    repeat(3)
      drive(0, 1, 0);

    repeat(8)
      drive(1, 0, $urandom_range(255,0));

    repeat(3)
      drive(1, 0, $urandom_range(255,0));

    repeat(5)
      drive(1, 1, $urandom_range(255,0));

    repeat(4)
      drive(0, 1, 0);

    repeat(5)
      drive(1, 1, $urandom_range(255,0));

    repeat(4)
      drive(0, 1, 0);

    drive(1, 1, 8'hAB);

    drive(0, 1, 0);

    repeat(100) begin
      drive($urandom_range(1,0),
            $urandom_range(1,0),
            $urandom_range(255,0));
    end

    repeat(8)
      drive(0, 1, 0);

    drive(0, 0, 0);

    repeat(3) @(negedge clk);

    $display("================================");
    $display("    FIFO VERIFICATION REPORT    ");
    $display("================================");
    $display("Reads checked = %0d", reads_checked);
    $display("Errors        = %0d", errors);
    $display("================================");

    if(errors == 0)
      $display("TEST PASSED");
    else
      $fatal(1, "TEST FAILED");

    $finish;

  end

  initial begin
    $monitor("Time=%0t rst=%b wr=%b rd=%b data_in=%0h data_out=%0h count=%0d full=%b empty=%b wr_ptr=%0d rd_ptr=%0d",
             $time, rst, wr, rd, data_in, data_out,
             fifo_cnt, full, empty, dut.wr_ptr, dut.rd_ptr);
  end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, fifo_tb);
  end

endmodule
