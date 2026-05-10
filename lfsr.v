module lfsr #(
    parameter [7:0] SEED = 8'h01
)(
    input  wire clk,
    input  wire rst_n,
    input  wire i_en,
    output wire [7:0] o_data
);

reg [7:0] data;

localparam [7:0] INIT_SEED = (SEED == 8'h00) ? 8'h01 : SEED;

localparam [7:0] PREV_SEED = {
    INIT_SEED[0] ^ INIT_SEED[6] ^ INIT_SEED[5] ^ INIT_SEED[4],
    INIT_SEED[7:1]
};

assign o_data = data;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        data <= INIT_SEED;
    else if (i_en) begin
        if (data == PREV_SEED)
            data <= 8'h00;         
        else if (data == 8'h00)
            data <= INIT_SEED;
        else
            // primitive p(x) = x^8 + x^6 + x^5 + x^4 + 1
            data <= {data[6:0], data[7] ^ data[5] ^ data[4] ^ data[3]};
    end
end

endmodule