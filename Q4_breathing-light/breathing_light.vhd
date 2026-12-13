------------------------------------------------------------
-- Breathing light with slow/fast modes                   --
-- Reset       : SW7, active low ('0' = reset, '1' = run) --
-- Mode select : SW6 ('0' = slow, '1' = fast)             --
-- PWM period  : UB1 + UB2 = 255 clock cycles             --
-- Duty cycle  : UB1 / 255                                --
------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity breathing_light is
    Generic (
        -- Number of 100 MHz clock cycles per brightness step in slow mode.
        -- 1,000,000 cycles = 10 ms per step.
        STEP_DIVIDER : positive := 1000000;

        -- Fast mode divides STEP_DIVIDER by this factor.
        -- 1,000,000 / 5 = 200,000 cycles = 2 ms per step.
        FAST_FACTOR  : positive := 5
    );
    Port (
        clk      : in  STD_LOGIC;
        rst      : in  STD_LOGIC;  -- Active low
        mode_sel : in  STD_LOGIC;  -- '0': slow breath, '1': fast breath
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

    constant MIN : unsigned(7 downto 0) := (others => '0');
    constant MAX : unsigned(7 downto 0) := (others => '1');

    signal UB1 : unsigned(7 downto 0) := MAX;
    signal UB2 : unsigned(7 downto 0) := MIN;

    signal cnt1 : STD_LOGIC_VECTOR(7 downto 0);
    signal cnt2 : STD_LOGIC_VECTOR(7 downto 0);

    type STATE_TYPE is (DK, BR);
    signal state : STATE_TYPE := DK;

    signal pwm_t : STD_LOGIC := '0';

    -- Synchronize the external mode_sel input to the 100 MHz clock domain.
    signal mode_ff1  : STD_LOGIC := '0';
    signal mode_sync : STD_LOGIC := '0';

    -- Brightness-step enable generator. step_tick is an enable pulse,
    -- not a divided clock.
    signal active_div  : integer range 1 to STEP_DIVIDER := STEP_DIVIDER;
    signal divider_cnt : integer range 0 to STEP_DIVIDER - 1 := 0;
    signal step_tick   : STD_LOGIC := '0';

begin

    -- Reject generic combinations that would make active_div zero or
    -- silently truncate the intended fast-mode divider.
    assert STEP_DIVIDER >= FAST_FACTOR
        report "STEP_DIVIDER must be greater than or equal to FAST_FACTOR"
        severity failure;

    assert (STEP_DIVIDER mod FAST_FACTOR) = 0
        report "STEP_DIVIDER must be divisible by FAST_FACTOR"
        severity failure;

    -- Keep the LED off while reset is asserted. Without this gate,
    -- UB1 = MAX during reset would force pwm_t high.
    pwm <= '0' when rst = '0' else pwm_t;

    --------------------------------------------------
    -- PWM generator
    --------------------------------------------------
    U1 : dual_counter
        port map (
            clk    => clk,
            rst    => rst,
            up1    => STD_LOGIC_VECTOR(UB1),
            up2    => STD_LOGIC_VECTOR(UB2),
            count1 => cnt1,
            count2 => cnt2,
            pwm    => pwm_t
        );

    --------------------------------------------------
    -- Synchronize mode_sel to the clk domain.
    -- Reset is active low, consistent with every
    -- other process in this design.
    --------------------------------------------------
    sync_mode : process(clk, rst)
    begin
        if rst = '0' then
            mode_ff1  <= '0';
            mode_sync <= '0';
        elsif rising_edge(clk) then
            mode_ff1  <= mode_sel;
            mode_sync <= mode_ff1;
        end if;
    end process sync_mode;

    --------------------------------------------------
    -- Select the brightness-step divider by mode.
    --------------------------------------------------
    active_div <= STEP_DIVIDER / FAST_FACTOR when mode_sync = '1'
                  else STEP_DIVIDER;

    --------------------------------------------------
    -- Generate one step_tick pulse every active_div
    -- clock cycles.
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
    -- Brightness direction FSM: DK -> BR -> DK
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
    end process FSM_top;

    --------------------------------------------------
    -- UB1 controls the PWM high time.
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
    end process Upper_bound1;

    --------------------------------------------------
    -- UB2 controls the PWM low time and moves in the
    -- opposite direction, preserving UB1 + UB2 = 255.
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
    end process Upper_bound2;

end Behavioral;
