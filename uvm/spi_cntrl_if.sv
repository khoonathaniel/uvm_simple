`ifndef SPI_CNTRL_IF_SV
	`define SPI_CNTRL_IF_SV
	
	interface spi_cntrl_if #(
		parameter D_WIDTH		= 24, 	
		parameter CLK_DIV		= 2,
		parameter DIV_WIDTH		= 1
	) ( 
		input clk 
	);
		logic reset;
		
		logic [D_WIDTH-1:0] data_in;
		logic valid_in;
					 
		logic [D_WIDTH-1:0] data_out;	
		logic valid_out;	 
		logic data_ack;	 
					
		logic busy; 
		
		
		initial begin
			// Rule 1: data width must be a multiple of 8 
			assert((D_WIDTH % 8) == 0) else
			$error("Transaction data width is not a multiple of 8!!!");
			
			// Rule 2: clock division must be more than 1
			assert(CLK_DIV > 1) else
			$error("Clock division of 1 is not supported!!!");
			
		
			// Rule 3: clock division must be a multiple of 2
			assert(CLK_DIV % 2 == 0) else
			$error("Clock division must be a multiple of 2!!!");
		
		
			// Rule 4: DIV_WIDTH must be larger thn clog2(clk_div)
			assert(DIV_WIDTH >= $clog2(CLK_DIV)) else
			$error($sformatf("width of clock division register: %0d, does not accommodate division of %0d",
				DIV_WIDTH, CLK_DIV));
		
		end
		
		
		
		// Rule 5: valid_in can only be asserted when the interface is not busy
		property valid_not_busy_p;
			@(posedge clk) disable iff (reset == 1)
			valid_in |-> (busy == 0);
		endproperty
		
		valid_not_busy_a : assert property (valid_not_busy_p) else
		$error("valid_in is asserted when the DUT is busy");
		
		
		
		// Rule 6: valid_out must be asserted before data_ack is raised. i.e. ack must stay low
		property ack_valid_high_p;
			@(posedge clk) disable iff(reset == 1)
			$rose(data_ack) |-> valid_out;
		endproperty
		
		ack_valid_high_a : assert property (ack_valid_high_p) else
		$error("data_ack is asserted at an invalid time!!!");
		
		
		
		// Rule 7: data_ack must be asserted n cycles after valid_out is asserted
		property valid_out_wd_p;
			@(posedge clk) disable iff(reset == 1)
			$rose(valid_out) |-> ##[0:10] data_ack;
		endproperty
		
		valid_out_wd_a : assert property (valid_out_wd_p) else
		$error("valid_out is not asserted after data_ack!!!");
		
		
		// Rule 8: data_in must be a known value when valid_in is high
		property data_known_p;
			@(posedge clk) disable iff(reset == 1)
			valid_in |-> ($isunknown(data_in) == 0);
		endproperty
		
		data_known_a: assert property (data_known_p) else 
		$error("data_in is an unknown value during valid_in high!!!");
		
	endinterface
	
	
`endif
