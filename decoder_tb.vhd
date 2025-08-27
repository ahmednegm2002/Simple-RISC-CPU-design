library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity decoder_tb is
end decoder_tb;
architecture test of decoder_tb is

    signal clk : STD_LOGIC ;
    signal rst : STD_LOGIC ;
    signal en : STD_LOGIC ;

    constant clk_period : time := 10 ns;

component decoder is
    Port ( clk : in STD_LOGIC;
           rst : in STD_LOGIC;
           en  : in STD_LOGIC

           );
end component;

    begin

    dut : decoder
        port map (
            clk => clk,
            rst => rst,
            en  => en
        );

    -- Clock generation
   clk_process :process
   begin
		clk <= '0';
		wait for clk_period/2;
		clk <= '1';
		wait for clk_period/2;
   end process;

    -- Reset and enable signal generation
    rst_process : process
    begin
    rst<= '1' , '0' after 50 ns; -- Initial reset
    wait;
    end process rst_process;

en_process : process
    begin
        en <= '0' , '1' after 100 ns; -- Enable signal after 100 ns
        
        
 
    
        wait;
    end process en_process;

end test;