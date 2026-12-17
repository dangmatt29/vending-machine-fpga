-- tb_top.vhd
-- Self-checking testbench for the whole design. Small generics keep the
-- simulation short: 4-cycle debounce, 60-cycle door time.
-- Run with:  make sim   (GHDL)
library ieee;
use ieee.std_logic_1164.all;

entity tb_top is
end entity;

architecture sim of tb_top is
    constant CLK_PERIOD : time := 10 ns;          -- 100 MHz
    constant DEBOUNCE   : positive := 4;
    constant DOOR_TIME  : positive := 60;

    signal clk    : std_logic := '0';
    signal rst    : std_logic := '1';
    signal euro_1 : std_logic := '0';
    signal euro_2 : std_logic := '0';
    signal door   : std_logic;
    signal seg    : std_logic_vector(0 to 6);
    signal an     : std_logic_vector(3 downto 0);
    signal done   : boolean := false;

    signal errors     : natural := 0;
    signal door_count : natural := 0;            -- number of door openings

    constant SEG_A : std_logic_vector(0 to 6) := "0000010";  -- IDLE
    constant SEG_B : std_logic_vector(0 to 6) := "1100000";  -- ONE_EURO
    constant SEG_C : std_logic_vector(0 to 6) := "0110001";  -- DISPENSE
begin
    clk <= not clk after CLK_PERIOD / 2 when not done;

    dut : entity work.top
        generic map (DEBOUNCE_CYCLES => DEBOUNCE, DOOR_CYCLES => DOOR_TIME)
        port map (clk => clk, rst => rst, euro_1 => euro_1, euro_2 => euro_2,
                  door => door, seg => seg, an => an);

    -- Count rising edges of the door output.
    process (clk)
        variable prev : std_logic := '0';
    begin
        if rising_edge(clk) then
            if door = '1' and prev = '0' then
                door_count <= door_count + 1;
            end if;
            prev := door;
        end if;
    end process;

    stimulus : process
        procedure wait_cycles(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
        end procedure;

        -- A press with bouncing at both ends, held for `hold` cycles.
        procedure press(signal b : out std_logic; hold : natural := 10) is
        begin
            b <= '1'; wait_cycles(1); b <= '0'; wait_cycles(1);   -- bounce
            b <= '1'; wait_cycles(hold);
            b <= '0'; wait_cycles(1); b <= '1'; wait_cycles(1);   -- bounce
            b <= '0'; wait_cycles(DEBOUNCE + 6);
        end procedure;

        procedure expect(name : string; exp_seg : std_logic_vector(0 to 6);
                         exp_door : std_logic) is
        begin
            if seg /= exp_seg or door /= exp_door then
                report "FAIL: " & name severity error;
                errors <= errors + 1;
            else
                report "ok:   " & name severity note;
            end if;
            wait_cycles(1);
        end procedure;

        procedure expect_openings(name : string; n : natural) is
        begin
            if door_count /= n then
                report "FAIL: " & name & " (door openings = "
                       & natural'image(door_count) & ")" severity error;
                errors <= errors + 1;
            else
                report "ok:   " & name severity note;
            end if;
            wait_cycles(1);
        end procedure;

        procedure wait_door_closed is
        begin
            wait_cycles(DOOR_TIME + 5);
        end procedure;
    begin
        wait_cycles(5);
        rst <= '0';
        wait_cycles(5);
        expect("after reset: IDLE", SEG_A, '0');

        -- Single 2 EUR coin.
        press(euro_2);
        expect("2 EUR -> DISPENSE", SEG_C, '1');
        wait_door_closed;
        expect("door closes, back to IDLE", SEG_A, '0');
        expect_openings("one opening for 2 EUR", 1);

        -- Two 1 EUR coins.
        press(euro_1);
        expect("1 EUR -> ONE_EURO", SEG_B, '0');
        press(euro_1);
        expect("second 1 EUR -> DISPENSE", SEG_C, '1');
        wait_door_closed;
        expect_openings("one opening for 1+1 EUR", 2);

        -- 2 EUR coin rejected in ONE_EURO (no change given).
        press(euro_1);
        press(euro_2);
        expect("2 EUR rejected in ONE_EURO", SEG_B, '0');

        -- Reset during operation.
        rst <= '1'; wait_cycles(4); rst <= '0'; wait_cycles(4);
        expect("reset -> IDLE", SEG_A, '0');

        -- A long press is still one coin.
        press(euro_1, hold => 200);
        expect("long press = one coin", SEG_B, '0');
        press(euro_1);
        wait_door_closed;

        -- Coins pressed while the door is open are ignored.
        press(euro_2);
        press(euro_2);
        wait_door_closed;
        expect("coin during DISPENSE ignored", SEG_A, '0');
        expect_openings("no extra opening", 4);

        -- Pure bounce shorter than the debounce time is not a coin.
        euro_1 <= '1'; wait_cycles(2); euro_1 <= '0';
        wait_cycles(DEBOUNCE + 6);
        expect("glitch shorter than debounce ignored", SEG_A, '0');

        if errors = 0 then
            report "ALL TESTS PASSED" severity note;
        else
            report natural'image(errors) & " TEST(S) FAILED" severity failure;
        end if;
        done <= true;
        wait;
    end process;
end architecture;
