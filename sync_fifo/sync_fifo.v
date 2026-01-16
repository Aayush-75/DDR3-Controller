module sync_fifo 
(
    input rst,
    input clk,
    input wr_en,
    input rd_en,
    input [WIDTH - 1:0]din,
    output reg [WIDTH - 1:0]dout
);

    parameter DEPTH = 512;
    parameter WIDTH = 128;

    localparam PTR_W = $clog2(DEPTH);
    reg [PTR_W:0] wptr, rptr;  
    reg [WIDTH - 1:0]fifo_mem[0:DEPTH - 1];
    
    wire full;
    wire empty;

    assign full  = (wptr[PTR_W] != rptr[PTR_W]) && (wptr[PTR_W-1:0] == rptr[PTR_W-1:0]);
    assign empty = (wptr == rptr);
    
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


