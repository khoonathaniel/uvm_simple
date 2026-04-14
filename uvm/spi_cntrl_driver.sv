`ifndef SPI_CNTRL_DRIVER_SV
	`define SPI_CNTRL_DRIVER_SV
	
	
	class spi_cntrl_driver extends uvm_driver#(spi_cntrl_item_drv) implements spi_cntrl_reset_handler;
		spi_cntrl_agent_config agent_config;
		
		protected process process_drive_transactions;
		
		`uvm_component_utils(spi_cntrl_driver)
		
		function new(string name="", uvm_component parent);
		
			super.new(name, parent); 
		endfunction
	
	
	
		protected virtual task drive_transaction(spi_cntrl_item_drv item_drv);
			spi_cntrl_vif vif = agent_config.get_vif();
			
			`uvm_info("CNTRL_DRIVER", $sformatf("%s", item_drv.result2text()), UVM_LOW)
			
			@(posedge vif.clk);
			
			vif.data_in <= item_drv.data_in;
			
			// To teset assertion of Rule 8
			// vif.data_in <= { {(`D_WIDTH-1){1'b0}}, 1'bz};
			
			repeat(item_drv.data_setup) begin
				@(posedge vif.clk);
			end
			
			while (vif.busy==1) begin
				@(posedge vif.clk);			
			end 
			
			vif.valid_in <= 1'b1;
			@(posedge vif.clk);
			 // To test assertion of Rule 5
			 // /*
			vif.valid_in <= 1'b0; 
			@(posedge vif.clk);
			// */
			
			
			/* // To test assertion of Rule 6
			@(posedge vif.clk);
			vif.data_ack = 1;
			@(posedge vif.clk);
			vif.data_ack = 0;
			*/
			
			
			while(vif.busy == 1) begin
				@(posedge vif.clk);   
			end
			
			wait (vif.valid_out==1); 
			 
			// To test assertion of Rule 7 comment this block
			// /*
			@(posedge vif.clk);
			vif.data_ack = 1;
			@(posedge vif.clk);
			vif.data_ack = 0;
			// */
			 
		endtask
		
			
		
		protected virtual task drive_transactions();	
			process_drive_transactions = process::self();
			
			forever begin
				spi_cntrl_item_drv item_drv;
				  
				seq_item_port.get_next_item(item_drv);
				  
				drive_transaction(item_drv); 
				
				seq_item_port.item_done();
			end
			
		endtask
		
		
		virtual task run_phase(uvm_phase phase);   
			wait_reset_start();
			forever begin 
				wait_reset_end(); 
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
			spi_cntrl_vif vif = agent_config.get_vif();
			
			// check if drive_transactions was running during reset
			if (process_drive_transactions != null) begin
				process_drive_transactions.kill();
				
				process_drive_transactions = null;
			end 
			
			vif.data_in <= 0;
			vif.valid_in <= 0;
			
		endfunction
		
		
	endclass
	
	
	
`endif