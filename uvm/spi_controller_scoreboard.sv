`ifndef SPI_CONTROLLER_SCOREBOARD_SV
	`define SPI_CONTROLLER_SCOREBOARD_SV
	
	`uvm_analysis_imp_decl(_in_model_slv_cw)
	`uvm_analysis_imp_decl(_in_agent_slv_cw)
	
	`uvm_analysis_imp_decl(_in_model_cntrl)
	`uvm_analysis_imp_decl(_in_agent_cntrl)
	
	class spi_controller_scoreboard extends uvm_component; 
		int unsigned threshold;
		
		spi_slv_vif slv_vif;
		spi_cntrl_vif cntrl_vif;
		 
		spi_controller_env_config env_config;
		
		uvm_analysis_imp_in_model_slv_cw#(spi_slv_cw_item_mon, spi_controller_scoreboard ) port_in_model_slv_cw;
		uvm_analysis_imp_in_agent_slv_cw#(spi_slv_cw_item_mon, spi_controller_scoreboard) port_in_agent_slv_cw;
		
		// uvm_analysis_imp_in_model_cntrl#(spi_data_in, spi_controller_scoreboard) port_in_model_cntrl;
		uvm_analysis_imp_in_model_cntrl#(spi_cntrl_item_mon, spi_controller_scoreboard) port_in_model_cntrl;
		uvm_analysis_imp_in_agent_cntrl#(spi_cntrl_item_mon, spi_controller_scoreboard) port_in_agent_cntrl;
		
		`uvm_component_utils(spi_controller_scoreboard)
	
		spi_cntrl_item_mon cntrl_exp_response;
				
		protected spi_slv_cw_item_mon exp_slv_cw_items[$];
		protected spi_cntrl_item_mon exp_cntrl_items[$];
	
		// a queue of processes of incoming slv_cw_items from model
		local process model_slv_cw_processes[$];
		local process model_cntrl_processes[$];
			
		spi_slv_cw_item_mon exp_item;
	
		function new(string name="", uvm_component parent);
			super.new(name, parent);
			
			port_in_model_slv_cw = new("port_in_model_slv_cw", this);
			port_in_agent_slv_cw = new("port_in_agent_slv_cw", this);
			
			port_in_model_cntrl = new("port_in_model_cntrl", this);
			port_in_agent_cntrl = new("port_in_agent_cntrl", this);
		endfunction
	
	
		
		virtual function void write_in_model_slv_cw (spi_slv_cw_item_mon item_mon); 
			spi_slv_cw_item_mon clone; 
			
			clone = spi_slv_cw_item_mon::type_id::create("clone", this);
			
			clone.clk_edge = item_mon.clk_edge;
			clone.csn_cw = item_mon.csn_cw;
			clone.mosi_cw = item_mon.mosi_cw;
			
			exp_slv_cw_items.push_back(clone);  
			
			exp_slv_cw_watchdog_nb();
		endfunction
		
		
		protected virtual task exp_slv_cw_watchdog();
			slv_vif = env_config.get_slv_vif();
			threshold = env_config.get_threshold(); 
			begin 
				time start = $time();
				
				repeat (threshold) begin
					@(posedge slv_vif.clk);
				end
				
				
				`uvm_fatal("DUT_ERROR", $sformatf("spi_slv_cw_item_mon is not received from Agent, starting at %t after %0d cycles",
					start, threshold )) 
			end 
		endtask
		
		 
		
		local function void exp_slv_cw_watchdog_nb(); 
			fork 
				begin
					process p = process::self(); 
					
					model_slv_cw_processes.push_back(p);
					  
					exp_slv_cw_watchdog();
					 
				end
			join_none
		endfunction 
		
		
		virtual task write_in_agent_slv_cw(spi_slv_cw_item_mon agent_item);  
			spi_slv_cw_item_mon exp_response = exp_slv_cw_items.pop_front();
			 		 
			model_slv_cw_processes[0].kill();
			void'(model_slv_cw_processes.pop_front());
			
			// BOOKMARK : TODO get agent config if has checks 
			
			if ((exp_response.csn_cw != agent_item.csn_cw) ||  (exp_response.mosi_cw != agent_item.mosi_cw)) begin
				`uvm_info("SB_MISMATCH", $sformatf("Mismatch detected. Model expects -> csn_cw : %b, mosi_cw: %b, Monitor reports -> csn_cw : %b, mosi_cw: %b", 
					 exp_response.csn_cw, exp_response.mosi_cw, agent_item.csn_cw, agent_item.mosi_cw), UVM_LOW )
			end
		endtask	
		
		
		virtual function void write_in_model_cntrl (spi_cntrl_item_mon exp_response) ;
			
			exp_cntrl_items.push_back(exp_response);
			
			exp_cntrl_watchdog_nb(); 
		endfunction
		
		virtual function void exp_cntrl_watchdog_nb();
			fork
				begin
					process p = process::self();
					
					model_cntrl_processes.push_back(p);
					
					exp_cntrl_watchdog();
				end
			join_none
		endfunction
		
		virtual task exp_cntrl_watchdog();
			cntrl_vif = env_config.get_cntrl_vif();
			threshold = env_config.get_threshold();
			
			begin
				time start = $time();
				
				repeat (threshold) begin
					@(posedge cntrl_vif.clk);
				end
				
				`uvm_fatal("DUT_ERROR", $sformatf("spi_cntrl_item_mon is not received from Agent, starting at %t after %0d cycles",
					start, threshold )) 
			
			end
			
		endtask
		
		
		
		virtual task write_in_agent_cntrl( spi_cntrl_item_mon agent_item);
			if (agent_item.get_running() == 0) begin
				
				model_cntrl_processes[0].kill();
				void'(model_cntrl_processes.pop_front());
				
				if (exp_cntrl_items.size() == 0) begin
					`uvm_fatal("SB_QUEUE", "Queue of expected response is unexpectedly empty!!!")
				end
				
				 cntrl_exp_response =  exp_cntrl_items.pop_front();
				
				if (cntrl_exp_response.data_out != agent_item.data_out) begin
					`uvm_info("SB_MISMATCH", $sformatf("Mismatch detected. Model expects data_out: %0x, Monitor reports %0x",
						cntrl_exp_response.data_out, agent_item.data_out), UVM_LOW)
				end
				
			end
		
		endtask
		
	
	endclass
`endif