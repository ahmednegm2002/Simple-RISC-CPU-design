library IEEE ;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all ;


entity ALU is port(
    
A ,B :in std_logic_vector (7 downto 0);

Result : out std_logic_vector (7 downto 0);

Opcode : in std_logic_vector ( 1 downto 0)
    
);

end entity ;

architecture behviore of ALU is 


begin
    with Opcode select 
    Result <= std_logic_vector (signed(A)+signed(B)) when "00" ,
	           std_logic_vector (signed(A)-signed(B)) when "01" ,
	           A(6 downto 0)&'0' when "10",
	           x"00" when others ;

end architecture behviore ;




