`ifndef SPI_SLV_IF_SV
	`define SPI_SLV_IF_SV
	
	interface spi_slv_if (
	
		input clk
	);
		logic reset;
	
		logic spi_sclk;
		logic spi_csn;
		logic spi_mosi;
		logic spi_miso;
	
	endinterface
	
	// Rule 1: MOSI must only transmit when CSn is enabled
	property mosi_active_p;
		@(posedge clk) disable iff (reset == 1)
		($stable(spi_mosi) == 0) |-> (spi_csn == 0);		
	endproperty
	
	mosi_active_a : assert property (mosi_active_p) else
	$error("MOSI is active when CSn is not enabled");
	
	
	// Rule 2: MISO must only transmit when CSn is enabled
	property miso_active_p;
		@(posedge clk) disable iff (reset == 1)
		($stable(spi_miso) == 0) |-> (spi_csn == 0);		
	endproperty
	
	miso_active_a : assert property (miso_active_p) else
	$error("MISO is active when CSn is not enabled");
	
	 
	// Rule 3: MOSI must be in a known state when CSn is enabled
	property mosi_known_p;
		@(posedge clk) disable iff (reset == 1)
		(spi_csn == 0) |-> ($isunknown(spi_mosi) == 0);
	endproperty
	
	mosi_known_a : assert property (mosi_known_p) else
	$error("MOSI is transmitting unknown values while enabled");
	
	
	
`endif