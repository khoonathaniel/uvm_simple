`ifndef SPI_CNTRL_AGENT_CONFIG_SV
	`define SPI_CNTRL_AGENT_CONFIG_SV
	
	class spi_cntrl_agent_config extends uvm_component;
		local spi_cntrl_vif vif;
		local bit has_coverage;
		local bit has_checks;
		local uvm_active_passive active_passive;
	
	
		`uvm_component_utils(spi_cntrl_agent_config)
		
		
		function new (string name="", uvm_component parent);
		
			super.new(name, parent);
		
			has_coverage = 1;
			has_checks = 1;
			active_passive = UVM_ACTIVE;
		endfunction
	
	
		virtual function void set_active_passive (uvm_active_passive value);
			active_passive = value;
		endfunction
		
		virtual function uvm_active_passive get_active_passive();
			return active_passive;
		endfunction
	
		virtual function void set_has_checks (bit value);
			has_checks = value;
		endfunction
		
		virtual function bit get_has_checks ();
			return has_checks;
		endfunction
		
		
		virtual function void set_vif (spi_cntrl_vif value);
			if (vif == null) begin
				vif = value;
			end
			else begin
				`uvm_fatal("BUILD_ERROR", $sformatf("Trying to set SPI controller virtual interface more than once"))
			end
		endfunction
		
		virtual function spi_cntrl_vif get_vif();
			return vif;
		endfunction
		
		virtual task wait_reset_start();
			if (vif.reset !== 1'b1) begin
				@(posedge vif.reset);
			end   
		endtask
		
		virtual task wait_reset_end();
			while (vif.reset == 1'b1) begin
				@(posedge vif.clk);
			end  
		
		endtask
		
		
	endclass
	
	

`endif
