----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:44:15
-- Design Name: 
-- Module Name: Pelota - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es la pelota del juego, se movera y se encargara de sus propios rebotes con las paredes y las raquetas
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

entity Pelota is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        frame: in std_logic;
        raqueta1_y: in unsigned(9 downto 0);
        raqueta2_y: in unsigned(9 downto 0);
        pelota_x: out unsigned(9 downto 0); --Son los de la esquina superior izq, como con el resto de raquetas, pantalla, numeros etc
        pelota_y: out unsigned(9 downto 0);
        punto1: out std_logic;
        punto2: out std_logic;
        jugar: in std_logic;
        frenetico: in std_logic
    );
end Pelota;

architecture Behavioral of Pelota is

    signal pos_x: unsigned(9 downto 0) := "0100111011"; --Posicion 315 inicial, suponemos pelota es 10x10 bits
    signal pos_y: unsigned(9 downto 0) := "0011101011"; --Posicion 235
    signal direccion_x: std_logic := '1'; --Movimiento inicial, hacia abajo y hacia la derecha
    signal direccion_y: std_logic := '1';
    signal velocidad: unsigned(2 downto 0); --Para los modos

begin
    velocidad <= "110" when frenetico = '1'else "011"; --Ajustar la velocidad al modo
    process(clk25)
    begin
        if rising_edge(clk25) then
            punto1 <= '0';
            punto2 <= '0';
            if reset = '1' then
                pos_x <= "0100111011";
                pos_y <= "0011101011";
                direccion_x <= '1';
                direccion_y <= '1';

          elsif frame = '1' and jugar = '1' then --Coordinar con los frames de dibujado
                if direccion_x = '1' then --Direcciones que lleva y velocidad
                    pos_x <= pos_x + velocidad;
                else
                    pos_x <= pos_x - velocidad;
                end if;
--Movimientos horizontal y vertical respectivamente, 3 bits por frame
                if direccion_y = '1' then
                    pos_y <= pos_y + velocidad;
                else
                    pos_y <= pos_y - velocidad;
                end if;

--Rebotes, 0 para el inferior y 470 superior porque son los 10 de largo que mide la pelota
                if pos_y <= 0 then
                    direccion_y <= '1';
                end if;
                if pos_y >= 470 then
                    direccion_y <= '0';
                end if;

--Interacciones con las raquetas, como estan fijas en x solo compara en y
--Para la izq la pelota tiene que venir desde la derecha y chocar justo, para la izq lo contrario
                if direccion_x = '0' and pos_x <= 30 and pos_x >= 20 and pos_y + 10 > raqueta1_y and pos_y < raqueta1_y + 70 then
                 direccion_x <= '1'; --Cambio el sentido de la pelota
                end if;

                if direccion_x = '1' and pos_x + 10 >= 610 and pos_x <= 620 and pos_y + 10 > raqueta2_y and pos_y < raqueta2_y + 70 then
                direccion_x <= '0'; 
                end if;

 --Para los puntos, cuando chocan con la pared suma el punto y devuelve a la pelota a su punto incial con su direccion contraria al que ha metido el gol 
                if pos_x <= 0 and direccion_x = '0' then --Gol de 2
                    punto2 <= '1';
                    pos_x <= "0100111011"; --Ajustar pelota en el centro y la direccion
                    pos_y <= "0011101011";
                    direccion_x <= '0';


                elsif pos_x >= 630 and direccion_x = '1' then 
                    punto1 <= '1';
                    pos_x <= "0100111011";
                    pos_y <= "0011101011";
                    direccion_x <= '1';

                end if;
                end if;
          end if;
    end process;

    pelota_x <= pos_x;
    pelota_y <= pos_y;

end Behavioral;
