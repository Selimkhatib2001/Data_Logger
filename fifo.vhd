library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fifo is
    generic(
            depth       : integer := 4
    );
    Port (  
            clk         : in STD_LOGIC;
            w_data_i    : in std_logic_vector (11 downto 0);
            rd_en       : in std_logic;
            wr_en       : in std_logic;
            test        : out std_logic := '0';
            r_data_o    : out std_logic_vector (7 downto 0)
    );
end fifo;

architecture Behavioral of fifo is

signal temp_reg     : std_logic_vector (11 downto 0) := (others => 'U');
signal writed_data  : integer       := 0;

type fifo_array is array (0 to depth) of std_logic_vector (11 downto 0);
signal matrix : fifo_array;

--type temp_state is (idle,zero_state,first_state,second_state);
--signal state : temp_state := idle;

begin

process(clk) begin
if (rising_edge(clk)) then
    if (wr_en = '0') then
        test <= '1';
        matrix(writed_data)     <= w_data_i;

        if (writed_data < depth) then
        writed_data             <= writed_data + 1;
        end if;

    else
        test <= '0';
        if (rd_en = '1') then
            temp_reg    <= matrix(0);
            for i in 0 to depth-1 loop
                matrix(i) <= matrix(i+1);
            end loop;
        end if;
    end if;
end if;
end process;
    r_data_o    <= temp_reg (11 downto 4);    
end Behavioral;