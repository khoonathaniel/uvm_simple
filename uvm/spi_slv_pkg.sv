`ifndef SPI_SLV_PKG_SV
	`define SPI_SLV_PKG_SV
	
	`include "uvm_macros.svh"
	
	`include "spi_slv_if.sv"
	
	package spi_slv_pkg;
		import uvm_pkg::*;
		
		
		`include "spi_slv_defines.sv"
		
		`include "spi_slv_reset_handler.sv"
		
		`include "spi_slv_agent_config.sv"
		`include "spi_slv_item_drv.sv" 
		`include "spi_slv_item_mon.sv" 
		`include "spi_slv_cw_item_mon.sv" 
		`include "spi_slv_driver.sv"
		`include "spi_slv_monitor.sv"
		
		`include "spi_slv_sequencer.sv"
		 
		`include "spi_slv_sequence_random.sv"
		
		`include "spi_slv_agent.sv"
		
	
	endpackage
	
	
	
`endif