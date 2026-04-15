`timescale 1ns/1ps

module tb_digital_lock;

reg clk;
reg rst;
reg [3:0] digit;
reg key_valid;

wire unlock;
wire lockout;
wire [7:0] success_count;

// Instantiate DUT
digital_lock_system uut (
    .clk(clk),
    .rst(rst),
    .digit(digit),
    .key_valid(key_valid),
    .unlock(unlock),
    .lockout(lockout),
    .success_count(success_count)
);

// Clock generation (100 MHz → 10ns period)
always #5 clk = ~clk;

// Task to press a key
task press_key(input [3:0] d);
begin
    @(posedge clk);
    digit = d;
    key_valid = 1;
    @(posedge clk);
    key_valid = 0;
end
endtask

// ================= TEST SEQUENCE =================
initial
begin
    $dumpfile("digital_lock.vcd");
    $dumpvars(0, tb_digital_lock);

    // Initialize
    clk = 0;
    rst = 1;
    digit = 0;
    key_valid = 0;

    #20 rst = 0;

    // ================= TEST 1: CORRECT PASSWORD =================
    $display("TEST 1: Correct Password");
    press_key(1);
    #20;
    press_key(2);
    #20;
    press_key(3);
    #20;
    press_key(4);

    #50;

    // ================= TEST 2: WRONG PASSWORD =================
    $display("TEST 2: Wrong Attempts");
    press_key(9);
    #20;
    press_key(8);
    #20;
    press_key(7);

    #50;

    // ================= TEST 3: LOCKOUT =================
    $display("TEST 3: Trigger Lockout");
    press_key(5);
    #20;
    press_key(6);
    #20;
    press_key(7);  // 3rd wrong → lockout

    #200;

    // ================= TEST 4: AFTER LOCKOUT =================
    $display("TEST 4: After Lockout Recovery");
    #600;  // wait for lockout to end (scaled)

    press_key(1);
    #20;
    press_key(2);
    #20;
    press_key(3);
    #20;
    press_key(4);

    #100;

    // ================= TEST 5: TIMEOUT =================
    $display("TEST 5: Timeout Between Digits");
    press_key(1);
    #200;  // simulate delay > TIME_LIMIT (scaled)
    press_key(2);  // should reset FSM

    #100;

    $display("Simulation Finished");
    $finish;
end

endmodule
