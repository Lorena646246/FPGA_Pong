----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:36:46
-- Design Name: 
-- Module Name: TecladoTraductor - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es el que recibe los valores de PS2Transductor y envia la señal traducida al resto de modulos (subir, bajar)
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

entity TecladoTraductor is
    port (
        clk: in std_logic;
        reset: in std_logic;
        codigo: in std_logic_vector(7 downto 0);
        datovalido: in std_logic;
        subir1: out std_logic;
        bajar1: out std_logic;
        subir2: out std_logic;
        bajar2: out std_logic;
        tecla_inicio: out std_logic;
        tecla_pausa: out std_logic;
        tecla_reset: out std_logic
    );
end TecladoTraductor;

architecture Behavioral of TecladoTraductor is

    signal soltada: std_logic := '0'; --Interna que nos va a decir si hay una tecla que se ha soltado

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                subir1 <='0';
                bajar1 <='0';
                subir2 <= '0';
                bajar2 <= '0';
                soltada <='0';
                tecla_inicio <= '0';
                tecla_pausa <= '0';
                tecla_reset <='0'; 

            elsif datovalido = '1' then

                if codigo = "11110000" then --Implica que una tecla se ha soltado, la que sigue pulsada en el siguiente ciclo saltara como pulsada y la que ya no este no. El ciclo es tan rapido que no se deberia de notar
                    soltada <= '1';

                else
          
                    if codigo = "00011101" then --Tecla W
                        subir1 <= not soltada;  
                    elsif codigo = "00011011" then
                        bajar1 <= not soltada;  --S     Jugador 1
                    elsif codigo = "01000100" then   --O
                        subir2 <= not soltada;  
                    elsif codigo = "01001011" then   --L     Jugador 2
                        bajar2 <= not soltada;  
                    elsif codigo = "01011010" then --Enter
                        tecla_inicio <= not soltada;
                    elsif codigo = "00101001" then --Espacio
                        tecla_pausa <= not soltada; 
                    elsif codigo = "00101101" then --R
                        tecla_reset <= not soltada;
                    end if;
                    soltada <= '0';
                end if;
            end if;
        end if;
    end process;

end Behavioral;