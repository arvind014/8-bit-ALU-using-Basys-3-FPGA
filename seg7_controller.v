module seg7_controller (
    input clk,
    input [7:0] A,
    input [7:0] B,
    input [7:0] ALU_Out,
    input CarryOut,
    output reg [3:0] AN,
    output reg [6:0] SEG,
    output reg DP
);
    reg [16:0] clk_div;
    reg [1:0]  digit_sel;

    always @(posedge clk) begin
        if (clk_div == 17'd99999) begin //to get 1000hz clock signal
            clk_div   <= 0;
            digit_sel <= digit_sel + 1;
        end else begin
            clk_div <= clk_div + 1;
        end
    end

    wire [3:0] A_ones   = A % 10;
    wire [3:0] B_ones   = B % 10;
    wire [3:0] Out_ones = ALU_Out % 10;
    wire [3:0] Out_tens = ALU_Out / 10;

    reg [3:0] current_digit;

    always @(*) begin
        case (digit_sel)
            2'b11: 
                begin 
                    AN = 4'b1110; //first anode
                    current_digit = A_ones;   
                    DP = 1'b1; 
                 end
            2'b10: 
                begin 
                    AN = 4'b1101; //second anode
                    current_digit = B_ones;   
                    DP = 1'b1; 
                end
            2'b01: 
                begin 
                    AN = 4'b0111; //last anode
                    current_digit = Out_tens; 
                    DP = 1'b1; 
                 end
            2'b00: 
                begin 
                    AN = 4'b1011; //third anode
                    current_digit = Out_ones; 
                    DP = ~CarryOut; 
                 end
            default: 
                begin 
                    AN = 4'b1111; 
                    current_digit = 4'd0;  
                    DP = 1'b1; 
                end
        endcase
    end

    always @(*) begin
        case (current_digit)
            4'd0: SEG = 7'b0000001; //0
            4'd1: SEG = 7'b1001111; //1
            4'd2: SEG = 7'b0010010; //2
            4'd3: SEG = 7'b0000110; //3
            4'd4: SEG = 7'b1001100; //4
            4'd5: SEG = 7'b0100100; //5
            4'd6: SEG = 7'b0100000; //6
            4'd7: SEG = 7'b0001111; //7
            4'd8: SEG = 7'b0000000; //8
            4'd9: SEG = 7'b0000100; //9
            default: SEG = 7'b1111111; // blank
        endcase
    end
endmodule