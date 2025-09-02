//a. Write a behavioral Verilog description for the priority encoder shwon in the figure, with priority of I1 then I0 then I2 then I3.
///////////////// Priority Encoder ///////////////////////////////////////////////////////	

module priority_encoder(
    input wire a, b, c,
    output reg [1:0] Y
);
   always @(*) begin
        if (~c)          Y = 2'b01;  // Priority I1 (~c)
        else if (c)      Y = 2'b00;  // Priority I0 (c)
        else if (~b)     Y = 2'b10;  // Priority I2 (~b)
        else if(~a)      Y = 2'b11;  // Priority I3 (~a)            
			Y = 2'b00;  // Default (None active)
    end
endmodule


//b. Write a Verilog description for the Multiplexer
//////////////// 4-1 Multiplexer //////////////////////////////////////////////////////////

module mux_4to1(
    input wire [3:0] I,
    input wire [1:0] S,
    output wire Y
);
    assign Y = (S == 2'b00) ? I[0] :
               (S == 2'b01) ? I[1] :
               (S == 2'b10) ? I[2] :
                             I[3];
endmodule



//c. Write a structral description for the System shown in the figure.
/////////////// Structural description of the system ///////////////////////////////////////

module complete_system(
    input wire a, b, c,
    output wire h
);
    wire [1:0] Y;          // Priority encoder output
    wire w;                // AND gate output
    wire [3:0] mux_inputs; // Multiplexer inputs

    // Instantiate priority encoder
    priority_encoder pe(
        .a(a),
        .b(b),
        .c(c),
        .Y(Y)
    );

    // xor gate
    assign w = a ^ b;

    // Connect multiplexer inputs
    assign mux_inputs[0] = w;  // XOR of a and b
    assign mux_inputs[1] = c;  // Direct input c
    assign mux_inputs[2] = Y[1]; // y1 from priority encoder
    assign mux_inputs[3] = Y[0]; // y0 from priority encoder

    // Instantiate multiplexer
    mux_4to1 mux(
        .I(mux_inputs),
        .S({b, a}),
        .Y(h)
    );
endmodule



//e. Write a testbench that will take instance of part “c” and instance of part “d” above. The system will print “PASS” if they exactly give the same outputs
/////////////////////// Testbench  ///////////////////////////////////////////////////////

module system_testbench;
    reg a, b, c;
    wire h_struct, h_truth;
    integer i;
    reg all_pass; // Flag to track if all tests pass

    // Instantiate both implementations
    complete_system struct_impl(
        .a(a),
        .b(b),
        .c(c),
        .h(h_struct)
    );
    
    truth_table_impl truth_impl(
        .a(a),
        .b(b),
        .c(c),
        .h(h_truth)
    );
    
    initial begin
        all_pass = 1; // Initialize the flag to 1 (true)

        // Display the header
        $display("Time     a b c | h_system h_truthtable");

        // Test all input combinations
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, c} = i;
            #10;

            // Print the results for each test case
            $display("Time=%0t %b %b %b |    %b       %b",
                     $time, a, b, c, h_struct, h_truth);

            // Check if the outputs match
            if (h_struct !== h_truth) begin
                all_pass = 0; // Set the flag to 0 (false) if any test fails
            end
        end

        // Print the final result
        if (all_pass) begin
            $display("FINAL RESULT: PASS");
        end else begin
            $display("FINAL RESULT: FAIL");
        end
        
        $finish;
    end
endmodule



//d. Derive the truth table of the System shown in the figure, then implement it using two level implementation
////////////////////////// Two-level implementation based on truth table ////////////////////////////

module truth_table_impl(
    input wire a, b, c,
    output wire h
);
    xor(x,b,c);	///////////////
	and(h,a,x);
endmodule



//g. Use part “d” to write a UDP for the system shown in the figure.
///////////////// UDP implementation ///////////////////////////////////////////////////
primitive system_udp(h, a, b, c);
    output h;
    input a, b, c;
    
    table
    // a  b  c  : h 
       0  0  0  : 0;
       0  0  1  : 0;
       0  1  0  : 0;
       0  1  1  : 0;
       1  0  0  : 0;
       1  0  1  : 1;
       1  1  0  : 1;
       1  1  1  : 0;
    endtable
endprimitive
