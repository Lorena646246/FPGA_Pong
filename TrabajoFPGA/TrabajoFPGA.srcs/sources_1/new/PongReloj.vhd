----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:29:49
-- Design Name: 
-- Module Name: PongReloj - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es el reloj sobre el que van a depender el resto de componentes
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PongReloj is
port (
  clk: in std_logic;  
  resetcpu: in std_logic;  
  clk25: out std_logic
  );
end PongReloj;


architecture Behavioral of PongReloj is

signal cnt : unsigned(1 downto 0) := "00";
 
begin

process(clk)
    begin
        if rising_edge(clk) then

        if resetcpu = '0' then
                cnt <= "00";
        elsif cnt = 3 then
                cnt <= "00";
        else
                cnt <= cnt + 1;
        end if;
        end if;
end process;

clk25 <= '1' when cnt = 3 and resetcpu = '1' --Genera la señal de 25Mhz cada 4 ciclos del de 100 y si no se ha pulsado el reset de la CP
else '0';

end Behavioral;


