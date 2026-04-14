`ifndef SPI_PKG_SV
	`define SPI_PKG_SV
	
	`include "uvm_macros.svh"
	
	`include "spi_cntrl_pkg.sv"
	`include "spi_slv_pkg.sv"
	
	package spi_pkg;
		import uvm_pkg::*;
		
		import spi_cntrl_pkg::*;
		import spi_slv_pkg::*;
	
		
		`include "spi_controller_env_config.sv"
		`include "spi_controller_model.sv";
		`include "spi_controller_scoreboard.sv";
	
	
		`include "spi_cntrl_env.sv"
		
	endpackage
	
	
`endif