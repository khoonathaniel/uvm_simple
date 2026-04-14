`ifndef SPI_CNTRL_SEQUENCE_SINGLE_SV
	`define SPI_CNTRL_SEQUENCE_SINGLE_SV
	
	class spi_cntrl_sequence_single extends uvm_sequence#(.REQ(spi_cntrl_item_drv));
	
		// binds this sequence to spi_cntrl_sequencer
		`uvm_declare_p_sequencer(spi_cntrl_sequencer)
		
		`uvm_object_utils(spi_cntrl_sequence_single)
		
		function new(string name="");
			super.new(name); 
		endfunction
		
		virtual task body();
			spi_cntrl_item_drv item_drv;
			 
			begin
				 
				`uvm_do(item_drv)
				// `uvm_do_with(item_drv, {item_drv.rw == AXI_WRITE; })
				
			end
		endtask
	
	endclass	
	
	
	
`endif