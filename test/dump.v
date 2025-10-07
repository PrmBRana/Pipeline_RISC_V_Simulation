module dump();
    initial begin
        $dumpfile ("Top.vcd");
        $dumpvars (0, Top);
        #1000;
    end
endmodule