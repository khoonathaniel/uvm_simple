`ifndef SPI_CNTRL_TEST_SIMPLE_SV
	`define SPI_CNTRL_TEST_SIMPLE_SV
	
	class spi_cntrl_test_simple extends uvm_test;
		spi_cntrl_vif vif; 
		spi_slv_vif slv_vif; 
				
		spi_cntrl_sequence_single spi_cntrl_seq_single;
		spi_slv_sequence_random spi_slv_seq_random;
		
		`uvm_component_utils(spi_cntrl_test_simple)
		
		spi_cntrl_env env;
		
		function new(string name="", uvm_component parent);
			super.new(name,parent);		
		endfunction
		
		virtual function void build_phase (uvm_phase phase);
			super.build_phase(phase);
			
			env = spi_cntrl_env::type_id::create("env", this); 
			
		endfunction
		
		
		virtual task run_phase(uvm_phase phase);
			phase.raise_objection(this, "TEST_DONE");
			
			slv_vif = env.spi_slv.agent_config.get_vif();
			
			fork
				begin
					vif = env.spi_agent.agent_config.get_vif();
									  
					#(11ns);

					vif.reset <= 1;
					slv_vif.reset <= 1;

					repeat(4) begin
						@(posedge vif.clk);
					end
          
					vif.reset <= 0; 
					slv_vif.reset <= 0; 
					
					repeat (5) begin
						spi_cntrl_seq_single = spi_cntrl_sequence_single::type_id::create("seq_single");
						
						void'(spi_cntrl_seq_single.randomize());
						
						// start the sequencer
						spi_cntrl_seq_single.start(env.spi_agent.sequencer);
					end
				
				end
				
				begin 
					
					while (1) begin
					
						spi_slv_seq_random = spi_slv_sequence_random::type_id::create("slv_seq_random");
						
						void'(spi_slv_seq_random.randomize());
						
						spi_slv_seq_random.start(env.spi_slv.sequencer);
					
					end
				end
			
			join_any
			
			disable fork;
			
			#(100ns);
			`uvm_info("DEBUG", "Test has completed", UVM_LOW) 
			
			phase.drop_objection(this, "TEST_DONE");
		
		endtask
		
	endclass	
	
	
	
`endif