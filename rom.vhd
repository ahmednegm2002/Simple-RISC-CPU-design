library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity rom is
    Port ( 
        clk, rd_en, rst : in std_logic;
        address_in : in std_logic_vector (7 downto 0) ;
        instruction : out std_logic_vector (23 downto 0) ;
        done_rom : out std_logic
    );
end rom;

architecture Behavioral of rom is
    subtype reg is std_logic_vector (23 downto 0);
    type my_array is array (0 to 126) of reg;

    constant INIT_MEMORY : my_array := 
    (
        --                                  [23:22] opcode | [21] dest_type | [20] src_type | [19:18] src_reg | [17:16] dest_reg | [15:8] ram_addr1 | [7:0] ram_addr2
        0  => "000100010000000000000010", -- "00" & "0" & "1" & "00" & "01" & "00000010" & "00000000" -- ADD B, [Address2] (B ? B + RAM[2]) 
        1  => "000001000000000000000000", -- "00" & "0" & "0" & "01" & "00" & "00000000" & "00000000"  -- ADD A, B (A ? A + B)
        2  => "001000000000000100000000", -- "00" & "1" & "0" & "00" & "00" & "00000001" & "00000000" -- ADD [Address1], A (RAM[1] ? RAM[1] + A
        3  => "001100000000001000000001", -- "00" & "1" & "1" & "00" & "00" & "00000001" & "00000010" -- ADD [Address1], [Address2] (RAM[1] ? RAM[1] + RAM[2])
        
        -- A =          0, 0, 3, 3, 3
        -- B =          0, 3, 3, 3, 3
        -- RAM[1] =     2, 2, 2, 5, 8
        -- RAM[2] =     3, 3, 3, 3, 3
   
        
          
        others => (others => '0')
    );

    signal memory : my_array;    
    signal count : integer;

begin
    myprocess : process( clk )
    variable i : integer;
    begin
        if (rst = '1') then
            count <= 0;
            memory <= INIT_MEMORY;    

        elsif rising_edge(clk) then 
            if rd_en = '1' then
                done_rom <= '0'; 
                instruction <= memory(to_integer(unsigned(address_in)));
                count <= count + 1;
                if count = 2 then
                    done_rom <= '1';
                    count <= 0;                  
                end if;
            end if;

            if count < 2 then
                done_rom <= '0'; 
            end if;
        end if;
    end process; -- myprocess

end Behavioral;
