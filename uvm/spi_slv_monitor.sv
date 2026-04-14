`ifndef SPI_SLV_MONITOR_SV
	`define SPI_SLV_MONITOR_SV
	
	class spi_slv_monitor extends uvm_monitor implements spi_slv_reset_handler;
		spi_slv_agent_config agent_config;
		 
		spi_slv_item_mon item_mon;
		spi_slv_cw_item_mon cw_item_mon;
			
		uvm_analysis_port#(spi_slv_item_mon) output_port;
		uvm_analysis_port#(spi_slv_cw_item_mon) output_port_cw;
		
		
		protected process process_collect_transactions;
		
		
		int unsigned clock_rate; 
		int unsigned prev_clock_rate; 
		int unsigned csn_cycle;
		
		int unsigned clk_edge;
		int unsigned miso_active;
		
		string mosi_seq;
		
		`uvm_component_utils(spi_slv_monitor)
		
		function new (string name="", uvm_component parent);
			super.new(name, parent);
			output_port = new("output_port", this);
			output_port_cw = new("output_port_cw", this);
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
			spi_slv_vif vif = agent_config.get_vif();
			
			item_mon = spi_slv_item_mon::type_id::create("item_mon", this);
			
			cw_item_mon = spi_slv_cw_item_mon::type_id::create("cw_item_mon", this);
			
			
			fork 
				// Thread 1 : to measure csn cycles and to monitor data in (MISO) cycles
				begin					
					csn_cycle = 0;
					miso_active = 0;
					
					wait (vif.spi_csn == 0);
					
					
					while (vif.spi_csn == 0) begin
						csn_cycle = csn_cycle + 1;
						
						// if miso is a known value (1 or 0)
						if ($isunknown(vif.spi_miso) == 0) begin
							miso_active = miso_active + 1;
						end
						
						@(posedge vif.clk);	
										
					end
					
					item_mon.csn_cycle = csn_cycle;
					item_mon.miso_active = miso_active;
					
				end
				
				// Thread 2 : to measure clock frequency
				begin 
					clock_rate = 0;
					
					wait(vif.spi_sclk == 0);
					
					while (vif.spi_sclk == 0) begin
						@(posedge vif.clk);
					end
					
					while (vif.spi_sclk== 1) begin
						clock_rate = clock_rate + 1;
						@(posedge vif.clk);
					end
					
					while (vif.spi_sclk == 0) begin
						clock_rate = clock_rate + 1;
						@(posedge vif.clk);
					end
					
					item_mon.clock_rate = clock_rate;
					
					// if (prev_clock_rate != clock_rate) begin
						// `uvm_info("DEBUG", $sformatf("%s", item_mon.result2string()), UVM_LOW)
						// output_port.write(item_mon);
					// end
					
					prev_clock_rate = clock_rate;
						 
				
				end		
				
				// Thread 3 : to get MOSI sequence
				begin
					mosi_seq = "";
					
					wait(vif.spi_csn == 0);
					
					fork 
						begin 
							while(vif.spi_csn==0) begin
								@(posedge vif.spi_sclk);
								mosi_seq = {mosi_seq, $sformatf("%d",vif.spi_mosi)}; 
							end
					
						end
						
						begin
							while(vif.spi_csn==0) begin
								@(posedge vif.clk);
							end
						end
					
					join_any
					disable fork;
					
					item_mon.mosi_seq = mosi_seq;
				end
				
				
				// Thread 4 : every clock cycle
				begin
					clk_edge = 1;  
					
					wait (vif.spi_csn == 0);
					
					do begin
						// MISO comes in negative edge
						@(negedge vif.spi_sclk);
						#(1ps);
						cw_item_mon.miso_cw = vif.spi_miso;
						
						@(posedge vif.spi_sclk);
						
						cw_item_mon.clk_edge = clk_edge;
						cw_item_mon.csn_cw = vif.spi_csn;
						cw_item_mon.mosi_cw = vif.spi_mosi;
						`uvm_info("DEBUG", $sformatf("%s", cw_item_mon.result2string()), UVM_HIGH)
						
						
						clk_edge = clk_edge + 1;
						output_port_cw.write(cw_item_mon);
					end while (clk_edge <= `D_WIDTH) ;
				end
				 
				
			join
			`uvm_info("SLV_MONITOR", $sformatf("%s", item_mon.result2string()), UVM_LOW)
			output_port.write(item_mon);
		endtask
		
		
		virtual task run_phase(uvm_phase phase);
			wait_reset_start();
			
			forever begin
				wait_reset_end();
				collect_transactions();
			end
		endtask
		
		virtual function void handle_reset(uvm_phase phase);
			if (process_collect_transactions != null) begin
				process_collect_transactions.kill();
				process_collect_transactions = null;
			end
		
			clock_rate <= 0;
			prev_clock_rate <= 0;
			csn_cycle <= 0;
			miso_active <= 0;
			mosi_seq <= "";
		endfunction
	
	endclass
	
	
	
`endif