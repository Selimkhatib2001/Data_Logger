library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

 
entity uart_rx is
    generic(
        clk_freq    : integer := 100_000_000;
        baud_rate   : integer := 115200
    );
    Port ( 
            clk         : in std_logic;  
            data_i      : in std_logic;
            start_i     : in std_logic;
            data_o      : out std_logic_vector (7 downto 0);
            rx_done     : out std_logic := '0'
            );
end uart_rx;

architecture Behavioral of uart_rx is

constant timer_lim : integer := (clk_freq / baud_rate); 

signal timer        : integer range 0 to timer_lim*3/2 := 0;
signal data_num     : integer range -1 to 8 := 7;
signal test_signal  : std_logic;
signal storage      : std_logic_vector (7 downto 0) := (others => '0');

type tx_state is (idle_state, start_state, receive_state, stop_state);
signal state : tx_state := idle_state;

begin

process(clk) begin
if rising_edge(clk) then

    case state is 

        when idle_state     =>
        rx_done <= '0';
        if (start_i = '1') and (data_i = '0') then
            state       <= start_state;
        else 
            state <= idle_state;
        end if;

        when start_state    =>
            storage     <= x"00";
            --if (data_i = '0') then
                if (timer >= (timer_lim/2)-1) then 
                        timer <= 0;
                        data_num <= 7;
                        state <= receive_state;
                else 
                    timer <= timer + 1;
               end if;
            --else
            --state <= start_state;
            --end if;

        when receive_state  =>

            if (data_num = -1) then
                --if (timer >= timer_lim -1 ) then
                --timer <= 0;
                
                --data_num <= 7;
                state <= stop_state;
                --else 
                --timer <= timer + 1;
                --end if;
            else  
                if (timer >= timer_lim -1 ) then
                    storage(data_num) <= data_i;
                    data_num <= data_num - 1; 
                    timer <= 0;
                else 
                    timer <= timer + 1;    
                end if;
            end if;
       
        when stop_state     =>
        rx_done <= '1';
        if (timer >= (timer_lim) -1) then
            timer <= 0;
            state <= idle_state;
        else
            timer <= timer + 1;
        end if;
                            
   end case;
end if;
end process;
    data_o <= storage;
end Behavioral;
