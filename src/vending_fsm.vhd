-- vending_fsm.vhd
-- Moore state machine of a 2 EUR vending machine (1 EUR and 2 EUR coins,
-- no change). Runs on the board clock; coins arrive as one-clock pulses and
-- the door stays open for DOOR_CYCLES clocks.
--
-- IDLE     : 1 EUR -> ONE_EURO, 2 EUR -> DISPENSE, both at once -> rejected
-- ONE_EURO : 1 EUR -> DISPENSE, 2 EUR or both -> rejected (no change given)
-- DISPENSE : door open; coins ignored; back to IDLE after DOOR_CYCLES
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vending_fsm is
    generic (
        DOOR_CYCLES : positive := 100_000_000   -- 1 s at 100 MHz
    );
    port (
        clk    : in  std_logic;
        rst    : in  std_logic;                 -- synchronous, active high
        coin_1 : in  std_logic;                 -- one-clock pulse
        coin_2 : in  std_logic;                 -- one-clock pulse
        door   : out std_logic;
        disp   : out std_logic_vector(3 downto 0)  -- hex digit for the display
    );
end entity;

architecture rtl of vending_fsm is
    type state_t is (IDLE, ONE_EURO, DISPENSE);
    signal state      : state_t := IDLE;
    signal door_timer : natural range 0 to DOOR_CYCLES - 1 := 0;
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state      <= IDLE;
                door_timer <= 0;
            else
                case state is
                    when IDLE =>
                        if coin_1 = '1' and coin_2 = '0' then
                            state <= ONE_EURO;
                        elsif coin_2 = '1' and coin_1 = '0' then
                            state      <= DISPENSE;
                            door_timer <= 0;
                        end if;

                    when ONE_EURO =>
                        if coin_1 = '1' and coin_2 = '0' then
                            state      <= DISPENSE;
                            door_timer <= 0;
                        end if;

                    when DISPENSE =>
                        if door_timer = DOOR_CYCLES - 1 then
                            state <= IDLE;
                        else
                            door_timer <= door_timer + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;

    -- Moore outputs: depend on the state only.
    door <= '1' when state = DISPENSE else '0';

    with state select disp <=
        x"A" when IDLE,       -- shows "a"
        x"B" when ONE_EURO,   -- shows "b"
        x"C" when DISPENSE;   -- shows "C"
end architecture;
