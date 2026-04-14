`ifndef SPI_CNTRL_PKG_SV
	`define SPI_CNTRL_PKG_SV
	
	`include "uvm_macros.svh"
	
	`include "spi_cntrl_if.sv"
	
	package spi_cntrl_pkg;
		import uvm_pkg::*;
		
		`include "spi_cntrl_defines.sv"
	
		`include "spi_cntrl_reset_handler.sv"
	
		`include "spi_cntrl_agent_config.sv"
		`include "spi_cntrl_item_drv.sv"
		`include "spi_cntrl_item_mon.sv"
		`include "spi_cntrl_driver.sv"
		`include "spi_cntrl_monitor.sv"
		`include "spi_cntrl_sequencer.sv"
		`include "spi_cntrl_coverage.sv"
		
		`include "spi_cntrl_sequence_single.sv"
		
		`include "spi_cntrl_agent.sv"
		 
		
	
	endpackage
	
	
`endif