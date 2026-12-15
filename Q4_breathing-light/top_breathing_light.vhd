------------------------------------------------------------
-- Board top for the breathing-light design               --
-- Synthesis top: top_breathing_light                     --
-- Reset       : SW7, active low ('0' = reset, '1' = run) --
-- Mode select : SW6 ('0' = slow, '1' = fast)             --
-- PWM output  : LED0                                     --
------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_breathing_light is
    Generic (
        STEP_DIVIDER : positive := 1000000;
        FAST_FACTOR  : positive := 5
    );
    Port (
        clk      : in  STD_LOGIC;
        rst      : in  STD_LOGIC;  -- Active low
        mode_sel : in  STD_LOGIC;  -- '0': slow breath, '1': fast breath
        pwm      : out STD_LOGIC
    );
end top_breathing_light;

architecture Behavioral of top_breathing_light is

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

begin

    U_BREATHING_LIGHT : breathing_light
        generic map (
            STEP_DIVIDER => STEP_DIVIDER,
            FAST_FACTOR  => FAST_FACTOR
        )
        port map (
            clk      => clk,
            rst      => rst,
            mode_sel => mode_sel,
            pwm      => pwm
        );

end Behavioral;
