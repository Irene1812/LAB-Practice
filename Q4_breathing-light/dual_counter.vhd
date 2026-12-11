library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity dual_counter is
    Port (
        clk    : in  STD_LOGIC;
        rst    : in  STD_LOGIC;
        up1    : in  STD_LOGIC_VECTOR(7 downto 0);
        up2    : in  STD_LOGIC_VECTOR(7 downto 0);
        count1 : out STD_LOGIC_VECTOR(7 downto 0);
        count2 : out STD_LOGIC_VECTOR(7 downto 0);
        pwm    : out STD_LOGIC
    );
end dual_counter;

architecture Behavioral of dual_counter is

    constant MIN : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    constant MAX : STD_LOGIC_VECTOR(7 downto 0) := (others => '1');

    type STATE_TYPE is (LOW, HIGH);
    signal state : STATE_TYPE := LOW;

    signal count1_t : STD_LOGIC_VECTOR(7 downto 0) := MIN;
    signal count2_t : STD_LOGIC_VECTOR(7 downto 0) := MIN;

    signal pwm_t : STD_LOGIC;

begin

    count1 <= count1_t;
    count2 <= count2_t;

    --------------------------------------------------
    -- PWM output
    --------------------------------------------------
    pwm_t <= '0' when up1 = MIN else
             '1' when up1 = MAX else
             '0' when state = LOW else
             '1';

    pwm <= pwm_t;

    --------------------------------------------------
    -- FSM process
    --------------------------------------------------
    FSM : process(clk, rst)
    begin
        if rst = '0' then
            state <= LOW;

        elsif rising_edge(clk) then

            if up1 = MIN then
                state <= LOW;

            elsif up2 = MIN then
                state <= HIGH;

            else
                case state is

                    when LOW =>
                        if count1_t >= (up2 - 1) then
                            state <= HIGH;
                        end if;

                    when HIGH  =>
                        if count2_t >= (up1 - 1) then
                            state <= LOW;
                        end if;

                end case;
            end if;

        end if;
    end process;

    --------------------------------------------------
    -- Counter1 process
    --------------------------------------------------
    counter1 : process(clk, rst)
    begin
        if rst = '0' then
            count1_t <= MIN;

        elsif rising_edge(clk) then

            if state = LOW and
               up1 /= MIN and
               up2 /= MIN then

                if count1_t >= (up2 - 1) then
                    count1_t <= MIN;
                else
                    count1_t <= count1_t + 1;
                end if;

            else
                count1_t <= MIN;
            end if;

        end if;
    end process;

    --------------------------------------------------
    -- Counter2 process
    --------------------------------------------------
    counter2 : process(clk, rst)
    begin
        if rst = '0' then
            count2_t <= MIN;

        elsif rising_edge(clk) then

            if state = HIGH and
               up1 /= MIN and
               up2 /= MIN then

                if count2_t >= (up1 - 1) then
                    count2_t <= MIN;
                else
                    count2_t <= count2_t + 1;
                end if;

            else
                count2_t <= MIN;
            end if;

        end if;
    end process;

end Behavioral;