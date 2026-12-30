module mastermind(  

    input clk,
    input rst,
    
    input enterA,
    input enterB,
    input [2:0] letterIn,           
   
    output reg [7:0] LEDX,
    output reg [6:0] SSD3,
    output reg [6:0] SSD2,
    output reg [6:0] SSD1,
    output reg [6:0] SSD0 
    
    );

    // states
    parameter [4:0] S0_START       = 5'd0;
    parameter [4:0] S1_SCORE       = 5'd1;
    parameter [4:0] S2_P_MAKER     = 5'd2;
    parameter [4:0] S3_GET_L1      = 5'd3;
    parameter [4:0] S4_GET_L2      = 5'd4;
    parameter [4:0] S5_GET_L3      = 5'd5;
    parameter [4:0] S6_GET_L4      = 5'd6;
    parameter [4:0] S7_P_BREAKER   = 5'd7;
    parameter [4:0] S7B_LIVES_INIT = 5'd18;  
    parameter [4:0] S8_GET_G1      = 5'd8;
    parameter [4:0] S9_GET_G2      = 5'd9;
    parameter [4:0] S10_GET_G3     = 5'd10;
    parameter [4:0] S11_GET_G4     = 5'd11;
    parameter [4:0] S12_COMPARE    = 5'd12;
    parameter [4:0] S13_SCORE_UPD  = 5'd13;
    parameter [4:0] S14_LIVES      = 5'd14;
    parameter [4:0] S15_SECRET     = 5'd15;
    parameter [4:0] S16_CHECK_END  = 5'd16;
    parameter [4:0] S17_END        = 5'd17;

    parameter [6:0] C_0 = 7'b1000000;
    parameter [6:0] C_1 = 7'b1111001;
    parameter [6:0] C_2 = 7'b0100100;
    parameter [6:0] C_3 = 7'b0110000;
    parameter [6:0] C_A = 7'b0001000;
    parameter [6:0] C_b = 7'b0000011;
    parameter [6:0] C_C = 7'b1000110;
    parameter [6:0] C_E = 7'b0000110;
    parameter [6:0] C_F = 7'b0001110;
    parameter [6:0] C_H = 7'b0001001;
    parameter [6:0] C_L = 7'b1000111;
    parameter [6:0] C_P = 7'b0001100;
    parameter [6:0] C_U = 7'b1000001;
    parameter [6:0] C_DASH = 7'b0111111;
    parameter [6:0] C_OFF  = 7'b1111111;

    reg [4:0] current_state;
    reg prev_enterA;
    reg prev_enterB;
    
    reg [2:0] secret1;
    reg [2:0] secret2;
    reg [2:0] secret3;
    reg [2:0] secret4;
    
    reg [2:0] guess1;
    reg [2:0] guess2;
    reg [2:0] guess3;
    reg [2:0] guess4;
    
    reg [3:0] scoreA;
    reg [3:0] scoreB;
    reg [1:0] lives;
    reg maker; 
    reg [6:0] timer;

    // winning state
    wire is_win;
    assign is_win = (guess1 == secret1) && (guess2 == secret2) && (guess3 == secret3) && (guess4 == secret4);


    reg [6:0] seg_letterIn;
    reg [6:0] seg_scoreA;
    reg [6:0] seg_scoreB;
    reg [6:0] seg_lives;
    reg [6:0] seg_secret1;
    reg [6:0] seg_secret2;
    reg [6:0] seg_secret3;
    reg [6:0] seg_secret4;
    reg [6:0] seg_guess1;
    reg [6:0] seg_guess2;
    reg [6:0] seg_guess3;
    reg [6:0] seg_guess4;


    always @(*) begin
        case(letterIn)
            3'b000: seg_letterIn = C_DASH;
            3'b001: seg_letterIn = C_A;
            3'b010: seg_letterIn = C_C;
            3'b011: seg_letterIn = C_E;
            3'b100: seg_letterIn = C_F;
            3'b101: seg_letterIn = C_H;
            3'b110: seg_letterIn = C_L;
            3'b111: seg_letterIn = C_U;
            default: seg_letterIn = C_OFF;
        endcase
    end

    // scores and lives
    always @(*) begin
        case(scoreA)
            4'd0: seg_scoreA = C_0;
            4'd1: seg_scoreA = C_1;
            4'd2: seg_scoreA = C_2;
            4'd3: seg_scoreA = C_3;
            default: seg_scoreA = C_OFF;
        endcase
        
        case(scoreB)
            4'd0: seg_scoreB = C_0;
            4'd1: seg_scoreB = C_1;
            4'd2: seg_scoreB = C_2;
            4'd3: seg_scoreB = C_3;
            default: seg_scoreB = C_OFF;
        endcase
        
        case(lives)
            2'd0: seg_lives = C_0;
            2'd1: seg_lives = C_1;
            2'd2: seg_lives = C_2;
            2'd3: seg_lives = C_3;
            default: seg_lives = C_OFF;
        endcase
    end


    always @(*) begin
        case(secret1)
            3'b001: seg_secret1 = C_A;
            3'b010: seg_secret1 = C_C;
            3'b011: seg_secret1 = C_E;
            3'b100: seg_secret1 = C_F;
            3'b101: seg_secret1 = C_H;
            3'b110: seg_secret1 = C_L;
            3'b111: seg_secret1 = C_U;
            default: seg_secret1 = C_DASH;
        endcase
        
        case(secret2)
            3'b001: seg_secret2 = C_A;
            3'b010: seg_secret2 = C_C;
            3'b011: seg_secret2 = C_E;
            3'b100: seg_secret2 = C_F;
            3'b101: seg_secret2 = C_H;
            3'b110: seg_secret2 = C_L;
            3'b111: seg_secret2 = C_U;
            default: seg_secret2 = C_DASH;
        endcase
        
        case(secret3)
            3'b001: seg_secret3 = C_A;
            3'b010: seg_secret3 = C_C;
            3'b011: seg_secret3 = C_E;
            3'b100: seg_secret3 = C_F;
            3'b101: seg_secret3 = C_H;
            3'b110: seg_secret3 = C_L;
            3'b111: seg_secret3 = C_U;
            default: seg_secret3 = C_DASH;
        endcase
        
        case(secret4)
            3'b001: seg_secret4 = C_A;
            3'b010: seg_secret4 = C_C;
            3'b011: seg_secret4 = C_E;
            3'b100: seg_secret4 = C_F;
            3'b101: seg_secret4 = C_H;
            3'b110: seg_secret4 = C_L;
            3'b111: seg_secret4 = C_U;
            default: seg_secret4 = C_DASH;
        endcase
        
        case(guess1)
            3'b001: seg_guess1 = C_A;
            3'b010: seg_guess1 = C_C;
            3'b011: seg_guess1 = C_E;
            3'b100: seg_guess1 = C_F;
            3'b101: seg_guess1 = C_H;
            3'b110: seg_guess1 = C_L;
            3'b111: seg_guess1 = C_U;
            default: seg_guess1 = C_DASH;
        endcase
        
        case(guess2)
            3'b001: seg_guess2 = C_A;
            3'b010: seg_guess2 = C_C;
            3'b011: seg_guess2 = C_E;
            3'b100: seg_guess2 = C_F;
            3'b101: seg_guess2 = C_H;
            3'b110: seg_guess2 = C_L;
            3'b111: seg_guess2 = C_U;
            default: seg_guess2 = C_DASH;
        endcase
        
        case(guess3)
            3'b001: seg_guess3 = C_A;
            3'b010: seg_guess3 = C_C;
            3'b011: seg_guess3 = C_E;
            3'b100: seg_guess3 = C_F;
            3'b101: seg_guess3 = C_H;
            3'b110: seg_guess3 = C_L;
            3'b111: seg_guess3 = C_U;
            default: seg_guess3 = C_DASH;
        endcase
        
        case(guess4)
            3'b001: seg_guess4 = C_A;
            3'b010: seg_guess4 = C_C;
            3'b011: seg_guess4 = C_E;
            3'b100: seg_guess4 = C_F;
            3'b101: seg_guess4 = C_H;
            3'b110: seg_guess4 = C_L;
            3'b111: seg_guess4 = C_U;
            default: seg_guess4 = C_DASH;
        endcase
    end

    // states part
    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            current_state <= S0_START;
            scoreA <= 0;
            scoreB <= 0;
            prev_enterA <= 0;
            prev_enterB <= 0;
            timer <= 0;
            lives <= 3;
            maker <= 0;
            LEDX <= 8'b0;
            // starting state, AN3=OFF, AN2=A, AN1='-', AN0=b
            SSD3 <= C_OFF;
            SSD2 <= C_A;
            SSD1 <= C_DASH;
            SSD0 <= C_b;
        end 
        else begin
            prev_enterA <= enterA;
            prev_enterB <= enterB;

            case(current_state)

                // Starting state, AN3=OFF, AN2=A, AN1='-', AN0=b
                S0_START: begin
                    SSD3 <= C_OFF;
                    SSD2 <= C_A;
                    SSD1 <= C_DASH;
                    SSD0 <= C_b;
                    LEDX <= 8'b0;
                    
                    if(enterA && !prev_enterA) begin
                        maker <= 0;
                        current_state <= S1_SCORE;
                        timer <= 0;
                    end
                    else if(enterB && !prev_enterB) begin
                        maker <= 1;
                        current_state <= S1_SCORE;
                        timer <= 0;
                    end
                end

                // Show score, AN3=OFF, AN2=scoreA, AN1='-', AN0=scoreB
                S1_SCORE: begin
                    SSD3 <= C_OFF;
                    SSD2 <= seg_scoreA;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_scoreB;
                    LEDX <= 8'b0;  
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S2_P_MAKER;
                    end
                end

                // Active player, AN3=OFF, AN2=P, AN1='-', AN0=A/b
                S2_P_MAKER: begin
                    SSD3 <= C_OFF;
                    SSD2 <= C_P;
                    SSD1 <= C_DASH;
                    
                    if(maker == 0)
                        SSD0 <= C_A;
                    else
                        SSD0 <= C_b;
                    
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S3_GET_L1;
                    end
                end

                
                // codemaker input1
                S3_GET_L1: begin
                    SSD3 <= seg_letterIn;
                    SSD2 <= C_OFF;
                    SSD1 <= C_OFF;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterA && !prev_enterA) || 
                       (maker==1 && enterB && !prev_enterB)) begin
                        if(letterIn != 0) begin
                            secret1 <= letterIn;
                            current_state <= S4_GET_L2;
                        end
                    end
                end

                // codemaker input2
                S4_GET_L2: begin
                    SSD3 <= C_DASH;
                    SSD2 <= seg_letterIn;
                    SSD1 <= C_OFF;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterA && !prev_enterA) || 
                       (maker==1 && enterB && !prev_enterB)) begin
                        if(letterIn != 0) begin
                            secret2 <= letterIn;
                            current_state <= S5_GET_L3;
                        end
                    end
                end

                // codemaker inpur3
                S5_GET_L3: begin
                    SSD3 <= C_DASH;
                    SSD2 <= C_DASH;
                    SSD1 <= seg_letterIn;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterA && !prev_enterA) || 
                       (maker==1 && enterB && !prev_enterB)) begin
                        if(letterIn != 0) begin
                            secret3 <= letterIn;
                            current_state <= S6_GET_L4;
                        end
                    end
                end

                //codemaker input4
                S6_GET_L4: begin
                    SSD3 <= C_DASH;
                    SSD2 <= C_DASH;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_letterIn;
                    
                    if((maker==0 && enterA && !prev_enterA) || 
                       (maker==1 && enterB && !prev_enterB)) begin
                        if(letterIn != 0) begin
                            secret4 <= letterIn;
                            lives <= 3;
                            timer <= 0;
                            current_state <= S7_P_BREAKER;
                        end
                    end
                end

                // show players AN3=OFF, AN2=P, AN1='-', AN0=A/b
                S7_P_BREAKER: begin
                    SSD3 <= C_OFF;
                    SSD2 <= C_P;
                    SSD1 <= C_DASH;
                    
                    if(maker == 0)
                        SSD0 <= C_b;
                    else
                        SSD0 <= C_A;
                    
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S7B_LIVES_INIT;
                    end
                end

                // displaying lives before code breaker inputs AN3=OFF, AN2=L, AN1='-', AN0=3
                S7B_LIVES_INIT: begin
                    SSD3 <= C_OFF;
                    SSD2 <= C_L;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_lives;
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S8_GET_G1;
                        LEDX <= 8'b0;
                    end
                end

                // codebreakr1
                S8_GET_G1: begin
                    SSD3 <= seg_letterIn;
                    SSD2 <= C_OFF;
                    SSD1 <= C_OFF;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterB && !prev_enterB) || 
                       (maker==1 && enterA && !prev_enterA)) begin
                        if(letterIn != 0) begin
                            guess1 <= letterIn;
                            current_state <= S9_GET_G2;
                        end
                    end
                end

                // codebreaker2
                S9_GET_G2: begin
                    SSD3 <= seg_guess1;
                    SSD2 <= seg_letterIn;
                    SSD1 <= C_OFF;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterB && !prev_enterB) || 
                       (maker==1 && enterA && !prev_enterA)) begin
                        if(letterIn != 0) begin
                            guess2 <= letterIn;
                            current_state <= S10_GET_G3;
                        end
                    end
                end

                // codebreaker3
                S10_GET_G3: begin
                    SSD3 <= seg_guess1;
                    SSD2 <= seg_guess2;
                    SSD1 <= seg_letterIn;
                    SSD0 <= C_OFF;
                    
                    if((maker==0 && enterB && !prev_enterB) || 
                       (maker==1 && enterA && !prev_enterA)) begin
                        if(letterIn != 0) begin
                            guess3 <= letterIn;
                            current_state <= S11_GET_G4;
                        end
                    end
                end

                // Cdoe breakre4
                S11_GET_G4: begin
                    SSD3 <= seg_guess1;
                    SSD2 <= seg_guess2;
                    SSD1 <= seg_guess3;
                    SSD0 <= seg_letterIn;
                    
                    if((maker==0 && enterB && !prev_enterB) || 
                       (maker==1 && enterA && !prev_enterA)) begin
                        if(letterIn != 0) begin
                            guess4 <= letterIn;
                            timer <= 0;
                            current_state <= S12_COMPARE;
                        end
                    end
                end

                // compare guesses
                S12_COMPARE: begin
                    SSD3 <= seg_guess1;
                    SSD2 <= seg_guess2;
                    SSD1 <= seg_guess3;
                    SSD0 <= seg_guess4;

                    //led parts
                    // position1
                    if(guess1 == secret1)
                        LEDX[7:6] <= 2'b11;
                    else if(guess1 == secret2 || guess1 == secret3 || guess1 == secret4)
                        LEDX[7:6] <= 2'b01;
                    else
                        LEDX[7:6] <= 2'b00;

                    // position2
                    if(guess2 == secret2)
                        LEDX[5:4] <= 2'b11;
                    else if(guess2 == secret1 || guess2 == secret3 || guess2 == secret4)
                        LEDX[5:4] <= 2'b01;
                    else
                        LEDX[5:4] <= 2'b00;

                    // position 3
                    if(guess3 == secret3)
                        LEDX[3:2] <= 2'b11;
                    else if(guess3 == secret1 || guess3 == secret2 || guess3 == secret4)
                        LEDX[3:2] <= 2'b01;
                    else
                        LEDX[3:2] <= 2'b00;

                    // position 4
                    if(guess4 == secret4)
                        LEDX[1:0] <= 2'b11;
                    else if(guess4 == secret1 || guess4 == secret2 || guess4 == secret3)
                        LEDX[1:0] <= 2'b01;
                    else
                        LEDX[1:0] <= 2'b00;

                    // checking timer and results
                    if(timer < 100) begin
                        timer <= timer + 1;
                    end
                    else begin
                        if(is_win) begin
                            // if someone win, waiting for enter button
                            if((maker==0 && enterB && !prev_enterB) || 
                               (maker==1 && enterA && !prev_enterA)) begin
                                if(maker == 0)
                                    scoreB <= scoreB + 1;
                                else
                                    scoreA <= scoreA + 1;
                                timer <= 0;
                                current_state <= S13_SCORE_UPD;
                            end
                        end
                        else begin
                            // if game conitinues
                            if(lives > 1) begin
                                lives <= lives - 1;
                                timer <= 0;
                                current_state <= S14_LIVES;
                            end
                            else begin
                                // if lives end
                                if(maker == 0)
                                    scoreA <= scoreA + 1;
                                else
                                    scoreB <= scoreB + 1;
                                timer <= 0;
                                current_state <= S15_SECRET;
                            end
                        end
                    end
                end

                // displaying lives, AN3=OFF, AN2=L, AN1='-', AN0=lives
                S14_LIVES: begin
                    SSD3 <= C_OFF;
                    SSD2 <= C_L;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_lives;
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S8_GET_G1;
                        LEDX <= 8'b0;
                    end
                end

                // displaying secret code
                S15_SECRET: begin
                    SSD3 <= seg_secret1;
                    SSD2 <= seg_secret2;
                    SSD1 <= seg_secret3;
                    SSD0 <= seg_secret4;
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S13_SCORE_UPD;
                    end
                end

                // updating score, AN3=OFF, AN2=scoreA, AN1='-', AN0=scoreB
                S13_SCORE_UPD: begin
                    SSD3 <= C_OFF;
                    SSD2 <= seg_scoreA;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_scoreB;
                    timer <= timer + 1;
                    
                    if(timer == 100) begin
                        timer <= 0;
                        current_state <= S16_CHECK_END;
                    end
                end

                S16_CHECK_END: begin
                    if(scoreA == 2 || scoreB == 2) begin
                        current_state <= S17_END;
                    end
                    else begin
                        // Swap roles
                        maker <= ~maker;
                        current_state <= S1_SCORE;
                        timer <= 0;
                    end
                end

                // game end, AN3=OFF, AN2=scoreA, AN1='-', AN0=scoreB
                S17_END: begin
                    SSD3 <= C_OFF;
                    SSD2 <= seg_scoreA;
                    SSD1 <= C_DASH;
                    SSD0 <= seg_scoreB;
                    LEDX <= 8'b11111111;
                    
                    if((enterA && !prev_enterA) || (enterB && !prev_enterB)) begin
                        scoreA <= 0;
                        scoreB <= 0;
                        current_state <= S0_START;
                    end
                end

                default: current_state <= S0_START;

            endcase
        end
    end

endmodule

