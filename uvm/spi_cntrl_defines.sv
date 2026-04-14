`ifndef SPI_CNTRL_DEFINES_SV
	`define SPI_CNTRL_DEFINES_SV
	  
	`include "spi_cntrl_test_defines.sv" 
	
	typedef virtual spi_cntrl_if #(
		.D_WIDTH		(`D_WIDTH), 
		.CLK_DIV		(`CLK_DIV),
		.DIV_WIDTH		(`DIV_WIDTH) 
	) spi_cntrl_vif;
	 
	
	typedef enum bit {
		UVM_PASSIVE,
		UVM_ACTIVE
	} uvm_active_passive;
	
	typedef bit [`D_WIDTH-1:0] spi_data_out;
	typedef bit [`D_WIDTH-1:0] spi_data_in;
	
`endif