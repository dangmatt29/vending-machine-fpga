-- seg7_decoder.vhd
-- Hex digit to 7-segment pattern (active low, seg(0) = a ... seg(6) = g).
-- Written as a selected assignment so every input has an output and no
-- latch can be inferred.
library ieee;
use ieee.std_logic_1164.all;

entity seg7_decoder is
    port (
        x   : in  std_logic_vector(3 downto 0);
        seg : out std_logic_vector(0 to 6)
    );
end entity;

architecture rtl of seg7_decoder is
begin
    with x select seg <=
        "0000001" when "0000",  -- 0
        "1001111" when "0001",  -- 1
        "0010010" when "0010",  -- 2
        "0000110" when "0011",  -- 3
        "1001100" when "0100",  -- 4
        "0100100" when "0101",  -- 5
        "0100000" when "0110",  -- 6
        "0001111" when "0111",  -- 7
        "0000000" when "1000",  -- 8
        "0000100" when "1001",  -- 9
        "0000010" when "1010",  -- a
        "1100000" when "1011",  -- b
        "0110001" when "1100",  -- C
        "1000010" when "1101",  -- d
        "0110000" when "1110",  -- E
        "0111000" when "1111",  -- F
        "1111111" when others;  -- all segments off
end architecture;
