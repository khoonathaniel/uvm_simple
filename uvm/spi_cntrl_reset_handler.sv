`ifndef SPI_CNTRL_RESET_HANDLER_SV
	`define SPI_CNTRL_RESET_HANDLER_SV
	
	interface class spi_cntrl_reset_handler;
	
		pure virtual function void handle_reset(uvm_phase phase);
		
	endclass
	
	
`endif