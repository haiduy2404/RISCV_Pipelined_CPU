module register_32bit
  #(
     parameter WIDTH = 32
   )
   (
     input  logic             rst_n,
     input  logic             clock,
     input  logic             en,
     input  logic [WIDTH-1:0] d,
     output logic [WIDTH-1:0] q
   );

  logic [WIDTH-1:0] q_r;

  always_ff @(posedge clock or negedge rst_n) begin
    if (!rst_n) begin
      q_r <= '0;
    end
    else if (en) begin
      q_r <= d;
    end
  end

  assign q = q_r;

endmodule