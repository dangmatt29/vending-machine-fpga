Library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top is
    Port ( euro_1 : in STD_LOGIC;
           euro_2 : in STD_LOGIC;
           rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           door : out STD_LOGIC;
           seg : out STD_LOGIC_VECTOR (0 to 6);
           an : out STD_LOGIC_VECTOR (3 downto 0));
end top;

architecture struct of top is
-- definisco i segnali ausiliari per effettuare le connessioni interne
signal clk_1Hz: std_logic;
signal an_in: std_logic_vector (3 downto 0):="1110"; -- inizializzo il display accendendo solo un digit
signal disp: std_logic_vector (3 downto 0);

--  Definisco il componente della finite state machine
component fsm2 is
    Port ( euro_1 : in STD_LOGIC;
           euro_2 : in STD_LOGIC;
           rst : in STD_LOGIC;
           clk : in STD_LOGIC;
           door : out STD_LOGIC;
           disp : out STD_LOGIC_VECTOR (3 downto 0));
end component fsm2;

--  Definisco il componente di un Clock divider da un Hertz
component clk_div is
    Port ( clk : in STD_LOGIC;
           clk_1Hz : out STD_LOGIC);        
end component clk_div;

--  Definisco il decoder per il display a 7 segmenti
component dec_7seg is
    Port ( x : in STD_LOGIC_VECTOR (3 downto 0);
           an_in : in STD_LOGIC_VECTOR (3 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0);
           seg : out STD_LOGIC_VECTOR (0 to 6));
end component dec_7seg;

-- Effettuo le connessioni della top view facendo attenzione all'ordine delle variabili
begin

fsm: fsm2 port map( euro_1, euro_2, rst, clk_1Hz, door, disp );
div: clk_div port map( clk, clk_1Hz );
dec: dec_7seg port map( disp, an_in, an, seg);

end struct;
