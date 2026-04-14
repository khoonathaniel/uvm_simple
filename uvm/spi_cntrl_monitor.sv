`ifndef SPI_CNTRL_MONITOR_SV
	`define SPI_CNTRL_MONITOR_SV
		
	class spi_cntrl_monitor extends uvm_monitor implements spi_cntrl_reset_handler;
		spi_cntrl_agent_config agent_config;
		
		uvm_analysis_port#(spi_cntrl_item_mon) output_port;
		
		protected process process_collect_transactions;
		
	
		`uvm_component_utils(spi_cntrl_monitor)
		
		
		int unsigned busy_cycle;
		 
		bit [`D_WIDTH-1:0] deserial_data_MOSI;
		 
		string result;
		
		
		function new (string name, uvm_component parent);
			super.new(name, parent);	
			output_port = new("output_port", this);
		endfunction
		
		
		virtual task wait_reset_start();
			agent_config.wait_reset_start();
		endtask
		
		virtual task wait_reset_end();
			agent_config.wait_reset_end();
		endtask
		
		protected virtual task collect_transactions();
			process_collect_transactions = process::self();
			
			forever begin 
				collect_transaction();
			end
		endtask
		
		
		protected virtual task collect_transaction();
			spi_cntrl_vif vif = agent_config.get_vif();
			
			spi_cntrl_item_mon item_mon;
			item_mon = spi_cntrl_item_mon::type_id::create("item_mon", this);
			 
					
			@(posedge vif.valid_in);
			
			@(posedge vif.clk);
			item_mon.data_in = vif.data_in; 
			 
			item_mon.set_running(1);
			 
			output_port.write(item_mon);
			
			wait(vif.valid_out);
			item_mon.data_out = vif.data_out;
			
			item_mon.set_running(0); 
			
			output_port.write(item_mon);  
			
			
			`uvm_info("CNTRL_MONITOR", $sformatf("%s", item_mon.result2string()), UVM_LOW) 
		endtask
		
		virtual task run_phase(uvm_phase phase);
			wait_reset_start();
			
			forever begin
				fork 
					begin
						wait_reset_end();
						collect_transactions();
						
						disable fork;
					end
				join
				 
			end
		endtask
		
		virtual function void handle_reset(uvm_phase phase);
			// Kill process if running during reset
			if (process_collect_transactions != null) begin
				process_collect_transactions.kill();
				process_collect_transactions = null;
			end 
		endfunction
	
	
	
	endclass;
	
	
	
`endif