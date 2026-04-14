`ifndef SPI_SLV_CW_ITEM_MON_SV
	`define SPI_SLV_CW_ITEM_MON_SV
	
	class spi_slv_cw_item_mon extends uvm_sequence_item;
		
		bit csn_cw;
		bit mosi_cw; 
		bit miso_cw; 
		
		int unsigned clk_edge;
		
		string result;
		
		`uvm_object_utils(spi_slv_cw_item_mon)
	
		function new(string name="");
			super.new(name); 
		endfunction
	
		virtual function string result2string();
			result = $sformatf("\t<MONITOR_ITEM> <CW> @clk_edge: %0d, csn: %b, MOSI: %b, MISO: %b",
				clk_edge, csn_cw, mosi_cw, miso_cw);
		
			return result;
		endfunction
	
	endclass
	
`endif