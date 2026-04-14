`ifndef SPI_CNTRL_AGENT_SV
	`define SPI_CNTRL_AGENT_SV
	
	class spi_cntrl_agent extends uvm_component implements spi_cntrl_reset_handler;
		spi_cntrl_agent_config agent_config;
		spi_cntrl_sequencer sequencer;
		spi_cntrl_driver driver;
		
		// TODO: create handles for monitor and coverage
		spi_cntrl_monitor monitor;
		spi_cntrl_coverage coverage;
		
		`uvm_component_utils(spi_cntrl_agent)
		
		function new(string name="", uvm_component parent);
			super.new(name, parent);
		 
		endfunction
	
	
		virtual function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			
			agent_config = spi_cntrl_agent_config::type_id::create("agent_config", this);
			 
			monitor = spi_cntrl_monitor::type_id::create("monitor", this);
			coverage = spi_cntrl_coverage::type_id::create("coverage", this);
			
			if(agent_config.get_active_passive() == UVM_ACTIVE) begin
				sequencer = spi_cntrl_sequencer::type_id::create("sequencer", this);
				driver = spi_cntrl_driver::type_id::create("driver", this);
			end
		endfunction
		
		
		
		virtual function void connect_phase(uvm_phase phase);
			spi_cntrl_vif vif;
			// virtual gpf_axil_if#(`AXI_ADDR_WIDTH, `AXI_DATA_WIDTH) vif;
			
			if (!uvm_config_db#(virtual spi_cntrl_if#(`D_WIDTH, `CLK_DIV, `DIV_WIDTH))::get(this, "", "vif", vif)) begin
				`uvm_fatal("BUILD_ERROR", "spi_cntrl_vif not set for agent")
			end
			else begin
				agent_config.set_vif(vif);
			end
			
			monitor.agent_config = agent_config;
			coverage.agent_config = agent_config;
				
			monitor.output_port.connect(coverage.port_item);	
				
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
				spi_cntrl_reset_handler reset_handler;
				
				// if castable, call their respective handle_reset
				if ($cast(reset_handler, children[idx])) begin
					reset_handler.handle_reset(phase);
				end
			end
		
		endfunction
		
		virtual task run_phase(uvm_phase phase);  
			forever begin 
				wait_reset_start(); 
				handle_reset(phase); 
				wait_reset_end(); 
			end
		endtask
	
	endclass
	
	
	
`endif