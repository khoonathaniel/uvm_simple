`ifndef SPI_SLV_DRIVER_SV
	`define SPI_SLV_DRIVER_SV
	
	class spi_slv_driver extends uvm_driver#(spi_slv_item_drv) implements spi_slv_reset_handler;
		spi_slv_agent_config agent_config;
		
		protected process process_drive_transactions;
		
		`uvm_component_utils(spi_slv_driver)
		
		function new(string name="", uvm_component parent); 
			super.new(name, parent); 
		endfunction
		
		protected virtual task drive_transaction(spi_slv_item_drv item_drv);
			spi_slv_vif vif = agent_config.get_vif();
			spi_data_in sdo_data;
			int unsigned sdo_index;
			
			vif.spi_miso = 1'bz;
			
			sdo_data = item_drv.slv_data;
			sdo_index = `D_WIDTH-1;
			
			wait(vif.spi_csn == 0);
			
			`uvm_info("SLV_DRIVER", $sformatf("%s", item_drv.result2text()), UVM_LOW)
			
			repeat (item_drv.inactive_cycle) begin
				@(negedge vif.spi_sclk);
				sdo_index = sdo_index - 1;
			end
			
			fork
				begin
					while (vif.spi_csn === 0) begin
						@(negedge vif.spi_sclk);
						vif.spi_miso <= sdo_data[sdo_index]; 
						sdo_index = sdo_index - 1;
					end 
				end
				begin
					while (vif.spi_csn === 0) begin
						@(posedge vif.clk);					
					end
				end
			join_any
			
			disable fork;
			
		endtask
		
			
		
		protected virtual task drive_transactions();	
			process_drive_transactions = process::self();
			
			forever begin
				spi_slv_item_drv item_drv;
				  
				seq_item_port.get_next_item(item_drv);
				  
				drive_transaction(item_drv); 
				
				seq_item_port.item_done();
			end
			
		endtask
		
		
		virtual task run_phase(uvm_phase phase);   
			// wait_reset_start();
			forever begin 
				// wait_reset_end(); 
				drive_transactions();  
			end
		endtask
		
		protected virtual task wait_reset_end();
			agent_config.wait_reset_end();		
		endtask
		
		protected virtual task wait_reset_start();
			agent_config.wait_reset_start();		
		endtask
		
		virtual function void handle_reset(uvm_phase phase);
			spi_slv_vif vif = agent_config.get_vif();
			
			if (process_drive_transactions != null) begin
				process_drive_transactions.kill();
				
				process_drive_transactions = null;
			end 
			
			
			
		endfunction
	
	endclass
	
	
	
`endif