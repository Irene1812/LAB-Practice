------------------------------------------------------------
-- Dual-counter PWM generator                             
-- up1 + up2 = 255
------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity dual_counter is
    Port (
        clk    : in  STD_LOGIC;
        rst    : in  STD_LOGIC;  -- Active low
        up1    : in  STD_LOGIC_VECTOR(7 downto 0);
        up2    : in  STD_LOGIC_VECTOR(7 downto 0);
        count1 : out STD_LOGIC_VECTOR(7 downto 0);
        count2 : out STD_LOGIC_VECTOR(7 downto 0);
        pwm    : out STD_LOGIC
    );
end dual_counter;

architecture Behavioral of dual_counter is

    constant MIN : unsigned(7 downto 0) := (others => '0');
    constant MAX : unsigned(7 downto 0) := (others => '1');

    signal up1_u : unsigned(7 downto 0) := MAX;
    signal up2_u : unsigned(7 downto 0) := MIN;

    type STATE_TYPE is (LOW, HIGH);
    signal state : STATE_TYPE := LOW;

    signal count1_t : unsigned(7 downto 0) := MIN;
    signal count2_t : unsigned(7 downto 0) := MIN;

    signal pwm_t : STD_LOGIC := '0';

begin

    up1_u <= unsigned(up1);
    up2_u <= unsigned(up2);

    count1 <= STD_LOGIC_VECTOR(count1_t);
    count2 <= STD_LOGIC_VECTOR(count2_t);

    --------------------------------------------------
    -- PWM output, including the 0% and 100% endpoints.
    --------------------------------------------------
    pwm_t <= '0' when up1_u = MIN else
             '1' when up1_u = MAX else
             '0' when state = LOW else
             '1';

    pwm <= pwm_t;

    --------------------------------------------------
    -- PWM phase FSM.
    -- The endpoint checks also prevent evaluating
    -- up1_u - 1 or up2_u - 1 when a bound is zero.
    --------------------------------------------------
    FSM : process(clk, rst)
    begin
        if rst = '0' then
            state <= LOW;
        elsif rising_edge(clk) then
            if up1_u = MIN then
                state <= LOW;
            elsif up2_u = MIN then
                state <= HIGH;
            else
                case state is
                    when LOW =>
                        if count1_t >= (up2_u - 1) then
                            state <= HIGH;
                        end if;

                    when HIGH =>
                        if count2_t >= (up1_u - 1) then
                            state <= LOW;
                        end if;
                end case;
            end if;
        end if;
    end process FSM;

    --------------------------------------------------
    -- Counter1 measures the LOW interval.
    --------------------------------------------------
    counter1 : process(clk, rst)
    begin
        if rst = '0' then
            count1_t <= MIN;
        elsif rising_edge(clk) then
            if state = LOW and up1_u /= MIN and up2_u /= MIN then
                if count1_t >= (up2_u - 1) then
                    count1_t <= MIN;
                else
                    count1_t <= count1_t + 1;
                end if;
            else
                count1_t <= MIN;
            end if;
        end if;
    end process counter1;

    --------------------------------------------------
    -- Counter2 measures the HIGH interval.
    --------------------------------------------------
    counter2 : process(clk, rst)
    begin
        if rst = '0' then
            count2_t <= MIN;
        elsif rising_edge(clk) then
            if state = HIGH and up1_u /= MIN and up2_u /= MIN then
                if count2_t >= (up1_u - 1) then
                    count2_t <= MIN;
                else
                    count2_t <= count2_t + 1;
                end if;
            else
                count2_t <= MIN;
            end if;
        end if;
    end process counter2;

end Behavioral;
