// =============================================================
// Module      : traffic_light_controller
// Description : FSM-based traffic light controller for a single
//               4-way intersection (Main Road vs Side Road).
// Author      : Annuraj
// =============================================================

module traffic_light_controller (
    input  wire clk,
    input  wire rst_n,
    input  wire side_req,
    output reg [2:0] main_light,
    output reg [2:0] side_light
);

    localparam S_MAIN_GREEN  = 3'b000;
    localparam S_MAIN_YELLOW = 3'b001;
    localparam S_SIDE_GREEN  = 3'b010;
    localparam S_SIDE_YELLOW = 3'b011;

    localparam RED    = 3'b100;
    localparam YELLOW = 3'b010;
    localparam GREEN  = 3'b001;

    localparam GREEN_TIME  = 8;
    localparam YELLOW_TIME = 3;

    reg [2:0] state, next_state;
    reg [31:0] timer;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_MAIN_GREEN;
            timer <= 0;
        end else if (state != next_state) begin
            state <= next_state;
            timer <= 0;
        end else begin
            timer <= timer + 1;
        end
    end

    always @(*) begin
        next_state = state;
        case (state)
            S_MAIN_GREEN:
                if (timer >= GREEN_TIME && side_req)
                    next_state = S_MAIN_YELLOW;
            S_MAIN_YELLOW:
                if (timer >= YELLOW_TIME)
                    next_state = S_SIDE_GREEN;
            S_SIDE_GREEN:
                if (timer >= GREEN_TIME)
                    next_state = S_SIDE_YELLOW;
            S_SIDE_YELLOW:
                if (timer >= YELLOW_TIME)
                    next_state = S_MAIN_GREEN;
            default:
                next_state = S_MAIN_GREEN;
        endcase
    end

    always @(*) begin
        case (state)
            S_MAIN_GREEN: begin
                main_light = GREEN;
                side_light = RED;
            end
            S_MAIN_YELLOW: begin
                main_light = YELLOW;
                side_light = RED;
            end
            S_SIDE_GREEN: begin
                main_light = RED;
                side_light = GREEN;
            end
            S_SIDE_YELLOW: begin
                main_light = RED;
                side_light = YELLOW;
            end
            default: begin
                main_light = RED;
                side_light = RED;
            end
        endcase
    end

endmodule
