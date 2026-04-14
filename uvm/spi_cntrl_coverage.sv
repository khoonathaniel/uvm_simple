`ifndef SPI_CNTRL_COVERAGE_SV
	`define SPI_CNTRL_COVERAGE_SV
	
	`uvm_analysis_imp_decl(_item)
	
	virtual class spi_cntrl_cover_index_wrapper_base extends uvm_component;
		pure virtual function void sample(int unsigned value);
		
		`uvm_component_utils(spi_cntrl_cover_index_wrapper_base)
		
		function new(string name="", uvm_component parent);
			super.new(name, parent);
		endfunction
		
	endclass
	
	
	class spi_cntrl_cover_index_wrapper#(int unsigned WIDTH=`D_WIDTH) extends spi_cntrl_cover_index_wrapper_base;
  
		`uvm_component_param_utils(spi_cntrl_cover_index_wrapper#(`D_WIDTH))
		
		covergroup cover_index with function sample(int unsigned value);
			option.per_instance = 1;
			
			index : coverpoint value{
				option.comment = "Index cover";
				
				bins values[`D_WIDTH] = {[0:`D_WIDTH-1]};
			}
		endgroup
		
		function new (string name="", uvm_component parent);
			super.new(name, parent);
			
			cover_index = new(); 
			cover_index.set_inst_name($sformatf("%s_%s", get_full_name(), "cover_index"));
		endfunction
		
		virtual function void sample( int unsigned value);
			cover_index.sample(value);
		endfunction
		
	endclass 
	
	
	
	
	class spi_cntrl_coverage extends uvm_component;
		spi_cntrl_agent_config agent_config; 
		
		uvm_analysis_imp_item#(spi_cntrl_item_mon, spi_cntrl_coverage) port_item;
		
		spi_cntrl_cover_index_wrapper#(`D_WIDTH) spi_cntrl_data_in_0;
		spi_cntrl_cover_index_wrapper#(`D_WIDTH) spi_cntrl_data_in_1;
		spi_cntrl_cover_index_wrapper#(`D_WIDTH) spi_cntrl_data_out_0;
		spi_cntrl_cover_index_wrapper#(`D_WIDTH) spi_cntrl_data_out_1;
		
		`uvm_component_utils(spi_cntrl_coverage)
		 
		
		
		covergroup cover_item with function sample(spi_cntrl_item_mon item_mon);
			option.per_instance = 1;
			// TODO: add coverpoint
			
		endgroup
		
		function new (string name="", uvm_component parent);
			super.new(name, parent);
			
			port_item = new("port_item", this);
			
			
			cover_item = new();
			cover_item.set_inst_name($sformatf("%s_%s", get_full_name(), "cover_item")); 
		endfunction
		
		virtual function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			
			spi_cntrl_data_in_0 = spi_cntrl_cover_index_wrapper#(`D_WIDTH)::type_id::create("spi_cntrl_data_in_0", this);
			spi_cntrl_data_in_1 = spi_cntrl_cover_index_wrapper#(`D_WIDTH)::type_id::create("spi_cntrl_data_in_1", this);
			spi_cntrl_data_out_0 = spi_cntrl_cover_index_wrapper#(`D_WIDTH)::type_id::create("spi_cntrl_data_out_0", this);
			spi_cntrl_data_out_1 = spi_cntrl_cover_index_wrapper#(`D_WIDTH)::type_id::create("spi_cntrl_data_out_1", this);
			
		endfunction
		
		 
		
		virtual function void write_item(spi_cntrl_item_mon t); 
			cover_item.sample(t);
			
			
			for (int i=0; i<`D_WIDTH; i++) begin
				if(t.data_in[i] == 0) begin
					spi_cntrl_data_in_0.sample(i);
				end
				else begin
					spi_cntrl_data_in_1.sample(i); 
				end
			
			end
			
			for (int j=0; j<`D_WIDTH; j++) begin
				if(t.data_out[j] == 0) begin
					spi_cntrl_data_out_0.sample(j);
				end
				else begin
					spi_cntrl_data_out_1.sample(j); 
				end
			
			end
			
			
		endfunction

	
	endclass
	
	
`endif