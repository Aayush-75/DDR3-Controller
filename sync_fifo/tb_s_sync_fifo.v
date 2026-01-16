module tb_s_sync_fifo 
(
    
    input clk,
    output reg full_led_indicator,
    output reg empty_led_indicator
);


    reg [WIDTH - 1:0]dout;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [WIDTH - 1:0]din;

    parameter DEPTH = 8;
    parameter WIDTH = 8;

    localparam PTR_W = $clog2(DEPTH);
    reg [PTR_W:0] wptr, rptr;  
    reg [WIDTH - 1:0]fifo_mem[0:DEPTH - 1];
    
    wire full;
    wire empty;

    reg [22:0]counter = 0;
    reg count_tick=0;
    reg [4:0]tick_counter=0;

    assign full  = (wptr[PTR_W] != rptr[PTR_W]) && (wptr[PTR_W-1:0] == rptr[PTR_W-1:0]);
    assign empty = (wptr == rptr);

    always@(posedge clk)
        
    begin
        full_led_indicator = full;
        empty_led_indicator = empty;
        if(tick_counter == 1)
            begin
                rst = 1;
            end
        else if(tick_counter == 2)
            begin
                rst = 0;
                wr_en = 1;
                din = 10;
            end
        else if(tick_counter == 3)
            begin
                wr_en = 0;
            end
        else if(tick_counter == 4)
            begin 
                rd_en = 1;
            end
        else if(tick_counter == 5)
            begin 
                rd_en = 0;
            end           
    end

    always@(posedge clk)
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

    
    always@(posedge clk) begin
        if(rst)
            wptr <= 0;
        else if(wr_en && !full) begin
            fifo_mem[wptr[PTR_W-1:0]] <= din;
            wptr <= wptr + 1;
        end
    end


    always@(posedge clk) begin
        if(rst) begin
            rptr <= 0;
            dout <= 0;
        end
        else if(rd_en && !empty) begin
            dout <= fifo_mem[rptr[PTR_W-1:0]];
            rptr <= rptr + 1;
        end
    end 

endmodule
