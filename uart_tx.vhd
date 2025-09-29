library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity uart_tx is
    generic(
        clk_freq    : integer := 100_000_000;
        baud_rate   : integer := 921600;
        stopbit     : integer := 1
    );
    Port ( 
        clk         : in    std_logic;
        start_i     : in    std_logic;
        data_in     : in    std_logic_vector (7 downto 0);
        data_out    : out   std_logic;
        test_tx     : out   std_logic;
        tx_done     : out   std_logic
    );
end uart_tx;

architecture Behavioral of uart_tx is

    constant timer_lim      : integer := clk_freq/baud_rate;
    constant stopbit_lim    : integer := (clk_freq/baud_rate)*stopbit;
    
    signal timer        : integer range 0 to timer_lim := 0;
    signal data_num     : integer := 0;
    signal data_frame   : std_logic_vector(7 downto 0) := (others => '0');
    signal output_o     : std_logic;

    type tx_state is (idle_state, start_state, data_state, end_state);
    signal state : tx_state := idle_state;

begin

    process(clk) begin
        if rising_edge(clk) then

            case state is
                when idle_state =>
                    output_o <= '1';
                    tx_done <= '0';
                    if start_i = '1' then
                        state <= start_state;
                        output_o <= '0';
                    end if;
                    
                when start_state =>
                    data_frame (7 downto 0) <= x"00";
                    data_frame (7 downto 0) <= data_in (7 downto 0);
                    if timer >= timer_lim - 1 then
                        state <= data_state;
                        timer <= 0;
                        data_num <= 0;
                    else 
                        timer <= timer + 1;
                        output_o <= '0'; 
                    end if;

                when data_state =>
                test_tx <= '1';
               if (data_num = 8) then  
                       state <= end_state;
                       data_num <= 0;
               else 
                       if (timer >= timer_lim - 1) then
                               data_num <= data_num + 1;
                               timer <= 0;
                       else 
                               timer <= timer + 1;
                               output_o <= data_frame(data_num);         
                       end if;
               end if;

            --    if (data_num = 8) then  
            --            state <= end_state;
            --            data_num <= 0;
            --    else 
            --            if (timer >= timer_lim - 1) then
            --                    data_num <= data_num + 1;
            --                    timer <= 0;
            --            else 
            --                    timer <= timer + 1;
            --                    output_o <= data_frame(data_num);         
            --            end if;
            --    end if;


                when end_state =>
               tx_done <= '1';
               test_tx <= '0';
               if(timer >= stopbit_lim -1) then
                   timer <= 0;
                   state <= idle_state;
               else 
                   timer <= timer + 1;
                   output_o <= '1';
               end if;
   --   if (start_i = '1') then
   --    if (timer >= stopbit_lim - 1) then
   --        state <= start_state;
   --        timer <= 0;
   --    else
   --        timer <= timer + 1;
   --        output_o <= '1';  -- Send stop bit
   --    end if;
   --else 

   --    if (timer >= stopbit_lim - 1) then
   --        state <= idle_state;
   --        timer <= 0;
   --    else
   --        timer <= timer + 1;
   --        output_o <= '1';  -- Send stop bit
   --    end if;
   --end if;

            end case;
        end if;
    end process;
        data_out <= output_o;
end Behavioral;
