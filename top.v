module top (
    input        clk,
    input  [15:0] sw,
    output [3:0]  AN,
    output [6:0]  SEG,
    output        DP, //or you can call it with one of the segments no issues
    output        LED_carry
);
    wire [7:0] A       = {4'b0000, sw[11:8]};//inorder for it to work as 8-bit and avoiding overflow, sw[11:8] = 0101 (decimal 5) becomes  = 00000101  (still decimal 5, just padded)
    wire [7:0] B       = {4'b0000, sw[15:12]};
    wire [3:0] ALU_Sel = sw[7:4];

    wire [7:0] alu_out;
    wire       carry;

    alu u_alu (
        .A        (A),
        .B        (B),
        .ALU_Sel  (ALU_Sel),
        .ALU_Out  (alu_out),
        .CarryOut (carry)
    );

    seg7_controller u_seg7 (
        .clk      (clk),
        .A        (A),
        .B        (B),
        .ALU_Out  (alu_out),
        .CarryOut (carry),
        .AN       (AN),
        .SEG      (SEG),
        .DP       (DP)
    );

    assign LED_carry = carry;
endmodule