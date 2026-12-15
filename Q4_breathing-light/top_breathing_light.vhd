
------------------------------------------------------------
-- Top-level module for Breathing Light
-- Clock       : 100 MHz
-- Reset       : SW7, active low ('0' = reset)
-- Mode select : SW6 ('0' = slow, '1' = fast)
-- LED         : PWM output
------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_breathing_light is
    Port (
        clk : in  STD_LOGIC;
        SW7 : in  STD_LOGIC;
        SW6 : in  STD_LOGIC;
        LED : out STD_LOGIC
    );
end top_breathing_light;

architecture Behavioral of top_breathing_light is

    --------------------------------------------------
    -- Component Declaration
    --------------------------------------------------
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

    --------------------------------------------------
    -- Breathing Light Instance
    --------------------------------------------------
    U1 : breathing_light
        generic map (
            STEP_DIVIDER => 1000000,
            FAST_FACTOR  => 5
        )
        port map (
            clk      => clk,
            rst      => SW7,
            mode_sel => SW6,
            pwm      => LED
        );

end Behavioral;
