

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity regfile is
  Port ( 
    rd_en, wr_en, rst : in std_logic ;
    
    data_in : in std_logic_vector (7 downto 0) ;
    reg_address : in std_logic_vector (1 downto 0) ;
    data_out : out std_logic_vector (7 downto 0) 

    );
end regfile;

architecture Behavioral of regfile is
    subtype reg is std_logic_vector(7 downto 0);
    type my_array is array (3 downto 0) of reg;
    signal memory : my_array;  
begin

    myprocess : process( rd_en, wr_en, rst, reg_address  )
    variable i : integer;
    begin
    if rst = '1' then
        for i in memory'range loop
            memory(i) <= (others => '0');
        end loop;
    else
        if rd_en = '1' and wr_en = '0' then
            data_out <= memory(to_integer(unsigned(reg_address)));            

        elsif rd_en = '0' and wr_en = '1' then
            memory(to_integer(unsigned(reg_address))) <= data_in;   

        elsif rd_en = '1' and wr_en = '1' then
            null;

        elsif rd_en = '0' and wr_en = '0' then
            null;
            
        end if ;
    end if ;

    end process ;

end Behavioral;
