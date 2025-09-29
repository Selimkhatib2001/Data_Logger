library IEEE;
library UNISIM;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use UNISIM.VCOMPONENTS.ALL;


entity top is
    Port (  
        clk                 : in STD_LOGIC;
        reset_i             : in STD_LOGIC;
        Vaux0_v_n           : in STD_LOGIC;
        Vaux0_v_p           : in STD_LOGIC;
        Vp_Vn_v_n           : in STD_LOGIC;
        Vp_Vn_v_p           : in STD_LOGIC;
        filter_sw           : in std_logic;
        led_control_1       : out std_logic;
        led_control_2       : out std_logic_vector (7 downto 0) := (others => '0');
        led_control_3       : out std_logic;
        system_o            : out std_logic
        --rd_en             : in std_logic;
        --received_signal   : in std_logic;


        --drp_dwe     : in STD_LOGIC; -- Write enable for the DRP
        --drp_daddr   : in STD_LOGIC_VECTOR (6 downto 0); -- Address bus for the DRP
         -- Enable signal for the DRP
        --drp_di      : in STD_LOGIC_VECTOR (15 downto 0); -- Input data for the DRP
        --drp_do      : out STD_LOGIC_VECTOR (11 downto 0) -- Output data from the DRP
        --drp_drdy    : out STD_LOGIC -- Data ready signal for the DRP
        --drp_den     : in STD_LOGIC := '0';
        --channel_out : out STD_LOGIC_VECTOR (4 downto 0); -- Channel selection outputs
        --eoc_out_0   : out STD_LOGIC; -- End of conversion signal
        --eos_out_0   : out STD_LOGIC; -- End of sequence signal
        --busy_out_0  : out STD_LOGIC; -- Busy signal
        --alarm_out_0 : out STD_LOGIC -- Alarm output
    );
end top;

architecture Behavioral of top is

    -----------XADC SIGNALS----------- /* data */
    signal cikis_o          : STD_LOGIC_VECTOR (15 downto 0);
    signal drp_dwe          : STD_LOGIC := '0';                                   -- Default initialization
    signal adress_vaux      : STD_LOGIC_VECTOR (6 downto 0) := "0010000";         -- Default initialization
    signal drp_den          : STD_LOGIC := '1';                                   -- Default initialization
    signal drp_di           : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');  -- Default initialization
    signal drp_drdy         : STD_LOGIC;
    signal busy             : STD_LOGIC;
    
    -----------FIFO-----------
    signal r_data_o         : std_logic_vector (7 downto 0);
    signal rd_en            : std_logic := '0';
    constant depth          : integer := 4;
    signal test             : std_logic := '0';
    
    -----------HPF------------ 
    constant clk_freq       : integer := 100_000_000;
    signal filtered_signal  : std_logic_vector (7 downto 0);

    ---------UART TX----------
    constant baud_rate      : integer := 921600;
    constant stopbit        : integer := 1;
    signal format           : std_logic;
    signal tx_done          : std_logic;
    signal test_tx          : std_logic;
    signal tx_start         : std_logic;

    --------UART RX-----------
    signal rx_data          : std_logic_vector (7 downto 0);
    signal rx_done          : std_logic;
    signal rx_start         : std_logic;

    -------SYSTEM------------
    signal sistem_cikis     : std_logic;


    component design_1 is
        port (
            Vp_Vn_v_n       : in STD_LOGIC;
            Vp_Vn_v_p       : in STD_LOGIC;
            Vaux0_v_n       : in STD_LOGIC;
            Vaux0_v_p       : in STD_LOGIC;
            clk             : in STD_LOGIC;
            reset_i         : in STD_LOGIC;

            s_drp_dwe       : in STD_LOGIC;                         -- Write enable for the DRP
            s_drp_daddr     : in STD_LOGIC_VECTOR (6 downto 0);     -- Address bus for the DRP
            s_drp_den       : in STD_LOGIC;                         -- Enable signal for the DRP
            s_drp_di        : in STD_LOGIC_VECTOR (15 downto 0);    -- Input data for the DRP
            s_drp_do        : out STD_LOGIC_VECTOR (15 downto 0);   -- Output data from the DRP
            s_drp_drdy      : out STD_LOGIC;                        -- Data ready signal for the DRP

            channel_out_0   : out STD_LOGIC_VECTOR (4 downto 0);    -- Channel selection outputs
            alarm_out_0     : out STD_LOGIC;                        -- Alarm output
            eoc_out_0       : out STD_LOGIC;                        -- End of conversion signal
            eos_out_0       : out STD_LOGIC;                        -- End of sequence signal
            busy_out_0      : out STD_LOGIC                         -- Busy signal
        );
    end component design_1;
 
    component fifo is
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
    end component;

    component highpass_filter is
        generic (
                clk_freq    : integer := 100_000_000
        );    
         port( 
                clk     : in    STD_LOGIC;
                data_in : in    STD_LOGIC_VECTOR (7 downto 0);
                data_o  : out   STD_LOGIC_VECTOR (7 downto 0)     
            );
    end component;

    component uart_tx is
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
    end component;

begin
    -- Instantiate the design_1 component
    ----------------------------------------------------------
    -- xadc : entity work.xadc_wiz_0 --
    --EĞER BUNU YAPARSAM XADC TANIMALADAN INSTANTIATION OLMADAN ÇALIŞIYOR
    ----------------------------------------------------------

    design_1_i:  design_1
    port map (
        Vp_Vn_v_n       => Vp_Vn_v_n,
        Vp_Vn_v_p       => Vp_Vn_v_p,
        Vaux0_v_n       => Vaux0_v_n,
        Vaux0_v_p       => Vaux0_v_p,
        clk             => clk, 
        reset_i         => reset_i,
    
        s_drp_dwe       => drp_dwe,     -- YAZMA
        s_drp_daddr     => adress_vaux, -- ADRESS 
        s_drp_den       => drp_den,     -- ENABLE 
        s_drp_di        => drp_di,      -- INPUT DATA
        s_drp_do        => cikis_o,     -- OUTPUT DATA
        s_drp_drdy      => drp_drdy,    -- OKUMA
        busy_out_0      => busy,

        channel_out_0   => open,
        alarm_out_0     => open,
        eoc_out_0       => open,
        eos_out_0       => open
    );

    fifo_c :  fifo
    generic map (
            depth       => depth
    )
    port map(
            clk         => clk,
            w_data_i    => cikis_o(15 downto 4),
            rd_en       => rd_en,
            wr_en       => busy,
            test        => test,
            r_data_o    => r_data_o
    );

    hpf_c :  highpass_filter
        generic map (
            clk_freq  => clk_freq
        )
        port map (
            clk       => clk,
            data_in   => r_data_o,--r_data_o,
            data_o    => filtered_signal
        );

    tx_module : uart_tx 
        generic map(
            clk_freq    => clk_freq,
            baud_rate   => baud_rate,
            stopbit     => stopbit
        )
        port map(
            clk         => clk,
            start_i     => tx_start,  
            data_in     => filtered_signal,
            data_out    => sistem_cikis, 
            test_tx     => test_tx,
            tx_done     => tx_done
        );

P_MAIN:process(clk) begin
    if (rising_edge(clk)) then
        if (busy = '0') then
            tx_start <= '1';
        else 
            tx_start <= '0';
        end if;
        if(tx_done = '1') then
            rd_en <= '1';
        else 
            rd_en <= '0';
        end if;
        
    end if; 
end process P_MAIN;
    led_control_1 <= test;
    led_control_2 <= cikis_o(11 downto 4);
    led_control_3 <= test_tx;
    system_o <= sistem_cikis;
end Behavioral;