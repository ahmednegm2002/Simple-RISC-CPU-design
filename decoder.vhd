    ----------------------------------------------------------------------------------
    -- Company: 
    -- Engineer: 
    -- 
    -- Create Date: 19.08.2025 19:34:55
    -- Design Name: 
    -- Module Name: decoder - Behavioral
    -- Project Name: 
    -- Target Devices: 
    -- Tool Versions: 
    -- Description: 
    -- 
    -- Dependencies: 
    -- 
    -- Revision:
    -- Revision 0.01 - File Created
    -- Additional Comments:
    -- 
    ----------------------------------------------------------------------------------
    
    
    library IEEE;
    use IEEE.STD_LOGIC_1164.ALL;
    USE IEEE.NUMERIC_STD.ALL;
    -- Uncomment the following library declaration if using
    -- arithmetic functions with Signed or Unsigned values
    --use IEEE.NUMERIC_STD.ALL;
    
    -- Uncomment the following library declaration if instantiating
    -- any Xilinx leaf cells in this code.
    --library UNISIM;
    --use UNISIM.VComponents.all;
    
    entity decoder is
        Port ( clk : in STD_LOGIC;
               rst : in STD_LOGIC;
               en  : in STD_LOGIC
    
               );
    end decoder;
    
    architecture Behavioral of decoder is
    
    signal fetch_done : STD_LOGIC;  
    signal decode_done : STD_LOGIC; 
    signal execute_done : STD_LOGIC;  
    signal writeback_done : STD_LOGIC; 
    
    
    signal instruction_reg : STD_LOGIC_VECTOR (23 downto 0);  --- not reset yet
    signal REG1 , REG2  : STD_LOGIC_VECTOR (7 downto 0); -- registers to hold data from regfile
    
    SIGNAL reg_rd_en :  STD_LOGIC;
    SIGNAL reg_wr_en :  STD_LOGIC;
    SIGNAL reg_donee :  STD_LOGIC;
    SIGNAL reg_data_out :  STD_LOGIC_VECTOR (7 downto 0);
    SIGNAL reg_address :  STD_LOGIC_VECTOR (1 downto 0);
    signal reg_data_in :  STD_LOGIC_VECTOR (7 downto 0);
    
    
    SIGNAL ram_data_out :  STD_LOGIC_VECTOR (7 downto 0);
    SIGNAL ram_address :  STD_LOGIC_VECTOR (7 downto 0);
    signal ram_done  :  STD_LOGIC;
    SIGNAL ram_rd_en :  STD_LOGIC;
    SIGNAL ram_wr_en :  STD_LOGIC;
    signal ram_data_in :  STD_LOGIC_VECTOR (7 downto 0);
    
    signal instruction :  STD_LOGIC_VECTOR (23 downto 0);
    signal done_rom :  STD_LOGIC;
    SIGNAL address_rom_out :  STD_LOGIC_VECTOR (7 downto 0);
    SIGNAL rom_rd_en :  STD_LOGIC;
    
    SIGNAL operand1_alu :  STD_LOGIC_VECTOR (7 downto 0);
    SIGNAL operand2_alu :  STD_LOGIC_VECTOR (7 downto 0);
    SIGNAL alu_op_mode :  STD_LOGIC_VECTOR (1 downto 0);
    signal alu_result :  STD_LOGIC_VECTOR (7 downto 0);
    
    TYPE state IS (Idle ,fetch , decode , read_first_reg , read_second_reg , read_first_ram , read_second_ram , execute , writeback);
           SIGNAL current_state, next_state : state;
    
    component ALU is
    port(    
    A ,B :in std_logic_vector (7 downto 0);
    
    Result : out std_logic_vector (7 downto 0);
    
    Opcode : in std_logic_vector ( 1 downto 0)
        
    );
    end component;
    
    component rom is
    port (    clk, rst, rd_en : in std_logic ;
        address_in : in std_logic_vector (7 downto 0) ;
        instruction : out std_logic_vector (23 downto 0) ;
        done_rom : out std_logic
    );
    end component;
    
    component regfile is
    port (   
        rd_en, wr_en, rst: in std_logic ;
        data_in : in std_logic_vector (7 downto 0) ;
        reg_address : in std_logic_vector (1 downto 0) ;  -- 4 regs A ,B, C , D
        data_out : out std_logic_vector (7 downto 0) 
    );
    end component;
    
    component Dual_Ram is
    port (
        read_en, write_en, clk, rst : in std_logic ;
        data_in, address_in: in std_logic_vector (7 downto 0) ;
        data_out: out std_logic_vector (7 downto 0) ;
        done_valid_valid_done : out std_logic
        );
    
    end component;
    
    
     begin
     
     
     RAM_1: Dual_Ram PORT MAP (
         read_en => ram_rd_en,
         write_en => ram_wr_en,
         clk => clk,
         rst => rst,
         data_in => ram_data_out,
         address_in => ram_address,
         data_out => ram_data_in,
         done_valid_valid_done => ram_done 
     );
     
     ALU_1 : ALU PORT MAP (
         A => operand1_alu,
         B => operand2_alu,
         Result => alu_result,
         Opcode => alu_op_mode   
     );
     
     REGFILE1 : regfile PORT MAP (
         rd_en => reg_rd_en,
         wr_en => reg_wr_en,
         rst => rst,
         data_in => reg_data_out,
         reg_address => reg_address,
         data_out => reg_data_in
     );
     
     ROM1 : rom PORT MAP (
         clk => clk,
         rst => rst,
         rd_en => rom_rd_en,
         address_in => address_rom_out,
         instruction => instruction,
         done_rom => done_rom
     );
     
    
    ----- instantiate the  alu and ram and rom and pc componenets here -----
    process(clk, rst)
    begin
        if rst = '1' then
            current_state <= Idle;
        elsif rising_edge(clk) then
            if en = '1' then
            current_state <= next_state;
            else
                current_state <= Idle;
            end if;
        end if;
    end process;
    
    process(current_state,clk, en, instruction, fetch_done, decode_done , execute_done, writeback_done, ram_data_in, reg_data_in, reg_rd_en, reg_wr_en, ram_address, reg_address)
    begin
        case current_state is
            when Idle =>
                if en = '1' then
                    next_state <= fetch;
                else
                    next_state <= Idle;
                end if;
    
            when fetch =>
                if fetch_done = '1' then
                    next_state <= decode;
                else
                    next_state <= fetch; 
                end if;
    
            when decode =>
                if instruction_reg(21) = '0' then
                    next_state <= read_first_reg;
                elsif instruction_reg(21) = '1' then
                    next_state <= read_first_ram;
                else
                    next_state <= decode; -- Stay in decode if neither condition is met
                end if;
    
            when read_first_reg =>
                if (instruction_reg(21) = '0' and instruction_reg (20) ='0' ) then
                    next_state <= read_second_reg;
                elsif (instruction_reg(21) = '0' and instruction_reg (20) ='1') then
                    next_state <= read_second_ram;
                else
                    next_state <= read_first_reg; -- Stay in decode if neither condition is met
                end if;
    
            when read_second_reg =>
                if (decode_done = '1') then
                    next_state <= execute;
                else
                    next_state <= read_second_reg; -- Stay in decode if neither condition is met
                end if;
    
            when read_first_ram =>
                if (instruction_reg(21) = '1' and instruction_reg (20) ='1' and ram_done = '1') then
                    next_state <= read_second_ram;
                elsif (instruction_reg(21) = '1' and instruction_reg (20) ='0' and ram_done = '1') then
                    next_state <= read_second_reg;
                else
                    next_state <= read_first_ram; -- Stay in decode if neither condition is met
                end if;
    
            when read_second_ram =>
                if (decode_done = '1' and ram_done = '1') then
                    next_state <= execute;
                else
                    next_state <= read_second_ram; -- Stay in decode if neither condition is met
                end if;
    
            when execute =>
                if (execute_done = '1') then
                    next_state <= writeback;
                else
                    next_state <= execute; -- Stay in decode if neither condition is met
                end if;
    
            when writeback =>
                if (writeback_done = '1') then
                    next_state <= fetch;
                else
                    next_state <= writeback; -- Stay in decode if neither condition is met
                end if;
    
        end case;
    end process;
    
    process(current_state, instruction, ram_data_in, reg_data_in , done_rom, ram_done, ram_wr_en, reg_wr_en, writeback_done, ram_address, reg_address)
    begin
        case current_state is
            when Idle =>
                operand1_alu <= (others => '0');
                operand2_alu <= (others => '0');
                alu_op_mode  <= (others => '0');
                reg_rd_en <= '0';
                reg_wr_en <= '0';
                reg_data_out <= (others => '0');
                ram_data_out <= (others => '0');
                ram_address <= (others => '0');
                ram_rd_en <= '0';
                ram_wr_en <= '0';
                address_rom_out <= (others => '0');
                rom_rd_en <= '0';
                fetch_done <= '0';
                instruction_reg <= (others => '0');
                decode_done <= '0';
                execute_done <= '0';
                writeback_done <= '0';
                REG1 <= (others => '0');
                REG2 <= (others => '0');    
                -- alu_result <= (others => '0');
                -- done_rom <= '0';
                -- ram_done <= '0';
                reg_address <= (others => '0');
                -- reg_data_in <= (others => '0');
                -- ram_data_in <= (others => '0');
                -- Reset all signals to their default values
    
            when fetch =>
                writeback_done <= '0';
                reg_wr_en <= '0';
                ram_wr_en <= '0';
                
                fetch_done <= done_rom;
                if done_rom = '1' then
                    rom_rd_en <= '0';
                else
                    rom_rd_en <= '1';
                end if;
    
            when decode =>
    
                fetch_done<='0';
    
                
                instruction_reg <= instruction;
    
            when read_first_reg =>
                reg_rd_en <= '1';
                reg_address <= instruction_reg(17 downto 16); -- Assuming reg_address is 2 bits
                REG1  <= reg_data_in;
    
            when read_second_reg =>
                ram_rd_en <= '0';
                reg_rd_en <= '1';
                reg_address <= instruction_reg(19 downto 18); -- Assuming reg_address is 2 bits
                REG2  <= reg_data_in;
                decode_done <= '1';
                
    
            when read_first_ram =>
                ram_rd_en <= '1';
                ram_address <=  instruction_reg(15 downto 8); 
                REG1 <= ram_data_in;
    
            when read_second_ram =>
                ram_rd_en <= '1';
                reg_rd_en <= '0';
                ram_address <=  instruction_reg(7 downto 0); 
                REG2 <= ram_data_in;
                decode_done <= ram_done;
                
    
            when execute =>
    
                decode_done <= '0';
                reg_rd_en <= '0';
                ram_rd_en <= '0';  
                if (unsigned (address_rom_out) < 255) then
                    address_rom_out <= std_logic_vector (signed (address_rom_out) + 1); -- Increment address for next ROM read
                else
                    address_rom_out <= (others => '0'); -- Reset address if it exceeds 255
                end if;
    
                -- ALU operation logic here
                operand1_alu <= REG1; 
                operand2_alu <= REG2; 
                alu_op_mode <= instruction_reg(23 downto 22); -- 
                execute_done <= '1'; 
                
    
    
            when writeback =>
                execute_done <= '0';
                -- address_rom_out <= std_logic_vector (signed(address_rom_out)+"00000001") 
            if (instruction_reg(21) = '0') then
                reg_wr_en <= '1';
                reg_address <= instruction_reg(17 downto 16); -- Assuming reg_address is 2 bits
               
                if alu_op_mode = "11" then   -- mov operation
                    reg_data_out <= REG2;
                else
                    reg_data_out <= alu_result; -- alu result
                end if;
                
                writeback_done <= '1';
            elsif (instruction_reg(21) = '1') then
                ram_wr_en <= '1';
                
                if alu_op_mode = "11" then   -- mov operation
                    ram_data_out <= REG2;
                else
                    ram_data_out <= alu_result; -- alu result
                end if;
                
                ram_address <= instruction_reg(15 downto 8); 
                writeback_done <= ram_done;
            end if;

                
    
    
    
            when others =>
                null; -- Default case, do nothing
        end case;
    end process;
    

    
    end Behavioral;
