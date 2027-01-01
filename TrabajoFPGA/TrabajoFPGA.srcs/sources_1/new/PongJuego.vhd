----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:32:20
-- Design Name: 
-- Module Name: PongJuego - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es la maquina de estados que ejecuta el juego, la pausa etc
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

entity PongJuego is
port (
     clk: in std_logic;
     reset: in std_logic;
     tecla_inicio: in std_logic;
     tecla_pausa: in std_logic;
     tecla_reset: in std_logic;
     puntos1: in unsigned(3 downto 0);
     puntos2: in unsigned(3 downto 0);
     jugar: out std_logic;
     frenetico: out std_logic;
     reiniciar: out std_logic;
     fin: out std_logic
    );
end PongJuego;

architecture Behavioral of PongJuego is

type ESTADOS is (INI, NORM, FREN, PAU, F); --INICIAL, NORMAL... es que coincide con las salidas y dan problema

    signal estado: ESTADOS := INI;
    signal pausa: std_logic :='0'; --Sirve como detector para no hacer doble process y rising edge todo le rato

begin

    process(clk)
    begin
        if rising_edge(clk) then
            pausa <= tecla_pausa;
        if reset = '1' or tecla_reset = '1' then --RESET general o reinicio
         estado <= INI;
         pausa<= '0';

         else
              case estado is --MAquina de estados
         when INI=> if tecla_inicio ='1' then
                        estado <= NORM;
                        end if;

         when NORM=> if puntos1 = 9 or puntos2 = 9 then
                      estado <= F;
                      elsif tecla_pausa = '1' and pausa= '0' then
                      estado <= PAU;
                      elsif puntos1 >= 6 or puntos2 >= 6 then
                      estado <= FREN;
                      end if;

          when FREN=> if puntos1 = 9 or puntos2 = 9 then
                      estado <= F;
                      elsif tecla_pausa = '1' and pausa= '0' then
                      estado <= PAU;
                      end if;

          when PAU=> if tecla_pausa ='1' and pausa='0' then
                        if puntos1 =9 or puntos2 = 9 then
                        estado <= F;
                        elsif puntos1 >= 6 or puntos2 >= 6 then
                        estado <= FREN;
                        else estado <= NORM;

                        end if;
                        end if;

           when F => null;

           end case;

        end if;
        end if;
    end process;

    jugar <= '1' when estado = NORM or estado = FREN else '0'; --Para las salidas y el movimiento de las demas clases
    frenetico <= '1' when estado = FREN else '0';
    fin <= '1' when estado = F else '0';
    reiniciar <= reset or tecla_reset;  --Para los resets del resto de clases
end Behavioral;