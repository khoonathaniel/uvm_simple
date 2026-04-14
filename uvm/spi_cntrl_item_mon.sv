`ifndef SPI_CNTRL_ITEM_MON_SV
	`define SPI_CNTRL_ITEM_MON_SV
	
	class spi_cntrl_item_mon extends uvm_sequence_item;
		spi_data_out data_in;
		spi_data_in data_out;
		 
		string result;
		int unsigned data_setup;
		 
		local bit running;
		 
		`uvm_object_utils(spi_cntrl_item_mon)
		
		function new (string name="");
			super.new(name);
		endfunction
	
	
	
		function string result2string();
			result = $sformatf("data sent: %x with setup: %0d", 
				data_in, data_setup);
			
			return result;
		endfunction
	
		virtual function bit get_running();
			return running;
		endfunction
		
		virtual function void set_running( bit value );
			running = value;
		endfunction
	
	endclass
	
	
	
	
`endif