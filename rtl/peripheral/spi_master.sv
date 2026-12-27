module spi_master(
    input  logic       clk,      
    input  logic       rstn,
    input  logic       newd,
    input  logic [31:0] din,
    output logic       sclk,     
    output logic       cs,
    output logic       mosi
);

typedef enum logic { 
    IDLE = 1'b0, 
    SEND = 1'b1 
} state_type;

state_type state;

logic [5:0]  clk_div;
logic        sclk_tick;  
logic [5:0]  bit_count;
logic [31:0] temp;



always_ff @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        clk_div   <= 6'd0;
        sclk      <= 1'b0;
        sclk_tick <= 1'b0;
    end 
    else begin
        sclk_tick <= 1'b0;

        if (state == SEND) begin
            if (clk_div == 6'd24) begin          
                clk_div <= 6'd0;
                sclk    <= ~sclk;
                if (sclk == 1'b1)               
                    sclk_tick <= 1'b1;
            end 
            else begin
                clk_div <= clk_div + 1'b1;
            end
        end 
        else begin
            clk_div <= 6'd0;
            sclk    <= 1'b0;     
        end
    end
end

always_ff @(posedge clk or negedge rstn) begin
    if (!rstn) begin
        state     <= IDLE;
        cs        <= 1'b1;
        mosi      <= 1'b0;
        bit_count <= 6'd0;
        temp      <= 32'd0;
    end 
    else begin
        case (state)
            IDLE: begin
                cs        <= 1'b1;
                mosi      <= 1'b0;
                bit_count <= 6'd0;

                if (newd) begin
                    temp      <= din;
                    cs        <= 1'b0;
                    mosi      <= din[31];  
                    state     <= SEND;
                end
            end

            SEND: begin
                if (sclk_tick) begin
                    if (bit_count == 6'd31) begin
                        state <= IDLE;
                        cs    <= 1'b1;
                        mosi  <= 1'b0;
                    end 
                    else begin
                        bit_count <= bit_count + 1'b1;
                        mosi      <= temp[31 - bit_count - 1'b1]; 
                    end
                end
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule