library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fsm2 is
    Port ( euro_1 : in STD_LOGIC;
           euro_2 : in STD_LOGIC;
           rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           door : out STD_LOGIC;
           disp : out STD_LOGIC_VECTOR (3 downto 0));
end fsm2;

architecture Behavioral of fsm2 is

type state is (a, b, c);
signal present_state, next_state: state;

begin

-- In questa sezione viene stabilito come avvengono le transizioni
sync_process: process(clk, rst)
begin 
    if rising_edge(clk) then -- le transizioni avvengono nel fronte di salita
        if(rst='1') then -- definisco il reset nel sync_process così da prevalere su tutti gli stati
            present_state <=a;
        else present_state<=next_state;
        end if;
     end if;
end process;

-- In questa sezione vengono descritte le transizioni di ogni
-- stato in funzione di euro_1 ed euro_2
next_state_process: process (present_state, euro_1, euro_2)
begin
next_state <= present_state;

if (rst/='1') then  -- la macchina funziona solo se rst=0 
case (present_state) is 
    when a =>   -- descrizione degli stati successivi di a
    if (euro_1 ='1' and euro_2='0') then 
        next_state <= b;
    end if;
    
    if (euro_2 = '1' and euro_1='0') then
        next_state <= c;
    end if;

    if (euro_1 ='0' and euro_2='0') then 
        next_state <= a;
    end if;
    
    if (euro_2 = '1' and euro_1='1') then
        next_state <= a;
    end if;

    when b =>   -- descrizione degli stati successivi di b
    if (euro_1 ='1' and euro_2='0') then 
        next_state <= c;
    end if;
    if (euro_2 = '0' and euro_1='0') then
        next_state <= b;
    end if;
    if (euro_2 = '1' and euro_1='1') then
        next_state <= b;
    end if;
    if (euro_2 = '1' and euro_1='0') then
        next_state <= b;
    end if;
       
    when c => -- descrizione degli stati successivi di c
    next_state <= a;

    
    when others => -- per sicurezza, per qualunque altro stato, si va in a
    next_state <= a;
    
end case;

else next_state <= a; -- se il rst=1 la macchina va in a
end if;
end process;

-- In questo processo assegno ad ogni stato una lettera sul display.
display: process (present_state)
begin
case (present_state) is 
    when a =>
    disp <= "1010";
    
    when b =>
    disp <= "1011";
    
    when c =>
    disp <= "1100";

    when others => 
    disp <= "0000";
end case;
end process;

-- La macchina  stati finiti è di tipo Moore, quindi l'output viene definito negli stati
output: process (present_state)
begin
case (present_state) is
    when c =>
        door<='1';
    when others =>
        door<='0';
end case;
end process;

end Behavioral;
