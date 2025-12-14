module sa_top #(
    parameter FRAC = 12,
    parameter ITER_MAX = 16'd1500
)(
    input  wire clk,
    input  wire reset,
    input  wire start,

    output reg  done,
    output reg  signed [15:0] best_x,      // Q4.12
    output reg  signed [31:0] best_cost    // ts Q20.12 ig
);


// cost and function i/p 
reg  signed [15:0] x_current;
wire signed [31:0] cost_current;
reg  signed [15:0] x_next;
wire signed [31:0] cost_next;

// temperature 
reg signed [31:0] T;
localparam signed [31:0] T_MIN = 32'sd1 <<< FRAC;
localparam signed [31:0] T_DEC = 32'sd1 <<< (FRAC-4);


// delta cost for probability calculation and delta_x for neighbour (x_next) generation
// cost_next - cost_current
wire signed [31:0] delta_cost;
assign delta_cost = cost_next - cost_current;


// instantiating the func module to calc the cost
cost_fn #(FRAC) C0 (
    .x    (x_current),
    .cost (cost_current)
);

cost_fn #(FRAC) C1 (
    .x    (x_next),
    .cost (cost_next)
);


// instantiating the lfsr module to generate random integers
wire [15:0] rnd;
lfsr rng (
    .clk   (clk),
    .reset (reset),
    .rnd   (rnd)
);


// Take 9 bits → range [0..511]
wire [8:0] rnd_mag = rnd[8:0];

// Center around zero → [-256 .. +255]
wire signed [9:0] delta_raw = $signed({1'b0, rnd_mag}) - 10'sd256;

// Scale to Q4.12 step (optional)
wire signed [15:0] delta = delta_raw <<< 2; // multiply by 4 → step size control



// states
localparam S_IDLE   = 2'd0;
localparam S_NEIGH  = 2'd1;
localparam S_ACCEPT = 2'd2;
localparam S_FIN    = 2'd3;

reg [1:0] state;
reg [1:0] next_state;


// counter for the number of iterations
reg [15:0] iter;


// next state combinational logic
always @(*) 
begin
    next_state = state;
    case (state)
        S_IDLE:   if (start)        next_state = S_NEIGH;
        S_NEIGH:                  next_state = S_ACCEPT;
        S_ACCEPT: next_state = (iter >= ITER_MAX) ? S_FIN : S_NEIGH;
        S_FIN:    if (!start)       next_state = S_IDLE;
        default:                  next_state = S_IDLE;
    endcase
end


// sequential logic
always @(posedge clk or posedge reset)
begin
    if (reset)
    begin
        state      <= S_IDLE;
        done       <= 1'b0;
        iter       <= 0;
        best_x     <= 0;
        best_cost  <= 32'sh7FFFFFFF;
        x_current  <= 0;
        x_next     <= 0;
        T          <= 32'sd8 <<< FRAC;   // high temperature for more exploration in the start
    end 
    else 
    begin
        state <= next_state;

        case (state)

            S_IDLE : 
            begin
                done      <= 0;
                iter      <= 0;
                x_current <= 16'sd0;
                best_x    <= x_current;
                best_cost <= 32'sh7FFFFFFF;
                T         <= 32'sd8 <<< FRAC;
            end


            S_NEIGH :
            begin
                x_next <= x_current + delta;
            end


            S_ACCEPT :
            begin
                if (cost_next <= cost_current) 
                begin
                    x_current <= x_next;

                    if (cost_next < best_cost)
                    begin
                        best_cost <= cost_next;
                        best_x    <= x_next;
                    end
                end
                else 
                begin
                    if (delta_cost != 0) 
                    begin
                        if (rnd < (T / delta_cost)) // TODO : probabilistic uphill acceptance
                            x_current <= x_next;
                    end
                end

                // Temperature cooling
                if (T > T_MIN)
                    T <= T - T_DEC;

                iter <= iter + 1;
            end


            S_FIN :
            begin
                done <= 1;
            end

        endcase
    end
end
    
endmodule
