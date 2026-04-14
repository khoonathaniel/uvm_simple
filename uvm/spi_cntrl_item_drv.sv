`ifndef SPI_CNTRL_ITEM_DRV_SV
	`define SPI_CNTRL_ITEM_DRV_SV
	
	class spi_cntrl_item_drv extends uvm_sequence_item;
		rand spi_data_out data_in;
		
		rand int unsigned data_setup;
		
		// to store text log
		string result;
		
		
		constraint data_setup_c {
			soft data_setup <= 5;
		};
		
		`uvm_object_utils(spi_cntrl_item_drv)
		
		function new(string name="");
			super.new(name);
		endfunction
		
		virtual function string result2text();
			result = $sformatf("SPI data to be sent: %0x, with setup: %0d", data_in, data_setup ); 
			
			return result;
		endfunction
	
	
	endclass
	
`endif