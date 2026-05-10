module fpga_top (
    input  wire CLK,   // CLOCK
    input  wire RSTN,  // BUTTON RST (NEGATIVE)
    output wire STCP,
    output wire SHCP,
    output wire DS,
    output wire OE,
    output wire [11:0] LED  // LEDs (NEGATIVE)
);

reg rst_n, RSTN_d;

always @(posedge CLK) begin
    rst_n <= RSTN_d;
    RSTN_d <= RSTN;
end

// Внутренние сигналы (явно объявляем ширину)
wire        out_clk;
wire [7:0]  data;
wire [3:0]  anodes;
wire [7:0]  segments;

localparam F0 = 50_000_000;
localparam F1 = 1;
localparam SEED = 8'h00;

clkdiv #(
    .F0(F0),
    .F1(F1)
) clkdiv_inst(.clk(CLK), .rst_n(rst_n), .out(out_clk));

lfsr #(
    .SEED(SEED)
) lfsr_inst(.clk(CLK), .rst_n(rst_n), .i_en(out_clk), .o_data(data));

bin_display bin_display_inst(.clk(CLK), .rst_n(rst_n), .i_data(data), .o_anodes(anodes), .o_segments(segments));

ctrl_74hc595 ctrl(
    .clk    (CLK                ),
    .rst_n  (rst_n              ),
    .i_data ({segments, anodes} ),
    .o_stcp (STCP               ),
    .o_shcp (SHCP               ),
    .o_ds   (DS                 ),
    .o_oe   (OE                 )
);

assign LED = {
    2'b11,    // LED[11:10]
    ~data[3], // LED[9]
    2'b11,    // LED[8:7]
    ~data[2], // LED[6]
    2'b11,    // LED[5:4]
    ~data[1], // LED[3]
    2'b11,    // LED[2:1]
    ~data[0]  // LED[0]
};

endmodule
