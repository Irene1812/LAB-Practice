------------------------------------------------------------
-- Breathing light + Fast and Slow Breathing (快慢呼吸)    --
-- Reset       : SW7                                      --
-- Mode select : SW6 ('0': slow breath, '1': fast breath) --
------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity breathing_light is
    Generic (
        -- Slow-speed frequency division(for FPGA 100MHz = 10 ms;for simulation 1000)
		STEP_DIVIDER : positive := 1000000; 
        -- Fast Mode Multiplier(frequency division value divided by FAST_FACTOR)
		FAST_FACTOR  : positive := 5        
    );
    Port (
        clk      : in  STD_LOGIC;
        rst      : in  STD_LOGIC;
        mode_sel : in  STD_LOGIC; -- '0': slow breath, '1': fast breath
        pwm      : out STD_LOGIC
    );
end breathing_light;

architecture Behavioral of breathing_light is

    component dual_counter
        Port (
            clk    : in  STD_LOGIC;
            rst    : in  STD_LOGIC;
            up1    : in  STD_LOGIC_VECTOR(7 downto 0);
            up2    : in  STD_LOGIC_VECTOR(7 downto 0);
            count1 : out STD_LOGIC_VECTOR(7 downto 0);
            count2 : out STD_LOGIC_VECTOR(7 downto 0);
            pwm    : out STD_LOGIC
        );
    end component;

    constant MIN : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    constant MAX : STD_LOGIC_VECTOR(7 downto 0) := (others => '1');

    signal UB1 : STD_LOGIC_VECTOR(7 downto 0) := MAX;
    signal UB2 : STD_LOGIC_VECTOR(7 downto 0) := MIN;

    signal cnt1 : STD_LOGIC_VECTOR(7 downto 0);
    signal cnt2 : STD_LOGIC_VECTOR(7 downto 0);

    type STATE_TYPE is (DK, BR);
    signal state : STATE_TYPE := DK;

    signal pwm_t : STD_LOGIC;

    -- Synchronize the external `mode_sel` input to the 100 MHz clock domain
    signal mode_ff1  : STD_LOGIC := '0';
    signal mode_sync : STD_LOGIC := '0';

    -- Clock divider
    signal active_div  : integer range 1 to STEP_DIVIDER := STEP_DIVIDER;
    signal divider_cnt : integer range 0 to STEP_DIVIDER - 1 := 0;
    signal step_tick   : STD_LOGIC := '0';

begin

    pwm <= pwm_t;

    --------------------------------------------------
    -- HW1: PWM generator
    --------------------------------------------------
    U1 : dual_counter
        port map (
            clk    => clk,
            rst    => rst,
            up1    => UB1,
            up2    => UB2,
            count1 => cnt1,
            count2 => cnt2,
            pwm    => pwm_t
        );

    --------------------------------------------------
    -- Synchronize mode_sel to clk domain
    --------------------------------------------------
    sync_mode : process(clk, rst)
    begin
        if rst = '1' then
            mode_ff1  <= '0';
            mode_sync <= '0';
        elsif rising_edge(clk) then
            mode_ff1  <= mode_sel;
            mode_sync <= mode_ff1;
        end if;
    end process sync_mode;

    --------------------------------------------------
    -- Select divider by mode_sel ('0': slow, '1': fast)
    --------------------------------------------------
    active_div <= STEP_DIVIDER / FAST_FACTOR when mode_sync = '1' else STEP_DIVIDER;

    --------------------------------------------------
    -- Clock divider
    --------------------------------------------------
    clock_divider : process(clk, rst)
    begin
        if rst = '0' then
            divider_cnt <= 0;
            step_tick   <= '0';
        elsif rising_edge(clk) then
            if divider_cnt >= active_div - 1 then
                divider_cnt <= 0;
                step_tick   <= '1';
            else
                divider_cnt <= divider_cnt + 1;
                step_tick   <= '0';
            end if;
        end if;
    end process clock_divider;

    --------------------------------------------------
    -- FSM: DK -> BR -> DK
    --------------------------------------------------
    FSM_top : process(clk, rst)
    begin
        if rst = '0' then
            state <= DK;
        elsif rising_edge(clk) then
            case state is
                when DK =>
                    if UB1 = MIN then
                        state <= BR;
                    end if;

                when BR =>
                    if UB1 = MAX then
                        state <= DK;
                    end if;
            end case;
        end if;
    end process;

    --------------------------------------------------
    -- Upper_bound1: Brightness control
    --------------------------------------------------
    Upper_bound1 : process(clk, rst)
    begin
        if rst = '0' then
            UB1 <= MAX;
        elsif rising_edge(clk) then
            if step_tick = '1' then
                case state is
                    when DK =>
                        if UB1 > MIN then
                            UB1 <= UB1 - 1;
                        end if;

                    when BR =>
                        if UB1 < MAX then
                            UB1 <= UB1 + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;

    --------------------------------------------------
    -- Upper_bound2: Reverse brightness control
    --------------------------------------------------
    Upper_bound2 : process(clk, rst)
    begin
        if rst = '0' then
            UB2 <= MIN;
        elsif rising_edge(clk) then
            if step_tick = '1' then
                case state is
                    when DK =>
                        if UB2 < MAX then
                            UB2 <= UB2 + 1;
                        end if;

                    when BR =>
                        if UB2 > MIN then
                            UB2 <= UB2 - 1;
                        end if;
                end case;
            end if;
        end if;
    end process;

end Behavioral;