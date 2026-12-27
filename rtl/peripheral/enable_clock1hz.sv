module enable_clock1hz #(
    parameter int COUNT_MAX = 50_000_000
)(
    input  logic clk, 
    input  logic rstn,

    output logic en       
);

logic [$clog2(COUNT_MAX)-1:0] counter;

always_ff @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        counter <= '0;
        en      <= 1'b0;
    end
    else begin
        if (counter == COUNT_MAX - 1) begin
            counter <= '0;
            en      <= 1'b1;
        end
        else begin
            counter <= counter + 1'b1;
            en      <= 1'b0;
        end
    end
end

endmodule