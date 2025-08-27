library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.ALL;


entity Dual_Ram is
port (
    read_en, write_en, clk, rst : in std_logic ;
    data_in, address_in: in std_logic_vector (7 downto 0) ;
    data_out: out std_logic_vector (7 downto 0) ;
    done_valid_valid_done : out std_logic
    );

end Dual_Ram;


architecture dual_ram_arch0 of Dual_Ram is
    subtype  reg is std_logic_vector (7 downto 0);
    type my_array is array (0 to 126) of reg;
    signal memory : my_array;
    signal count : integer;
begin
    myprocess : process( clk, rst )
    variable i : integer;
    begin
        if rst = '1' then

            done_valid_valid_done <= '0';
            count <= 0;
            for i in memory'range loop
                memory(i) <= (others => '0');
            end loop;
            
            memory(0) <= "00000001";
            memory(1) <= "00000010";
            memory(2) <= "00000011";
            memory(3) <= "00000100";

        else
            if rising_edge(clk) then
                if read_en = '1' and write_en = '0' then
                    data_out <= memory(to_integer(unsigned(address_in)));
                    count <= count + 1;
                    if count = 2 then
                        done_valid_valid_done <= '1';
                        count <= 0;
                    else
                        done_valid_valid_done <= '0';  
                    end if ;
                    

                elsif read_en = '0' and write_en = '1' then
                    memory(to_integer(unsigned(address_in))) <= data_in;   
                    count <= count + 1;
                    if count = 2 then
                        done_valid_valid_done <= '1';
                        count <= 0;
                    else
                        done_valid_valid_done <= '0';  
                    end if ;

                else
                    count <= 0;

                end if ;
        end if ;
    end if;
    end process ; -- myprocess


end dual_ram_arch0 ;