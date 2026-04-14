library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

library unisim;
use unisim.vcomponents.all;
 
entity spi_controller is 
generic (
	D_WIDTH		: integer := 8;
	CLK_DIV		: integer := 1;	
	DIV_WIDTH	: integer := 1
);
port 
(
	clk 		: in std_logic;
	reset		: in std_logic; 
	
	data_in		: in std_logic_vector(D_WIDTH-1 downto 0);
	valid_in	: in std_logic;
	
	data_out 	: out std_logic_vector(D_WIDTH-1 downto 0);
	valid_out	: out std_logic;
	data_ack	: in std_logic;
	
	busy 	: out std_logic;
	
	spi_sclk	: buffer std_logic;
	-- spi_sclk	: out std_logic;
	spi_csn		: out std_logic;
	spi_mosi	: out std_logic;
	spi_miso	: in std_logic


);
end entity spi_controller;


architecture rtl of spi_controller is 
	
	signal clk_counter : integer := 0;
	signal data_counter: integer := 0;
	
	signal r0_data_in: std_logic_vector(D_WIDTH-1 downto 0);
	
	signal tx_buffer : std_logic_vector(D_WIDTH-1 downto 0);
	signal rx_buffer : std_logic_vector(D_WIDTH-1 downto 0);
	
	constant TX_IDLEs	: std_logic_vector(3 downto 0) := x"0";
	constant TX_WAITs 	: std_logic_vector(3 downto 0) := x"1";
	constant TX_RUNs 	: std_logic_vector(3 downto 0) := x"2";
	constant TX_DONEs 	: std_logic_vector(3 downto 0) := x"3"; 
	
	constant RX_IDLEs	: std_logic_vector(3 downto 0) := x"0";
	constant RX_RUNs 	: std_logic_vector(3 downto 0) := x"1";
	constant RX_DONEs 	: std_logic_vector(3 downto 0) := x"2";
	
	
	signal tx_state : std_logic_vector(3 downto 0);
	signal rx_state : std_logic_vector(3 downto 0);
	
	signal tx_busy	: std_logic := '0';
	signal rx_busy	: std_logic := '0';
	
	signal tx_counter : std_logic_vector(D_WIDTH-1 downto 0);
	signal rx_counter : std_logic_vector(D_WIDTH-1 downto 0);
	
	signal r0_sclk : std_logic;
	
	signal rx_en : std_logic;
begin
  
	-- BOOKMARK : check if need other ocnditions
	busy <= tx_busy; 
  
	tx_machine : process (clk) is
	begin
		if rising_edge(clk) then
			if (reset = '1') then
				tx_state <= TX_IDLEs;
				spi_sclk <= '1';
				spi_csn <= '1';
				clk_counter <= 0;
				tx_busy <= '0';
			else
				case tx_state is
					when TX_IDLEs => 
						if (valid_in='1' and rx_busy='0') then
							r0_data_in <= data_in;
							-- tx_state <= TX_RUNs;
							tx_state <= TX_WAITs;
						else
							tx_state <= TX_IDLEs;
						end if;
						
						tx_busy <= '0'; 
						
						spi_sclk <= '1';
						spi_csn <= '1';
						
						data_counter <= 0;
					
					when TX_WAITs => 
						spi_csn <= '0';
						tx_busy <= '1';
						tx_state <= TX_RUNs;
						
					when TX_RUNs =>  
						
						-- clock counting 
						-- if clk_counter = (CLK_DIV-1) then
						if (clk_counter = (CLK_DIV-1))  then
							clk_counter <= 0;
						else 
							clk_counter <= clk_counter + 1;
						end if; 
						
						-- spi clock generation
						if (clk_counter = (CLK_DIV/2)-1) then
							-- to accomodate for div by 2, prevent clock from toggling an extra time
							if not(data_counter=D_WIDTH) then
								spi_sclk <= '0';
							end if;
							r0_data_in <= '0'& r0_data_in((D_WIDTH-1) downto 1);
							spi_mosi <= r0_data_in(0);
							data_counter <= data_counter + 1; 
						elsif (clk_counter = (CLK_DIV-1)) then
							spi_sclk <= '1';
						end if; 
						
						if (data_counter = (D_WIDTH)) and (clk_counter=0) then
						-- if (data_counter = (D_WIDTH-1)) and (clk_counter=(CLK_DIV-1)) then
							tx_state <= TX_DONEs;
						end if;
					
					when TX_DONEs => 
						spi_sclk <= '1';
						spi_csn <= '1';
						tx_busy <= '0';
						
						if data_ack='1' then 
							tx_state <= TX_IDLEs;
						else 
							tx_state <= TX_DONEs;
						end if;
					
					when others =>
						tx_state  <= TX_IDLEs;
						
					
				end case;
			end if;
		
		
		end if;
	end process tx_machine;

	
	
	rx_machine: process (clk) is
	begin
		if rising_edge(clk) then
			if (reset = '1') then 
				valid_out <= '0';
				rx_buffer <= (others=>'0');
			else  
				r0_sclk <= spi_sclk;
				if (tx_state = TX_RUNs) then
					if (r0_sclk = '1' and spi_sclk = '0') then 
						rx_buffer <= rx_buffer(D_WIDTH-2 downto 0) & spi_miso;
					end if;
				elsif (tx_state = TX_IDLEs) then
					rx_buffer <= (others=>'0');
					data_out <= (others=>'0');
					valid_out <= '0';
				elsif (tx_state = TX_DONEs) then
					valid_out <= '1';
					data_out <= rx_buffer;
				end if;
				
				 
			end if;
		
		end if;
		
	
	end process rx_machine;
	

 
end architecture rtl;