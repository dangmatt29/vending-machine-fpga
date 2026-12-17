-- button_input.vhd
-- Turns a raw push-button into a clean one-clock pulse per press:
--   1. two-flip-flop synchronizer (the button is asynchronous to clk)
--   2. debouncer: the level must be stable for STABLE_CYCLES clocks
--   3. rising-edge detector: one pulse per press, however long it is held
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity button_input is
    generic (
        STABLE_CYCLES : positive := 1_000_000   -- 10 ms at 100 MHz
    );
    port (
        clk     : in  std_logic;
        rst     : in  std_logic;                -- synchronous, active high
        btn_raw : in  std_logic;
        pressed : out std_logic                 -- one-clock pulse
    );
end entity;

architecture rtl of button_input is
    signal sync_ff1, sync_ff2 : std_logic := '0';
    signal stable_level       : std_logic := '0';
    signal stable_prev        : std_logic := '0';
    signal count              : natural range 0 to STABLE_CYCLES - 1 := 0;
begin
    process (clk)
    begin
        if rising_edge(clk) then
            -- 1. synchronizer
            sync_ff1 <= btn_raw;
            sync_ff2 <= sync_ff1;

            if rst = '1' then
                stable_level <= '0';
                stable_prev  <= '0';
                count        <= 0;
            else
                -- 2. debouncer
                if sync_ff2 = stable_level then
                    count <= 0;
                elsif count = STABLE_CYCLES - 1 then
                    stable_level <= sync_ff2;
                    count        <= 0;
                else
                    count <= count + 1;
                end if;

                -- 3. edge detector
                stable_prev <= stable_level;
            end if;
        end if;
    end process;

    pressed <= stable_level and not stable_prev;
end architecture;
