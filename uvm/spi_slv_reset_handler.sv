`ifndef SPI_SLV_RESET_HANDLER_SV
	`define SPI_SLV_RESET_HANDLER_SV
	
	
	interface class spi_slv_reset_handler;
	
		pure virtual function void handle_reset(uvm_phase phase);
		
	endclass
	 
`endif