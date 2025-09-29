library IEEE;
library ieee_proposed;
use ieee_proposed.fixed_pkg.all;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity highpass_filter is
    generic (
            clk_freq    : integer := 100_000_000
    );    
     port( 
            clk     : in    STD_LOGIC;
            data_in : in    STD_LOGIC_VECTOR (7 downto 0);
            data_o  : out   STD_LOGIC_VECTOR (7 downto 0)     
        );
end highpass_filter;

architecture Behavioral of highpass_filter is

constant timer_lim  : integer := clk_freq/clk_freq;
constant alpha      : real := 0.5; --ufixed (-1 downto -11) := to_ufixed(0.97,-1,-11); 

signal idle         : std_logic := '1'; 
signal reg_1        : sfixed (7 downto 0)   := (others => 'U');
signal reg_2        : sfixed (7 downto 0)   := (others => '0');
signal cikis_o      : sfixed (7 downto 0)   := (others => 'U');
signal float_var    : sfixed (7 downto -8) := (others => '0');


signal test         : std_logic;
signal timer        : integer range 0 to timer_lim := 0;

begin


P_MAIN : process (clk) begin
if (rising_edge(clk)) then
        float_var   <=  alpha*reg_2;
        reg_1       <=  to_sfixed(data_in,7,0);
        cikis_o     <=  resize(reg_1-float_var, reg_1);
        idle        <= '0';
        reg_2       <= reg_1;
end if;
end process P_MAIN;
    data_o <= to_slv(cikis_o);
end Behavioral;