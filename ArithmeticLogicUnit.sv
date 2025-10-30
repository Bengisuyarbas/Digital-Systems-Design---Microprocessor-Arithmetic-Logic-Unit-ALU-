// ArithmeticLogicUnit
// This is a basic implementation of the essential operations needed
// in the ALU. Adding futher instructions to this file will increase 
// your marks.

// Load information about the instruction set. 
import InstructionSetPkg::*;
// Define the connections into and out of the ALU.
module ArithmeticLogicUnit
(
	// The Operation variable is an example of an enumerated type and
	// is defined in InstructionSetPkg.
	input eOperation Operation,
	
	// The InFlags and OutFlags variables are examples of structures
	// which have been defined in InstructionSetPkg. They group together
	// all the single bit flags described by the Instruction set.
	input  sFlags    InFlags,
	output sFlags    OutFlags,
	
	// All the input and output busses have widths determined by the 
	// parameters defined in InstructionSetPkg.
	input  signed [ImmediateWidth-1:0] InImm,
	
	// InSrc and InDest are the values in the source and destination
	// registers at the start of the instruction.
	input  signed [DataWidth-1:0] InSrc,
	input  signed [DataWidth-1:0]	InDest,
	
	// OutDest is the result of the ALU operation that is written 
	// into the destination register at the end of the operation.
	output logic signed [DataWidth-1:0] OutDest
);




	
	//reg [DataWidth-1:0] temp; //temorary DataWidth-1:0 storage
	
	
	

	// This block allows each OpCode to be defined. Any opcode not
	// defined outputs a zero. The names of the operation are defined 
	// in the InstructionSetPkg. 
	always_comb
	begin
	
		// By default the flags are unchanged. Individual operations
		// can override this to change any relevant flags.
		OutFlags  = InFlags;
		
		// The basic implementation of the ALU only has the NAND and
		// ROL operations as examples of how to set ALU outputs 
		// based on the operation and the register / flag inputs.
		case(Operation)		
		
			ROL:     {OutFlags.Carry,OutDest} = {InSrc,InFlags.Carry};	
			
			NAND:    OutDest = ~(InSrc & InDest);

			LIL:	 OutDest = $signed(InImm);

			LIU:
				begin
					if (InImm[ImmediateWidth - 1] ==  1)
						OutDest = {InImm[ImmediateWidth - 2:0], InDest[ImmediateHighStart - 1:0]};
					else if  (InImm[ImmediateWidth - 1] ==  0)	
						OutDest = $signed({InImm[ImmediateWidth - 2:0], InDest[ImmediateMidStart - 1:0]});
					else
						OutDest = InDest;	
				end


			// ***** ONLY CHANGES BELOW THIS LINE ARE ASSESSED *****
			// Put your instruction implementations here.
			NOR:		OutDest = ~(InSrc | InDest);
			
			MOVE:		OutDest = InSrc;
			
			ROR:		{OutDest,OutFlags.Carry} = {InFlags.Carry,InSrc};
			
			ADC:	
				begin
					{OutFlags.Carry,OutDest} = InDest + InSrc + InFlags.Carry;
					
					
						if (OutDest == 0)
							OutFlags.Zero = 1;
						else
							OutFlags.Zero = 0;
					
					
					
						if (OutDest < 0)
							OutFlags.Negative = 1;
						else
							OutFlags.Negative = 0;
					
						
						
					
						if ((InSrc[DataWidth-1] == 0) & (InDest[DataWidth-1] == 0) & (OutDest[DataWidth-1] == 1))
							OutFlags.Overflow = 1;
						else if ((InSrc[DataWidth-1] == 1) & (InDest[DataWidth-1] == 1) & (OutDest[DataWidth-1] == 0))
							OutFlags.Overflow = 1;
						else
							OutFlags.Overflow = 0;
							
						OutFlags.Parity = ~(^OutDest);
					
				end
			
			SUB:	
				begin
					{OutFlags.Carry,OutDest} = InDest - (InSrc + InFlags.Carry);
					
					
						if (OutDest == 0)
							OutFlags.Zero = 1;
						else
							OutFlags.Zero = 0;
					
					
					
						if (OutDest < 0)
							OutFlags.Negative = 1;
						else
							OutFlags.Negative = 0;
					
						
						
					
						if ((InSrc[DataWidth-1] == 1) & (InDest[DataWidth-1] == 0) & (OutDest[DataWidth-1] == 1))
							OutFlags.Overflow = 1;
						else if ((InSrc[DataWidth-1] == 0) & (InDest[DataWidth-1] == 1) & (OutDest[DataWidth-1] == 0))
							OutFlags.Overflow = 1;
						else
							OutFlags.Overflow = 0;
							
						OutFlags.Parity = ~(^OutDest);
					
				end
			
			DIV:
				begin
					if (InSrc != 0)
						OutDest = $signed(InDest) / $signed(InSrc);
					else 
						OutDest=0;
						
					if (OutDest == 0)
							OutFlags.Zero = 1;
					else
							OutFlags.Zero = 0;
						
						
						
					if (OutDest < 0)
						OutFlags.Negative = 1;
					else
						OutFlags.Negative = 0;
								
					OutFlags.Parity = ~(^OutDest);
				end
				
			MOD:
				begin
					if (InSrc != 0)
						OutDest = $signed(InDest) % $signed(InSrc);
					else 
						OutDest=0;
						
					if (OutDest == 0)
							OutFlags.Zero = 1;
					else
							OutFlags.Zero = 0;
																				
					if (OutDest < 0)
						OutFlags.Negative = 1;
					else
						OutFlags.Negative = 0;
								
					OutFlags.Parity = ~(^OutDest);
				end
			
			MUL:
				begin
				//OutDest = [DataWidth-1: ((DataWidth/2)-1)] {$signed(InDest) * $signed(InSrc)};
				
				//OutDest = [((DataWidth/2)-1) : 0] 
				
				//temp = {$signed(InDest) * $signed(InSrc)};
				//OutDest = {zeros(DataWidth-1: ((DataWidth/2)-1)) , temp[((DataWidth/2)-1) : 0]} //////
				
					OutDest = $signed(InDest) * $signed(InSrc);
				
				
				
					if (OutDest == 0)
							OutFlags.Zero = 1;
					else
							OutFlags.Zero = 0;
																				
					if (OutDest < 0)
						OutFlags.Negative = 1;
					else
						OutFlags.Negative = 0;
								
					OutFlags.Parity = ~(^OutDest);
				end
				
			MUH:
				begin
				//OutDest = [DataWidth-1: ((DataWidth/2)-1)] {$signed(InDest) * $signed(InSrc)};
				
				//OutDest = [((DataWidth/2)-1) : 0] 
				
				//temp = {$signed(InDest) * $signed(InSrc)};
				//OutDest = {zeros(DataWidth-1: ((DataWidth/2)-1)) , temp[((DataWidth/2)-1) : 0]} //////
					if (DataWidth == 16)
						OutDest = {16'b0,$signed(InDest)} * $signed(InSrc) >> DataWidth;
					else
						OutDest = {4'b0,$signed(InDest)} * $signed(InSrc) >> DataWidth;
				
				
				
					if (OutDest == 0)
							OutFlags.Zero = 1;
					else
							OutFlags.Zero = 0;
																				
					if (OutDest < 0)
						OutFlags.Negative = 1;
					else
						OutFlags.Negative = 0;
								
					OutFlags.Parity = ~(^OutDest);
				end
			
			// ***** ONLY CHANGES ABOVE THIS LINE ARE ASSESSED	*****		
			
			default:	OutDest = '0;
			
		endcase;
	end

endmodule
