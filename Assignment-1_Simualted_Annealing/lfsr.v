// to generate rnd for xnext​=x + delta ; here delta is random and bounded 
module lfsr 
(        
    input wire clk,
    input wire reset,
    output reg[15:0] rnd
    );
    wire feedback=rnd[15]^rnd[13]^rnd[12]^rnd[10];  //a common tap set
    
    always@(posedge clk or posedge reset) 
    begin
        if(reset) 
        begin
            // any non zero seed 
            rnd<=16'hACE1;
        end 

        else  
        begin
            rnd<={rnd[14:0], feedback};   
        end
    end 

endmodule       