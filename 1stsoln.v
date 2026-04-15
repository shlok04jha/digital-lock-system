module digital_lock_system (
    input clk,
    input rst,
    input [3:0] digit,
    input key_valid,
    output reg unlock,
    output reg lockout,
    output reg [7:0] success_count
);

// ================= PARAMETERS =================
parameter CLK_FREQ     = 100_000_000;   // 100 MHz
parameter TIME_LIMIT   = CLK_FREQ;      // 1 second per digit
parameter LOCKOUT_TIME = 5 * CLK_FREQ;  // 5 second lockout

// ================= STATE DECLARATION =================
localparam IDLE    = 3'd0,
           S1      = 3'd1,
           S2      = 3'd2,
           S3      = 3'd3,
           LOCK    = 3'd4;

reg [2:0] state;

// ================= REGISTERS =================
reg [26:0] timer;
reg [28:0] lock_timer;
reg [1:0] wrong_attempts;

// ================= MAIN LOGIC =================
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        state <= IDLE;
        unlock <= 0;
        lockout <= 0;
        timer <= 0;
        lock_timer <= 0;
        wrong_attempts <= 0;
        success_count <= 0;
    end
    else
    begin
        unlock <= 0;

        // ================= LOCKOUT STATE =================
        if (state == LOCK)
        begin
            lockout <= 1;
            lock_timer <= lock_timer + 1;

            if (lock_timer >= LOCKOUT_TIME)
            begin
                state <= IDLE;
                lockout <= 0;
                lock_timer <= 0;
                wrong_attempts <= 0;
            end
        end
        else
        begin
            lockout <= 0;

            // ================= TIMER LOGIC =================
            if (key_valid)
                timer <= 0;
            else
                timer <= timer + 1;

            if (timer >= TIME_LIMIT)
                state <= IDLE;

            // ================= FSM =================
            if (key_valid)
            begin
                case(state)

                IDLE:
                begin
                    if (digit == 4'd1)
                        state <= S1;
                    else
                        wrong_attempts <= wrong_attempts + 1;
                end

                S1:
                begin
                    if (digit == 4'd2)
                        state <= S2;
                    else
                    begin
                        state <= IDLE;
                        wrong_attempts <= wrong_attempts + 1;
                    end
                end

                S2:
                begin
                    if (digit == 4'd3)
                        state <= S3;
                    else
                    begin
                        state <= IDLE;
                        wrong_attempts <= wrong_attempts + 1;
                    end
                end

                S3:
                begin
                    if (digit == 4'd4)
                    begin
                        unlock <= 1;
                        success_count <= success_count + 1;
                        state <= IDLE;
                        wrong_attempts <= 0;
                    end
                    else
                    begin
                        state <= IDLE;
                        wrong_attempts <= wrong_attempts + 1;
                    end
                end

                endcase

                // Lock after 3 wrong attempts
                if (wrong_attempts >= 3)
                begin
                    state <= LOCK;
                    wrong_attempts <= 0;
                end
            end
        end
    end
end

endmodule
