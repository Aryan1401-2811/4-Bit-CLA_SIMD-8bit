`timescale 1ns/1ps
module tb_CLA4_REGISTERED;
    reg clk;
    reg [3:0] A, B;
    reg Cin;
    wire [3:0] Sum;
    wire Cout;

    reg [3:0] testA [0:14];
    reg [3:0] testB [0:14];
    reg       testCin [0:14];
    reg [4:0] expected [0:14];

    integer i;
    integer errors;

    CLA4_REGISTERED DUT (
        .clk(clk), .A(A), .B(B), .Cin(Cin),
        .Sum(Sum), .Cout(Cout)
    );

    always #10 clk = ~clk; // 20 ns clock period

    initial begin
        $dumpfile("cla4_registered.vcd");
        $dumpvars(0, tb_CLA4_REGISTERED);

        clk = 1'b0;
        Cin = 1'b0;
        errors = 0;
        testA[0]=4'b0000; testB[0]=4'b0000; testCin[0]=1'b0; expected[0]=5'b00000;
        testA[1]=4'b0001; testB[1]=4'b0001; testCin[1]=1'b0; expected[1]=5'b00010;
        testA[2]=4'b0011; testB[2]=4'b0001; testCin[2]=1'b0; expected[2]=5'b00100;
        testA[3]=4'b0111; testB[3]=4'b0001; testCin[3]=1'b0; expected[3]=5'b01000;
        testA[4]=4'b1111; testB[4]=4'b0000; testCin[4]=1'b0; expected[4]=5'b01111;
        testA[5]=4'b1111; testB[5]=4'b0000; testCin[5]=1'b1; expected[5]=5'b10000;
        testA[6]=4'b1111; testB[6]=4'b1111; testCin[6]=1'b0; expected[6]=5'b11110;
        testA[7]=4'b1010; testB[7]=4'b0101; testCin[7]=1'b0; expected[7]=5'b01111;
        testA[8]=4'b0110; testB[8]=4'b0011; testCin[8]=1'b1; expected[8]=5'b01010;
        testA[9]=4'b1001; testB[9]=4'b0110; testCin[9]=1'b1; expected[9]=5'b10000;
        testA[10]=4'b1111; testB[10]=4'b1111; testCin[10]=1'b1; expected[10]=5'b11111;
        testA[11]=4'b1111; testB[11]=4'b0000; testCin[11]=1'b1; expected[11]=5'b10000;
        testA[12]=4'b1111; testB[12]=4'b0000; testCin[12]=1'b0; expected[12]=5'b01111;
        testA[13]=4'b1111; testB[13]=4'b0001; testCin[13]=1'b0; expected[13]=5'b10000;
        testA[14]=4'b1111; testB[14]=4'b0000; testCin[14]=1'b0; expected[14]=5'b01111;
        A = testA[0];
        B = testB[0];
        for (i = 0; i < 15; i = i + 1) begin
            @(negedge clk);
            Cin = testCin[i];
            if (i < 14) begin
                A = testA[i+1];
                B = testB[i+1];
            end else begin
                A = 4'b0000;
                B = 4'b0000;
            end

            @(posedge clk);
            #1;
            if ({Cout, Sum} !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL v%0d: expected %b, got %b", i, expected[i], {Cout,Sum});
            end else begin
                $display("PASS v%0d: result = %b", i, {Cout,Sum});
            end
        end

        if (errors == 0)
            $display("CLA4_REGISTERED: ALL 15 TESTS PASSED.");
        else
            $display("CLA4_REGISTERED: %0d TEST(S) FAILED.", errors);

        #5 $finish;
    end
endmodule
module tb_SIMD_CLA8_REGISTERED;
    reg clk;
    reg SIMD_MODE;
    reg [7:0] A, B;
    reg Cin;
    wire [7:0] Sum;
    wire Cout0, Cout1;

    reg [7:0] testA [0:8];
    reg [7:0] testB [0:8];
    reg       testMode [0:8];
    reg       testCin [0:8];
    reg [7:0] expectedSum [0:8];
    reg       expectedCout0 [0:8];
    reg       expectedCout1 [0:8];

    integer i;
    integer errors;

    SIMD_CLA8_REGISTERED DUT (
        .clk(clk), .SIMD_MODE(SIMD_MODE), .A(A), .B(B), .Cin(Cin),
        .Sum(Sum), .Cout0(Cout0), .Cout1(Cout1)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("simd_cla8_registered.vcd");
        $dumpvars(0, tb_SIMD_CLA8_REGISTERED);

        clk = 1'b0;
        Cin = 1'b0;
        errors = 0;

        testMode[0]=1'b0; testA[0]=8'h0F; testB[0]=8'h01; testCin[0]=1'b0;
        expectedSum[0]=8'h10; expectedCout0[0]=1'b1; expectedCout1[0]=1'b0;

        testMode[1]=1'b0; testA[1]=8'h7F; testB[1]=8'h01; testCin[1]=1'b0;
        expectedSum[1]=8'h80; expectedCout0[1]=1'b1; expectedCout1[1]=1'b0;

        testMode[2]=1'b0; testA[2]=8'hFF; testB[2]=8'h00; testCin[2]=1'b0;
        expectedSum[2]=8'hFF; expectedCout0[2]=1'b0; expectedCout1[2]=1'b0;

        testMode[3]=1'b0; testA[3]=8'hFF; testB[3]=8'h00; testCin[3]=1'b1;
        expectedSum[3]=8'h00; expectedCout0[3]=1'b1; expectedCout1[3]=1'b1;

        testMode[4]=1'b0; testA[4]=8'h55; testB[4]=8'hAA; testCin[4]=1'b1;
        expectedSum[4]=8'h00; expectedCout0[4]=1'b1; expectedCout1[4]=1'b1;

        testMode[5]=1'b1; testA[5]=8'h0F; testB[5]=8'h01; testCin[5]=1'b0;
        expectedSum[5]=8'h00; expectedCout0[5]=1'b1; expectedCout1[5]=1'b0;

        testMode[6]=1'b1; testA[6]=8'h2F; testB[6]=8'h41; testCin[6]=1'b0;
        expectedSum[6]=8'h60; expectedCout0[6]=1'b1; expectedCout1[6]=1'b0;

        testMode[7]=1'b1; testA[7]=8'hE7; testB[7]=8'h29; testCin[7]=1'b0;
        expectedSum[7]=8'h00; expectedCout0[7]=1'b1; expectedCout1[7]=1'b1;

        testMode[8]=1'b1; testA[8]=8'hA5; testB[8]=8'h3C; testCin[8]=1'b1;
        expectedSum[8]=8'hD2; expectedCout0[8]=1'b1; expectedCout1[8]=1'b0;

        // Present the first operands and mode before the first rising edge.
        A = testA[0];
        B = testB[0];
        SIMD_MODE = testMode[0];

        for (i = 0; i < 9; i = i + 1) begin
            @(negedge clk);
            Cin = testCin[i];
            if (i < 8) begin
                A = testA[i+1];
                B = testB[i+1];
                SIMD_MODE = testMode[i+1];
            end else begin
                A = 8'h00;
                B = 8'h00;
                SIMD_MODE = 1'b0;
            end

            @(posedge clk);
            #1;
            if ({Cout1, Cout0, Sum} !==
                {expectedCout1[i], expectedCout0[i], expectedSum[i]}) begin
                errors = errors + 1;
                $display("FAIL SIMD vector %0d: mode=%b expected {Cout1,Cout0,Sum}=%b, got %b",
                         i, testMode[i],
                         {expectedCout1[i],expectedCout0[i],expectedSum[i]},
                         {Cout1,Cout0,Sum});
            end else begin
                $display("PASS SIMD vector %0d: mode=%b Sum=%h Cout0=%b Cout1=%b",
                         i, testMode[i], Sum, Cout0, Cout1);
            end
        end

        if (errors == 0)
            $display("SIMD_CLA8_REGISTERED: ALL 9 TESTS PASSED.");
        else
            $display("SIMD_CLA8_REGISTERED: %0d TEST(S) FAILED.", errors);

        #5 $finish;
    end
endmodule
