
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_arith.all;
use IEEE.std_logic_unsigned.all;

entity clk_div is
    Port ( clk : in STD_LOGIC;
           clk_1Hz : out STD_LOGIC);        
end clk_div;

architecture Behavioral of clk_div is

signal counter: STD_LOGIC_VECTOR (25 downto 0);
signal clk_1Hz_tmp: STD_LOGIC:='0';

begin

process (clk)
begin
    if (clk'event and clk='1') then
        counter<= counter + 1;
        if counter= X"2FAF080" then --counter is 50 000 000 in hex
            clk_1Hz_tmp <= not clk_1Hz_tmp; 
            counter <= (others => '0');           
        end if;        
    end if;
end process;

clk_1Hz<=clk_1Hz_tmp;

end Behavioral;
