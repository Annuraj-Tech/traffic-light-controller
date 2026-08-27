`timescale 1ns/1ps

module traffic_light_controller_tb;

    reg clk, rst_n, side_req;
    wire [2:0] main_light, side_light;

    traffic_light_controller uut (
        .clk(clk), .rst_n(rst_n), .side_req(side_req),
        .main_light(main_light), .side_light(side_light)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("traffic_light.vcd");
        $dumpvars(0, traffic_light_controller_tb);
        clk = 0; rst_n = 0; side_req = 0;
        #12 rst_n = 1;
        #40 side_req = 1;
        #300 $finish;
    end

    initial $monitor("t=%0t | main=%b side=%b | side_req=%b", $time, main_light, side_light, side_req);

endmodule
