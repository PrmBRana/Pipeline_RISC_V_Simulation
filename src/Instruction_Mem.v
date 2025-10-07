`default_nettype none
module Ins_Mem (
    input  wire [31:0] read_Address,    // Program counter (word-aligned)
    output wire [31:0] Instruction_out  // Fetched instruction
);
    reg [31:0] I_Mem[0:255];

    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            I_Mem[i] = 32'h00000000; // NOP
        end
        // Example program instructions
        I_Mem[0] = 32'h00000013; // NOP
        I_Mem[1] = 32'h019886b3; // add x13, x17, x25 — R-type
        I_Mem[2] = 32'h403402b3; // sub x5, x8, x3 — R-type
        I_Mem[3] = 32'h3e820293; // addi x5, x4, 1000 — I-type
        I_Mem[4] = 32'h00512023; // sw x5, 0(x2) — S-type
        I_Mem[5] = 32'h00012183; // lw x3, 0(x2) — I-type
        I_Mem[6] = 32'h06208263; // beq x1, x2, 100 — B-type
        I_Mem[33] = 32'h0c80006f; // jal x0,200


    end

    // Word-aligned access with range masking
    assign Instruction_out = I_Mem[read_Address[9:2] & 8'hFF];

endmodule
