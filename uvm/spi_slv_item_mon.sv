`ifndef SPI_SLV_ITEM_MON_SV
	`define SPI_SLV_ITEM_MON_SV
	
	class spi_slv_item_mon extends uvm_sequence_item;
		string result;
		
		string mosi_seq;
		
		int unsigned clock_rate;
		int unsigned csn_cycle;
		int unsigned miso_active;
 
		`uvm_object_utils(spi_slv_item_mon)
		
		
		function new (string name="");
			super.new(name);		
			
		endfunction
	
	
		function string result2string();
			result = $sformatf("spi_sclk is divided by: %0d, spi_csn was active for %0d cycles",
				clock_rate, csn_cycle);
		
			result = $sformatf("%s MOSI sequence: %s", result, mosi_seq);
			
			return result;
		endfunction
	endclass
	
	
`endif