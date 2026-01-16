`include "fifo.v"
`include "synchronizer.v"
`include "wptr.v"
`include "rptr.v"

module async_fifo(
    input wclk, 
    input rclk, 
    output reg full_led_indicator, empty_led_indicator
);

    reg wrst=1,rrst=1,w_en=0,r_en=0;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;

    wire full;
    wire empty;

    reg [22:0]counter = 0;
    reg count_tick=0;
    reg [4:0]tick_counter=0;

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


    always@(posedge wclk)
    begin
        full_led_indicator = full;
        empty_led_indicator = empty;
        if(tick_counter == 1)
            begin
                rrst = 1;
                wrst = 1;
                                
            end
        else if(tick_counter == 2)
            begin
                rrst = 0;
                wrst = 0;
                w_en = 1;
                r_en = 0;
                data_in = 10;
                                
            end
        else if(tick_counter == 3)
            begin
                w_en = 0;
                                
            end
        else if(tick_counter == 4)
            begin 
                r_en = 1;
                                
            end
        else if(tick_counter == 5)
            begin 
                r_en = 0;
                                
            end           
    end

    always@(posedge wclk)
    begin
        if(counter == 23'd8388607)
            begin
                count_tick = 1;
                tick_counter = tick_counter + 1;
                counter = 0;
            end
        
        else
            begin
                counter = counter + 1;
            end
    end

endmodule
