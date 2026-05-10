`timescale 1ns/1ps

module lfsr_tb;

reg clk;
reg rst_n;
reg i_en;
wire [7:0] o_data;

lfsr #(
    .SEED(8'h01)
) dut (
    .clk(clk),
    .rst_n(rst_n),
    .i_en(i_en),
    .o_data(o_data)
);

// Генерация тактового сигнала (50 МГц = период 20нс)
initial clk = 0;
always #10 clk = ~clk;

integer state_count = 0;
reg [255:0] visited;

initial begin
    $dumpfile("lfsr_sim.vcd");
    $dumpvars(0, lfsr_tb); 
    
    visited = 0;
    rst_n = 0;
    i_en = 0;
    
    #100;
    rst_n = 1;
    #100;
    
    $display("Starting LFSR 8-bit simulation...");
    
    repeat (1000) begin
        @(posedge clk);
        i_en = 1;
        
        if (visited[o_data] == 0) begin
            visited[o_data] = 1;
            state_count = state_count + 1;
        end
        
        $display("Time: %t | Data: %h | Unique states: %d", $time, o_data, state_count);
    end
    
    if (state_count == 256)
        $display("SUCCESS: All 256 states covered!");
    else
        $display("FAILURE: Only %d states covered.", state_count);
        
    $finish;
end

endmodule
