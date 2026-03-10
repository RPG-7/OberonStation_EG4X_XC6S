`timescale 1ns / 1ps  // 1.2.2018
// register file, triple-port
//`define ASIC_IMPL
`define EG4_IMPL
module Registers(
  input clk,wr,
  input [3:0] rno0, rno1, rno2,
  input [31:0] din,
  output [31:0] dout0, dout1, dout2);
genvar i;
`ifdef EG4_IMPL
generate
    for(i=0;i<8;i=i+1)
    begin:RAM_GEN
    EG_LOGIC_DRAM16X4 #(
      .INIT_D0      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D0.  
      .INIT_D1      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D1.  
      .INIT_D2      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D2.  
      .INIT_D3      ( 16'h0000   )  //  DEFAULT 16'h0000.  Initial value of D3.  
    )rf_r0(
      .di           ( din[(i+1)*4-1:i*4]         ), //  4-Bit input. Write data.                    
      .waddr        ( rno0      ), //  4-Bit input. Write address.                 
      .wclk         ( clk       ), //  1-Bit input. Clock.                         
      .we           ( wr         ), //  1-Bit input. Write enable,high active.      
      .raddr        ( rno0      ), //  4-Bit input. Read address.                  
      .do           ( dout0[(i+1)*4-1:i*4]         )  //  4-Bit output. Read data.                     
    );
    
    EG_LOGIC_DRAM16X4 #(
      .INIT_D0      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D0.  
      .INIT_D1      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D1.  
      .INIT_D2      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D2.  
      .INIT_D3      ( 16'h0000   )  //  DEFAULT 16'h0000.  Initial value of D3.  
    )rf_r1(
      .di           ( din[(i+1)*4-1:i*4]         ), //  4-Bit input. Write data.                    
      .waddr        ( rno0      ), //  4-Bit input. Write address.                 
      .wclk         ( clk       ), //  1-Bit input. Clock.                         
      .we           ( wr         ), //  1-Bit input. Write enable,high active.      
      .raddr        ( rno1      ), //  4-Bit input. Read address.                  
      .do           ( dout1[(i+1)*4-1:i*4]         )  //  4-Bit output. Read data.                     
    );
    
    EG_LOGIC_DRAM16X4 #(
      .INIT_D0      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D0.  
      .INIT_D1      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D1.  
      .INIT_D2      ( 16'h0000   ), //  DEFAULT 16'h0000.  Initial value of D2.  
      .INIT_D3      ( 16'h0000   )  //  DEFAULT 16'h0000.  Initial value of D3.  
    )rf_r2(
      .di           ( din[(i+1)*4-1:i*4]         ), //  4-Bit input. Write data.                    
      .waddr        ( rno0      ), //  4-Bit input. Write address.                 
      .wclk         ( clk       ), //  1-Bit input. Clock.                         
      .we           ( wr         ), //  1-Bit input. Write enable,high active.      
      .raddr        ( rno2      ), //  4-Bit input. Read address.                  
      .do           ( dout2[(i+1)*4-1:i*4]         )  //  4-Bit output. Read data.                     
    );
    end

endgenerate
`else
generate    //triple port register file, duplicated LUT array
	for (i = 0; i < 32; i = i+1)
	begin: rf32
	RAM16X1D # (.INIT(16'h0000))
	rfb(
	.DPO(dout1[i]), // data out
	.SPO(dout0[i]),
	.A0(rno0[0]),   // R/W address, controls D and SPO
	.A1(rno0[1]),
	.A2(rno0[2]),
	.A3(rno0[3]),
	.D(din[i]),  // data in
	.DPRA0(rno1[0]), // read-only adr, controls DPO
	.DPRA1(rno1[1]),
	.DPRA2(rno1[2]),
	.DPRA3(rno1[3]),
	.WCLK(clk),
	.WE(wr));

	RAM16X1D # (.INIT(16'h0000))
	rfc(
	.DPO(dout2[i]), // data out
	.SPO(),
	.A0(rno0[0]),   // R/W address, controls D and SPO
	.A1(rno0[1]),
	.A2(rno0[2]),
	.A3(rno0[3]),
	.D(din[i]),  // data in
	.DPRA0(rno2[0]), // read-only adr, controls DPO
	.DPRA1(rno2[1]),
	.DPRA2(rno2[2]),
	.DPRA3(rno2[3]),
	.WCLK(clk),
	.WE(wr));
	end
endgenerate
`endif
endmodule

module RAM16X1D #(parameter INIT=16'h0000)(
    output DPO,
    output SPO,
    input A0,
    input A1,
    input A2,
    input A3,
    input D,
    input DPRA0,
    input DPRA1,
    input DPRA2,
    input DPRA3,
    input WCLK,
    input WE
`ifdef ASIC_IMPL
   ,input ARST

`endif
);

reg ram_core[15:0] /*synthesis ram_style=dram*/;
reg spo_reg;
assign SPO=spo_reg;
assign DPO=ram_core[{DPRA3,DPRA2,DPRA1,DPRA0}];
integer i;
`ifdef ASIC_IMPL
always@(posedge WCLK or posedge ARST)
if(ARST) begin
    for(i=0;i<16;i=i+1)
        ram_core[i]<=INIT[i];
end
else begin
    if(WE) begin
        ram_core[{A3,A2,A1,A0}]<=D;
    end
end

always@(posedge WCLK)
    spo_reg<=ram_core[{A3,A2,A1,A0}];
`else
initial
begin
    for(i=0;i<16;i=i+1)
        ram_core[i]<=INIT[i];
end
always@(posedge WCLK)
begin
    if(WE) begin
        ram_core[{A3,A2,A1,A0}]<=D;
    end
    spo_reg<=ram_core[{A3,A2,A1,A0}];
end
`endif
endmodule

