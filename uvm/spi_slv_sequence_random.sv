`ifndef SPI_SLV_SEQUENCE_RANDOM_SV
	`define SPI_SLV_SEQUENCE_RANDOM_SV
	
	class spi_slv_sequence_random extends uvm_sequence#(.REQ(spi_slv_item_drv));
	
		`uvm_declare_p_sequencer(spi_slv_sequencer)
		
		`uvm_object_utils(spi_slv_sequence_random)
		
		function new(string name="");
			super.new(name);
		endfunction
		
		virtual task body();
			spi_slv_item_drv item_drv;
			
			begin
				`uvm_do(item_drv)
			end
		endtask 
	endclass
	
	
	
`endif