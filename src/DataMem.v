`default_nettype none
module DataMem(
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] aluAddress_in,
    input  wire [31:0] DataWriteM_in,
    input  wire        memwriteM_in,
    input  wire [2:0]  func3,            // from instruction (for load/store type)
    output reg  [31:0] DataMem_out
);
    integer k;
    reg [31:0] DataMem [0:255];  // 256 words = 1 KB
    reg [31:0] write_data;

    // Sequential write & reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (k = 0; k < 256; k = k + 1) begin
                DataMem[k] <= 32'b0;
            end
        end else if (memwriteM_in) begin
            case (func3)
                3'b000: begin // SB
                    case (aluAddress_in[1:0])
                        2'b00: DataMem[aluAddress_in[7:2]][7:0]   <= DataWriteM_in[7:0];
                        2'b01: DataMem[aluAddress_in[7:2]][15:8]  <= DataWriteM_in[7:0];
                        2'b10: DataMem[aluAddress_in[7:2]][23:16] <= DataWriteM_in[7:0];
                        2'b11: DataMem[aluAddress_in[7:2]][31:24] <= DataWriteM_in[7:0];
                    endcase
                end
                3'b001: begin // SH
                    case (aluAddress_in[1:0])
                        2'b00: DataMem[aluAddress_in[7:2]][15:0]  <= DataWriteM_in[15:0];
                        2'b10: DataMem[aluAddress_in[7:2]][31:16] <= DataWriteM_in[15:0];
                        default: ; // Misaligned, do nothing
                    endcase
                end
                3'b010: DataMem[aluAddress_in[7:2]] <= DataWriteM_in; // SW
                default: ; // No write for undefined func3
            endcase
        end
    end

    // Combinational read with sign/zero extension
    always @(*) begin
        case (func3)
            3'b000: begin // LB
                case (aluAddress_in[1:0])
                    2'b00: DataMem_out = {{24{DataMem[aluAddress_in[7:2]][7]}}, DataMem[aluAddress_in[7:2]][7:0]};
                    2'b01: DataMem_out = {{24{DataMem[aluAddress_in[7:2]][15]}}, DataMem[aluAddress_in[7:2]][15:8]};
                    2'b10: DataMem_out = {{24{DataMem[aluAddress_in[7:2]][23]}}, DataMem[aluAddress_in[7:2]][23:16]};
                    2'b11: DataMem_out = {{24{DataMem[aluAddress_in[7:2]][31]}}, DataMem[aluAddress_in[7:2]][31:24]};
                endcase
            end
            3'b001: begin // LH
                case (aluAddress_in[1:0])
                    2'b00: DataMem_out = {{16{DataMem[aluAddress_in[7:2]][15]}}, DataMem[aluAddress_in[7:2]][15:0]};
                    2'b10: DataMem_out = {{16{DataMem[aluAddress_in[7:2]][31]}}, DataMem[aluAddress_in[7:2]][31:16]};
                    default: DataMem_out = 32'b0; // Misaligned
                endcase
            end
            3'b010: DataMem_out = DataMem[aluAddress_in[7:2]]; // LW
            3'b100: begin // LBU
                case (aluAddress_in[1:0])
                    2'b00: DataMem_out = {24'b0, DataMem[aluAddress_in[7:2]][7:0]};
                    2'b01: DataMem_out = {24'b0, DataMem[aluAddress_in[7:2]][15:8]};
                    2'b10: DataMem_out = {24'b0, DataMem[aluAddress_in[7:2]][23:16]};
                    2'b11: DataMem_out = {24'b0, DataMem[aluAddress_in[7:2]][31:24]};
                endcase
            end
            3'b101: begin // LHU
                case (aluAddress_in[1:0])
                    2'b00: DataMem_out = {16'b0, DataMem[aluAddress_in[7:2]][15:0]};
                    2'b10: DataMem_out = {16'b0, DataMem[aluAddress_in[7:2]][31:16]};
                    default: DataMem_out = 32'b0; // Misaligned
                endcase
            end
            default: DataMem_out = DataMem[aluAddress_in[7:2]]; // Default LW
        endcase
    end
endmodule