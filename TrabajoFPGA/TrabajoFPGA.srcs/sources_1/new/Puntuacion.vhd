----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:38:52
-- Design Name: 
-- Module Name: Puntuacion - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es la puntuacion del juego, guarda el numero de goles y el ganador
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Puntuacion is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        punto1: in std_logic;
        punto2: in std_logic;
        puntos1: out unsigned(3 downto 0);
        puntos2: out unsigned(3 downto 0)
    );
end Puntuacion;

architecture Behavioral of Puntuacion is --Lo unico que va a hacer es detectar el punto en el intervalo del clk y sumar un punto.

    signal contador1: unsigned(3 downto 0) := "0000";
    signal contador2: unsigned(3 downto 0) := "0000";
begin

    process(clk25)
    begin
        if rising_edge(clk25) then 
            if reset = '1' then
                contador1 <= "0000";
                contador2 <= "0000";

            elsif punto1 = '1' then
                if contador1 = 9 then --Lo añado para evitar problemas con los numeros en pantalla, nunca va a llegar por la maquina de estados que no permitira tantos goles
                    contador1 <= "0000";
                else
                contador1 <= contador1 + 1;
                end if; 

            elsif punto2 = '1' then
             if contador2 = 9 then 
                    contador2 <= "0000";
                else
                contador2 <= contador2 + 1;
             end if; 
            end if;
          end if;
    end process;

    puntos1 <= contador1;
    puntos2 <= contador2;

end Behavioral;