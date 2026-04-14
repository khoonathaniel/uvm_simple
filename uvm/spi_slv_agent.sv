`ifndef SPI_SLV_AGENT_SV
	`define SPI_SLV_AGENT_SV
	
	class spi_slv_agent extends uvm_component implements spi_slv_reset_handler;
		spi_slv_agent_config agent_config;
		spi_slv_sequencer sequencer;
		spi_slv_driver driver;
		
		// TODO: create handles for monitor and coverage 
		spi_slv_monitor monitor;
		
		`uvm_component_utils(spi_slv_agent)
		
		function new(string name="", uvm_component parent);
			super.new(name, parent); 
		endfunction
	
	
		virtual function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			
			agent_config = spi_slv_agent_config::type_id::create("agent_config", this);
			
			// TODO instantiate monitor and coverage 
			monitor = spi_slv_monitor::type_id::create("monitor", this);
			
			if(agent_config.get_active_passive() == UVM_ACTIVE) begin
				sequencer = spi_slv_sequencer::type_id::create("sequencer", this);
				driver = spi_slv_driver::type_id::create("driver", this);
			end
		endfunction
		
		
		
		virtual function void connect_phase(uvm_phase phase);
			spi_slv_vif vif; 
			
			if (!uvm_config_db#(virtual spi_slv_if)::get(this, "", "slv_vif", vif)) begin
				`uvm_fatal("BUILD_ERROR", "spi_slv_vif not set for agent")
			end
			else begin
				agent_config.set_vif(vif);
			end
			
			monitor.agent_config = agent_config;
			// coverage.agent_config = agent_config;
				
			// monitor.output_port.connect(coverage.port_item);	
				
			if (agent_config.get_active_passive() == UVM_ACTIVE) begin
				driver.agent_config = agent_config;
				driver.seq_item_port.connect(sequencer.seq_item_export);
			end
		
		
		endfunction
		
		protected virtual task wait_reset_start();
			agent_config.wait_reset_start();
		endtask
	
		protected virtual task wait_reset_end();
			agent_config.wait_reset_end();
		endtask
	
		virtual function void handle_reset(uvm_phase phase);
			uvm_component children[$];
			
			get_children(children);
			
			// for each child, see if it implements handler
			foreach (children[idx]) begin
				spi_slv_reset_handler reset_handler;
				
				// if castable, call their respective handle_reset
				if ($cast(reset_handler, children[idx])) begin
					reset_handler.handle_reset(phase);
				end
			end
		
		endfunction
		
		virtual task run_phase(uvm_phase phase);  
			// forever begin 
				// wait_reset_start(); 
				// handle_reset(phase); 
				// wait_reset_end(); 
			// end
		endtask
	
	
	
	endclass
`endif