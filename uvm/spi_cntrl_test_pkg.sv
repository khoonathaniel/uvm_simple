`ifndef SPI_CNTRL_TEST_PKG
	`define SPI_CNTRL_TEST_PKG_SV
	
	`include "uvm_macros.svh"
	
	`include "spi_pkg.sv"
	
	package spi_cntrl_test_pkg;
		import uvm_pkg::*;
		
		import spi_pkg::*; 
		import spi_cntrl_pkg::*;
		import spi_slv_pkg::*;
		
		`include "spi_cntrl_test_defines.sv" 
		`include "spi_cntrl_test_simple.sv" 
		
	endpackage
	
	
	
`endif