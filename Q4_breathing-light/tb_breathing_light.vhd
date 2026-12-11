library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_breathing_light is
end tb_breathing_light;

architecture behavior of tb_breathing_light is

    component breathing_light
        Generic (
            STEP_DIVIDER : positive := 1000000;
            FAST_FACTOR  : positive := 5
        );
        Port (
            clk      : in  STD_LOGIC;
            rst      : in  STD_LOGIC;
            mode_sel : in  STD_LOGIC;
            pwm      : out STD_LOGIC
        );
    end component;

    -- Inputs
    signal clock    : STD_LOGIC := '0';
    signal reset    : STD_LOGIC := '0';
    signal mode_sel : STD_LOGIC := '0';

    -- Output
    signal pwm : STD_LOGIC;

    -- Clock period = 10 ns (100 MHz)
    constant clock_period : time := 10 ns;

begin

    -- Instantiate UUT
    uut: breathing_light
        generic map (
            STEP_DIVIDER => 100,
            FAST_FACTOR  => 5
        )
        port map (
            clk      => clock,
            rst      => reset,
            mode_sel => mode_sel,
            pwm      => pwm
        );

    -- Clock process
    clock_process : process
    begin
        clock <= '0';
        wait for clock_period / 2;

        clock <= '1';
        wait for clock_period / 2;
    end process;

    -- Stimulus process
    stimulus_process : process
    begin
        reset    <= '0';
        mode_sel <= '0';
        wait for 100 ns;

        -- Slow Breathing
        reset <= '1';
        wait for 300 us;

        -- Switch to fast breathing
        mode_sel <= '1';
        wait for 100 us;

        -- Switch to slow breathing
        mode_sel <= '0';
        wait for 150 us;

        wait;
    end process;

end behavior;