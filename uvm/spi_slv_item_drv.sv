`ifndef SPI_SLV_ITEM_DRV_SV
	`define SPI_SLV_ITEM_DRV_SV
	
	class spi_slv_item_drv extends uvm_sequence_item;
		rand spi_data_in slv_data;
		
		rand int unsigned inactive_cycle; 
		
		constraint inactive_c {
			soft inactive_cycle <= `D_WIDTH;
		}
		
		
		string result;
		
		`uvm_object_utils(spi_slv_item_drv)
		
		function new(string name="");
			super.new(name);
		endfunction
	
		virtual function string result2text();
			result = $sformatf("SPI data sent by slave : %0x, %0d cycles after csn"
				, slv_data, inactive_cycle);
						
			return result;
		
		endfunction
	
	endclass
	
	
`endif