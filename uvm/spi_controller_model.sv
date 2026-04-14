`ifndef SPI_CONTROLLER_MODEL_SV
	`define SPI_CONTROLLER_MODEL_SV
	
	`uvm_analysis_imp_decl(_in_cntrl)
	`uvm_analysis_imp_decl(_in_slv_cw)
		
		
	class spi_controller_model extends uvm_component;
		
		// queue of data to send
		spi_data_out data_to_send[$];
		//	queue of received data from slv 
		bit rx_buffer[$];
		
					
		bit [`D_WIDTH-1:0] data_out = {`D_WIDTH{1'b0}};	
		
		
		
		// handler for expected data from model 
		spi_slv_cw_item_mon exp_slv_item;  
		 
		`uvm_component_utils(spi_controller_model)
		
		// To receive information (item_mon) of different interfaces
		uvm_analysis_imp_in_cntrl#(spi_cntrl_item_mon, spi_controller_model) port_in_cntrl;
		uvm_analysis_imp_in_slv_cw#(spi_slv_cw_item_mon, spi_controller_model) port_in_slv_cw;
		
		// To send out information (spi slave item) to scoreboard
		uvm_analysis_port#(spi_slv_cw_item_mon) port_out_spi_slv_cw;
		
		// To send out information of deserialized MISO
		uvm_analysis_port#(spi_cntrl_item_mon ) port_out_spi_cntrl;
		// uvm_analysis_port#(spi_data_in) port_out_spi_cntrl;
		  
		protected process process_capture_input;
		protected process process_send_out_spi;
		
		
		function new(string name="", uvm_component parent);
			super.new(name, parent);		
			
			port_in_cntrl = new("port_in_cntrl", this);
			port_in_slv_cw = new("port_in_slv_cw", this);
			
			
			port_out_spi_slv_cw = new("port_out_spi_slv", this);
			port_out_spi_cntrl = new("port_out_spi_cntrl", this);
		endfunction
		
		// Write function associated with port_in_cntrl
		function void write_in_cntrl(spi_cntrl_item_mon item);
			if (item.get_running() == 1) begin
				capture_cntrl_input(item);   
			end
		endfunction
		
		// Write function associated with port_in_slv_cw
		function void write_in_slv_cw(spi_slv_cw_item_mon item);
			capture_slv_input(item);
		endfunction
		
		
		virtual task capture_cntrl_input(spi_cntrl_item_mon cntrl_item);
			fork 
				begin
					if (data_to_send.size() != 0) begin
						`uvm_error("MODEL_ERROR", "There is already an item in queue")
					end
				
					data_to_send.push_back(cntrl_item.data_in);
					`uvm_info("MODEL", $sformatf("Captured item with data %x to queue", cntrl_item.data_in), 
						UVM_HIGH) 
						
					send_out_spi(data_to_send.pop_front());	
				end
			join_none
		endtask
		
		virtual task capture_slv_input(spi_slv_cw_item_mon slv_cw_item);
			fork 
				begin 
				
					rx_buffer.push_back(slv_cw_item.miso_cw);
					`uvm_info("MODEL", $sformatf("Model received miso: %0b, there is now %0d items in queue",
						slv_cw_item.miso_cw, rx_buffer.size()), UVM_HIGH)
					
					if (rx_buffer.size() == `D_WIDTH) begin
						foreach (rx_buffer[i]) begin
							`uvm_info("MODEL", $sformatf("Walking rx_buffer : %0b ", rx_buffer[i]), UVM_HIGH)
							data_out = { data_out[`D_WIDTH-2 : 0], rx_buffer[i]};
						end 
						send_received_miso(data_out);	
						rx_buffer.delete();
					end
					
				end			
			join_none
		endtask
			
		virtual task send_out_spi(spi_data_out data); 
		
			int unsigned data_idx ;
			data_idx = 0;
			fork 
				begin 
					exp_slv_item = spi_slv_cw_item_mon::type_id::create("exp_slv_item", this);
						
					
					while (data_idx < `D_WIDTH) begin
						exp_slv_item.csn_cw = 0;
						exp_slv_item.mosi_cw = data[data_idx];
						exp_slv_item.clk_edge = data_idx + 1;
						
						port_out_spi_slv_cw.write(exp_slv_item);
						
						`uvm_info("MODEL", $sformatf("Model send_out_spi -> @clk: %0d, csn: %0b, mosi: %0b", exp_slv_item.clk_edge, 
							exp_slv_item.csn_cw, exp_slv_item.mosi_cw), UVM_HIGH)
						data_idx = data_idx + 1;
					end
				end
			join_none
		
		endtask 
		  
		
		virtual task send_received_miso(spi_data_out data_out);
			spi_cntrl_item_mon exp_item = spi_cntrl_item_mon::type_id::create("exp_item", this);
		
			fork 
				begin
					`uvm_info("MODEL", $sformatf("Sending out %0x on cntrl line", data_out), UVM_LOW)
					  
					exp_item.data_out = data_out;  
					port_out_spi_cntrl.write(exp_item);
					
				end
			join_none
		
		endtask
		
		
		virtual function void kill_process (ref process p);
			if (p != null) begin
				p.kill();
				p = null;
			end
		endfunction
		
		
		
		
		
		
		virtual function void capture_cntrl_input_nb (spi_cntrl_item_mon cntrl_item);
			if (process_capture_input != null) begin
				`uvm_error("MODEL_ERROR", "Trying to start more than one instance of capture_input_nb" )
			end
			
			process_capture_input =  process::self();
			
			capture_cntrl_input(cntrl_item);
			
			kill_process(process_capture_input);
		endfunction
		
	endclass

`endif