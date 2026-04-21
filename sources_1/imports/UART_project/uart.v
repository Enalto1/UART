`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/04/21 14:16:10
// Design Name: 
// Module Name: uart
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart(
    input                   clk     ,
    input                   rst     , //btnC
    input                   btnR    , // start btn
    input    [7:0]          tx_data ,
    output   [7:0]          led     ,
    output                  tx 
);
    
    
    wire w_start, w_b_tick;


    uart_tx U_UART_TX(
        .clk     (clk)        ,
        .rst     (rst)        ,
        .tx_start(w_start)    ,
        .tx_data (tx_data)    , 
        .b_tick  (w_b_tick)   ,
        .tx      (tx)  
    );

    baud_tick_gen U_BAUD_TICK_GEN(
        .clk     (clk),
        .rst     (rst),
        .o_b_tick(w_b_tick)
    );


    button_debounce U_BTNDB(
        .clk        (clk)   ,
        .rst        (rst)   ,
        .i_btn      (btnR)  ,
        .o_btn      (w_start)
    );

    assign led = tx_data;


endmodule


module uart_tx (
    input               clk         ,
    input               rst         ,
    input               tx_start    ,   // start trigger
    input   [7:0]       tx_data     ,
    input               b_tick      ,
    output              tx
);

    parameter   IDLE    = 0, 
                WAIT    = 1, 
                START   = 2,
                DATA    = 3,
                STOP    = 4;

    
    reg [3:0]   c_state, n_state;
    reg tx_reg, tx_next;
    //tx_data_register
    reg [7:0]   data_reg, data_next;
    reg [2:0]   bit_count, bit_cnt_next;

    assign  tx = tx_reg;

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            c_state     <= IDLE;
            tx_reg      <= 1'b1;
            data_reg    <= 8'h00;
            bit_count   <= 3'b000;
        end 
        else begin
            c_state     <= n_state;
            tx_reg      <= tx_next;
            data_reg    <= data_next;
            bit_count   <= bit_cnt_next;
        end
    end

    // next st CL, output
    always@(*) begin
        n_state = c_state;
        tx_next = tx_reg;
        data_next = data_reg;
        bit_cnt_next = bit_count;
        // current state
        case(c_state) 
            IDLE    : begin
                tx_next = 1'b1;
                data_next = tx_data;
                if(tx_start)begin
                    n_state = WAIT;
                end
            end
            WAIT    : begin
                if(b_tick) begin
                    n_state = START;                    
                end
            end
            START    : begin
                tx_next = 1'b0;
                if(b_tick) begin
                    n_state = DATA;                    
                end
            end
            DATA    : begin
                tx_next = data_reg[0];
                if(b_tick) begin
                    data_next = data_reg >> 1;
                    if(bit_count == 3'd7) begin
                        bit_cnt_next = 3'b000;
                        n_state      = STOP;
                    end
                    else begin
                        bit_cnt_next = bit_count + 1'b1;
                    end                 
                end
            end
            STOP    : begin
                tx_next = 1'b1;
                if(b_tick) begin
                    n_state = IDLE;                    
                end                    
            end
        endcase
    end

endmodule



module baud_tick_gen(
    input           clk     ,
    input           rst     ,
    output reg      o_b_tick
);

    //baud tick 9600bps (hz) tick gen
    parameter CLK_FREQ = 100_000_000;
    parameter BAUD_RATE = 9600;
    parameter F_COUNT = CLK_FREQ / BAUD_RATE;
    parameter WIDTH = $clog2(F_COUNT)-1;

    reg [WIDTH : 0] counter_reg;


    always @(posedge clk, posedge rst) begin
        if(rst) begin
            counter_reg   <= 0;
            o_b_tick    <= 1'b0;
        end
        else begin
            /// period 9600 Hz
            counter_reg   <= counter_reg + 1'b1;
            o_b_tick    <= 1'b0;
            if(counter_reg == F_COUNT - 1) begin
                counter_reg   <= 0;
                o_b_tick    <= 1'b1;
            end
            else begin
                o_b_tick    <= 1'b0;
            end
        end
    end
    
endmodule