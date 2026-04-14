`ifndef SPI_CNTRL_TEST_EMPTY_SV
	`define SPI_CNTRL_TEST_EMPTY_SV
	
	class spi_cntrl_test_empty extends uvm_test; 
		spi_cntrl_vif vif; 
				
		spi_cntrl_sequence_single spi_cntrl_seq_single;
		
		
		`uvm_component_utils(spi_cntrl_test_empty)
		 
		spi_cntrl_env env;
		
		function new(string name="", uvm_component parent);
			super.new(name,parent);		
		endfunction
		
		virtual function void build_phase (uvm_phase phase);
			super.build_phase(phase);
			
			env = spi_cntrl_env::type_id::create("env", this); 
			
		endfunction  
	endclass	
	
	
	
`endif