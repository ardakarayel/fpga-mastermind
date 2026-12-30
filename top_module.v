module top_module(
    input clk,
    input rst,

    input enterA,
    input enterB,
    input [2:0] letterIn,
    input sw3,

    output [7:0] led,
    output a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out,
    output [3:0] an
  );

  wire divided_clk;
  wire enterA_debounced;
  wire enterB_debounced;

  // mastermind outputs (normal mode)
  wire [7:0] normal_LEDX;
  wire [6:0] normal_SSD3, normal_SSD2, normal_SSD1, normal_SSD0;

  // bonus outputs
  wire [7:0] bonus_LEDX;
  wire [6:0] bonus_SSD3, bonus_SSD2, bonus_SSD1, bonus_SSD0;
  wire rng_bit;

  // final outputs (mux)
  reg [7:0] LEDX;
  reg [6:0] SSD3, SSD2, SSD1, SSD0;

  // Multiplexer: sw3=0 -> normal, sw3=1 -> bonus
  always @(*)
  begin
    if (sw3)
    begin
      LEDX = bonus_LEDX;
      SSD3 = bonus_SSD3;
      SSD2 = bonus_SSD2;
      SSD1 = bonus_SSD1;
      SSD0 = bonus_SSD0;
    end
    else
    begin
      LEDX = normal_LEDX;
      SSD3 = normal_SSD3;
      SSD2 = normal_SSD2;
      SSD1 = normal_SSD1;
      SSD0 = normal_SSD0;
    end
  end

  wire [7:0] seven_internal;
  wire [3:0] segment_internal;

  clk_divider clk_div_inst (
                .clk_in(clk),
                .divided_clk(divided_clk)
              );

  debouncer debouncer_A (
              .clk(divided_clk),
              .rst(~rst),
              .noisy_in(enterA),
              .clean_out(enterA_debounced)
            );

  debouncer debouncer_B (
              .clk(divided_clk),
              .rst(~rst),
              .noisy_in(enterB),
              .clean_out(enterB_debounced)
            );

  mastermind mastermind_inst (
               .clk(divided_clk),
               .rst(rst),
               .enterA(enterA_debounced),
               .enterB(enterB_debounced),
               .letterIn(letterIn),
               .LEDX(normal_LEDX),
               .SSD3(normal_SSD3),
               .SSD2(normal_SSD2),
               .SSD1(normal_SSD1),
               .SSD0(normal_SSD0)
             );

  rng_module rng_inst (
               .clk(divided_clk),
               .rst(~rst),
               .rng_out(rng_bit)
             );

  mastermind_bonus bonus_inst (
                     .clk(divided_clk),
                     .rst(rst),
                     .enterA(enterA_debounced),
                     .letterIn(letterIn),
                     .rng_bit(rng_bit),
                     .LEDX(bonus_LEDX),
                     .SSD3(bonus_SSD3),
                     .SSD2(bonus_SSD2),
                     .SSD1(bonus_SSD1),
                     .SSD0(bonus_SSD0)
                   );

  ssd ssd_inst (
        .clk(clk),
        .disp0({1'b1, SSD0}),
        .disp1({1'b1, SSD1}),
        .disp2({1'b1, SSD2}),
        .disp3({1'b1, SSD3}),
        .seven(seven_internal),
        .segment(segment_internal)
      );

  assign led = LEDX;

  assign a_out = ~seven_internal[0];
  assign b_out = ~seven_internal[1];
  assign c_out = ~seven_internal[2];
  assign d_out = ~seven_internal[3];
  assign e_out = ~seven_internal[4];
  assign f_out = ~seven_internal[5];
  assign g_out = ~seven_internal[6];
  assign p_out = ~seven_internal[7];

  assign an = segment_internal;

endmodule

