`include "fifo.v"
`include "synchronizer.v"
`include "wptr.v"
`include "rptr.v"

module asynchronous_fifo(
    input wclk, wrst,
    input rclk, rrst,
    input w_en, r_en,
    input [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out,
    output wire full, empty
);

    parameter DEPTH=8;
    parameter DATA_WIDTH=8;
  
    parameter PTR_WIDTH = $clog2(DEPTH);
    
    wire [PTR_WIDTH:0] g_wptr_sync, g_rptr_sync;
    wire [PTR_WIDTH:0] b_wptr, b_rptr;
    wire [PTR_WIDTH:0] g_wptr, g_rptr;

    wire [PTR_WIDTH-1:0] waddr, raddr;

   synchronizer #(PTR_WIDTH) sync_wptr (rclk, rrst, g_wptr, g_wptr_sync); 
   synchronizer #(PTR_WIDTH) sync_rptr (wclk, wrst, g_rptr, g_rptr_sync);

    wptr #(PTR_WIDTH) wptr_h(wclk, wrst, w_en,g_rptr_sync,b_wptr,g_wptr,full);
    rptr #(PTR_WIDTH) rptr_h(rclk, rrst, r_en,g_wptr_sync,b_rptr,g_rptr,empty);
    fifo fifom(wclk, w_en, rclk, r_en,b_wptr, b_rptr, data_in,full,empty, data_out);

endmodule
