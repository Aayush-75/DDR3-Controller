`include "top.v"
`include "UART_RX.v"
`include "UART_TX.v"

module tb_s_uart_to_pkt (
    input wire clk,           // System clock (100 MHz)
    input wire uart_rxd,      // UART RX input - Connect to FTDI TX
    output wire uart_txd      // UART TX output - Connect to FTDI RX
);

    //==========================================================================
    // UART RX Signals
    //==========================================================================
    wire rx_data_valid;
    wire [7:0] rx_data;
    
    //==========================================================================
    // UART TX Signals
    //==========================================================================
    reg tx_data_valid;
    reg [7:0] tx_data;
    wire tx_active;
    wire tx_done;
    
    //==========================================================================
    // FIFO Signals
    //==========================================================================
    wire fifo_full;
    wire fifo_empty;
    wire fifo_wr_en;
    reg fifo_rd_en;
    wire [7:0] fifo_data_out;
    
    //==========================================================================
    // UART RX Module Instance
    //==========================================================================
    UART_RX uart_rx_inst (
        .i_Clock(clk),
        .i_Rx_Serial(uart_rxd),
        .o_Rx_DV(rx_data_valid),
        .o_Rx_Byte(rx_data)
    );
    
    //==========================================================================
    // UART TX Module Instance
    //==========================================================================
    UART_TX uart_tx_inst (
        .i_Clock(clk),
        .i_Tx_DV(tx_data_valid),
        .i_Tx_Byte(tx_data),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(uart_txd),
        .o_Tx_Done(tx_done)
    );
    
    //==========================================================================
    // Asynchronous FIFO Instance
    //==========================================================================
    asynchronous_fifo #(
        .DEPTH(64),
        .DATA_WIDTH(8)
    ) fifo_inst (
        .wclk(clk),
        .wrst(1'b0),
        .rclk(clk),
        .rrst(1'b0),
        .w_en(fifo_wr_en),
        .r_en(fifo_rd_en),
        .data_in(rx_data),
        .data_out(fifo_data_out),
        .full(fifo_full),
        .empty(fifo_empty)
    );
    
    //==========================================================================
    // Write to FIFO when RX receives data
    //==========================================================================
    assign fifo_wr_en = rx_data_valid & !fifo_full;
    
    //==========================================================================
    // FIXED: Read from FIFO and Transmit Logic with proper timing
    //==========================================================================
    
    // State machine states
    parameter IDLE      = 3'b000;
    parameter READ_FIFO = 3'b001;
    parameter WAIT_DATA = 3'b010;
    parameter SEND_TX   = 3'b011;
    parameter WAIT_DONE = 3'b100;
    
    reg [2:0] state;
    reg [7:0] data_buffer;  // Buffer to hold FIFO data
    
    always @(posedge clk) begin
        case (state)
            IDLE: begin
                tx_data_valid <= 1'b0;
                fifo_rd_en <= 1'b0;
                
                // Start reading if FIFO has data and TX is idle
                if (!fifo_empty && !tx_active) begin
                    fifo_rd_en <= 1'b1;
                    state <= READ_FIFO;
                end
            end
            
            READ_FIFO: begin
                // Keep read enable HIGH for one clock
                fifo_rd_en <= 1'b0;
                state <= WAIT_DATA;
            end
            
            WAIT_DATA: begin
                // FIFO data is now available on fifo_data_out
                // Capture it in buffer
                data_buffer <= fifo_data_out;
                state <= SEND_TX;
            end
            
            SEND_TX: begin
                // Send the buffered data
                if (!tx_active) begin
                    tx_data <= data_buffer;
                    tx_data_valid <= 1'b1;
                    state <= WAIT_DONE;
                end
            end
            
            WAIT_DONE: begin
                tx_data_valid <= 1'b0;
                
                // Wait for transmission to complete
                if (tx_done) begin
                    state <= IDLE;
                end
            end
            
            default: begin
                state <= IDLE;
                tx_data_valid <= 1'b0;
                fifo_rd_en <= 1'b0;
            end
        endcase
    end
    
endmodule