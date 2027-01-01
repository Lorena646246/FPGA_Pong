----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:39:13
-- Design Name: 
-- Module Name: Raqueta - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Es la raqueta, se movera por el teclado y ella misma se encargara no salirse de la pantalla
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

entity Raqueta is
    port (
        clk25: in std_logic;
        reset: in std_logic;
        frame: in std_logic;
        subir: in std_logic;
        bajar: in std_logic;
        posicion_y: out unsigned(9 downto 0);
        jugar: in std_logic
    );
end Raqueta;

architecture Behavioral of Raqueta is

  signal posicion : unsigned(9 downto 0) := "0011001101";--Valor inicial de raqueta, para que aparezca en el centro 480-70 / 2 = 205 bits

begin

    process(clk25) --Uso el reloj de 25 y frame para que se mueva en cada fotograma
    begin
        if rising_edge(clk25) then

            if reset = '1' then
                posicion <= "0011001101"; --205

            elsif frame = '1' and jugar = '1' then
                if subir = '1' and bajar = '0' then
                    if posicion >= 4 then --4 es la velocidad de subida o baja, bits por frame
                        posicion <= posicion - 4;
                    else
                        posicion <= (others => '0'); --La raqueta tiene su posicion en 0 y el otro extrmo en 70
                    end if;
                    
                elsif bajar = '1' and subir = '0' then
                    if posicion <= 406 then
                        posicion <= posicion + 4;
                    else
                        posicion <= "0110011010"; --Es el valor 410, 480 - 70 largo
                    end if;

                end if;
            end if;
        end if;
    end process;

    posicion_y <= posicion;

end Behavioral;