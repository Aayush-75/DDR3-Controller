module tb_sync_fifo;

    parameter DEPTH = 8;
    parameter WIDTH = 128;

    reg rst;
    reg clk;
    reg wr_en;
    reg rd_en;
    reg [WIDTH-1:0] din;
    wire [WIDTH-1:0] dout;
    wire full;
    wire empty;

    sync_fifo #(
        .DEPTH(DEPTH),
        .WIDTH(WIDTH)
    ) uut (
        .rst(rst),
        .clk(clk),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_sync_fifo);

        rst = 1;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        #10
        rst = 0;
        #10

        wr_en = 1;
        rd_en = 0;

        repeat(DEPTH) begin
            din = $random;
            @(posedge clk);
        end

        din = $random;
        @(posedge clk);
        wr_en = 0;
        #10

        #10
        $finish;
    end

endmodule   