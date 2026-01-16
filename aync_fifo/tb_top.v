`include "top.v"

`timescale 1ns/1ps

module tb_top;

    // Parameters
    parameter DATA_WIDTH = 8;
    parameter DEPTH = 64;

    // DUT signals
    reg  wclk, rclk;
    reg  wrst, rrst;
    reg  w_en, r_en;
    reg  [DATA_WIDTH-1:0] data_in;
    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    // Instantiate DUT
    asynchronous_fifo #(
        .DEPTH(DEPTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .wclk(wclk),
        .wrst(wrst),
        .rclk(rclk),
        .rrst(rrst),
        .w_en(w_en),
        .r_en(r_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // -------------------------
    // Clock Generation
    // -------------------------
    initial begin
        wclk = 0;
        forever #5 wclk = ~wclk;   // 100 MHz
    end

    initial begin
        rclk = 0;
        forever #7 rclk = ~rclk;   // ~71 MHz (asynchronous)
    end

    // -------------------------
    // Stimulus
    // -------------------------
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_top);
        // Default values
        wrst = 0;
        rrst = 0;
        w_en = 0;
        r_en = 0;
        data_in = 0;

        // -------------------------
        // TIME 1
        // -------------------------
        @(posedge rclk);
        rrst = 1;
        wrst = 1;

        @(posedge rclk);
        $display("TIME 1");
        $display("full  = %b", full);
        $display("empty = %b", empty);

        // -------------------------
        // TIME 2
        // -------------------------
        @(posedge rclk);
        @(posedge rclk);
        rrst = 0;
        wrst = 0;
        w_en = 1;
        r_en = 0;
        data_in = 8'd10;

        @(posedge rclk);
        
        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        $display("TIME 1.5");
        $display("full  = %b", full);
        $display("empty = %b", empty);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);
        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);

        data_in = 8'd10;
        @(posedge rclk);
        data_in = 8'd10;
        @(posedge rclk);

        @(posedge rclk);
        $display("TIME 2");
        $display("full  = %b", full);
        $display("empty = %b", empty);

        // -------------------------
        // TIME 3
        // -------------------------
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);

        w_en = 0;

        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        $display("TIME 3");
        $display("full  = %b", full);
        $display("empty = %b", empty);

        // -------------------------
        // TIME 4
        // -------------------------
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        r_en = 1;

        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);

        $display("TIME 4");
        $display("full  = %b", full);
        $display("empty = %b", empty);
        $display("data_out = %d", data_out);

        // -------------------------
        // TIME 5
        // -------------------------
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        r_en = 0;

        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        $display("TIME 5");
        $display("full  = %b", full);
        $display("empty = %b", empty);

        // End simulation
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);
        @(posedge rclk);

        #50
        $finish;
    end

endmodule

