`timescale 1ns / 1ps

module tb_uart();
    reg                clk     ;
    reg                rst     ;
    reg                btnR    ; // start btn
    reg    [7:0]       tx_data ;
    wire               tx      ;      


    uart dut(
        .clk     (clk    ),
        .rst     (rst    ),
        .btnR    (btnR   ),
        .tx_data (tx_data),
        .tx      (tx     )    
    );


    task input_tx_data;
        input [7:0] i_data;
        begin
            @(negedge clk);
            tx_data = i_data;


            @(negedge clk);
            btnR    = 1'b1;
            repeat(1_000_000) @(negedge clk); // 10ms 누름

            btnR    = 1'b0;
            repeat(120_000) @(negedge clk); // 1.2ms 대기
            repeat(120_000) @(negedge clk); // 1.2ms 대기
        end
    endtask

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        tx_data = 8'd0;
        btnR    = 1'b0;

        #20 rst = 0;

        input_tx_data(8'h68);// 8'b01101000, // h
        input_tx_data(8'h65);// 8'b01100101, // e
        input_tx_data(8'h6C);// 8'b01101100, // l
        input_tx_data(8'h6C);// 8'b01101100, // l
        input_tx_data(8'h6F);// 8'b01101111  // o 




        $stop;  

    end


endmodule
