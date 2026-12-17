-- top.vhd
-- Basys 3 top level: everything runs on the 100 MHz board clock.
-- There is no derived 1 Hz clock any more; time is measured by counters.
library ieee;
use ieee.std_logic_1164.all;

entity top is
    generic (
        DEBOUNCE_CYCLES : positive := 1_000_000;    -- 10 ms
        DOOR_CYCLES     : positive := 100_000_000   -- 1 s
    );
    port (
        clk    : in  std_logic;                     -- 100 MHz
        rst    : in  std_logic;                     -- push-button, active high
        euro_1 : in  std_logic;                     -- push-button
        euro_2 : in  std_logic;                     -- push-button
        door   : out std_logic;                     -- LED
        seg    : out std_logic_vector(0 to 6);
        an     : out std_logic_vector(3 downto 0)
    );
end entity;

architecture structural of top is
    signal rst_ff1, rst_sync   : std_logic := '1';
    signal coin_1, coin_2      : std_logic;
    signal disp                : std_logic_vector(3 downto 0);
begin
    -- The reset button is asynchronous too: synchronize it before use.
    process (clk)
    begin
        if rising_edge(clk) then
            rst_ff1  <= rst;
            rst_sync <= rst_ff1;
        end if;
    end process;

    in_1 : entity work.button_input
        generic map (STABLE_CYCLES => DEBOUNCE_CYCLES)
        port map (clk => clk, rst => rst_sync, btn_raw => euro_1, pressed => coin_1);

    in_2 : entity work.button_input
        generic map (STABLE_CYCLES => DEBOUNCE_CYCLES)
        port map (clk => clk, rst => rst_sync, btn_raw => euro_2, pressed => coin_2);

    fsm : entity work.vending_fsm
        generic map (DOOR_CYCLES => DOOR_CYCLES)
        port map (clk => clk, rst => rst_sync, coin_1 => coin_1, coin_2 => coin_2,
                  door => door, disp => disp);

    dec : entity work.seg7_decoder
        port map (x => disp, seg => seg);

    an <= "1110";   -- only the rightmost digit is used
end architecture;
