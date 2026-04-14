`ifndef SPI_SLV_DEFINES_SV
	`define SPI_SLV_DEFINES_SV
	
	`include "spi_cntrl_test_defines.sv"
	
	typedef virtual spi_slv_if spi_slv_vif;	
	
	typedef enum bit {
		UVM_PASSIVE,
		UVM_ACTIVE
	} uvm_active_passive;
	
	typedef bit [`D_WIDTH-1:0] spi_data_in;
`endif