----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:37:31
-- Design Name: 
-- Module Name: PS2Transductor - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
--  Es el encargado de procesar las teclas que se pulsan en el teclado fisica y le mandara la info a TecladoTraductor
-- Dependencies: 
-- Recibe info por USB
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PS2Transductor is
    port (
        clk: in std_logic;
        reset: in std_logic;
        relojPS2: in std_logic;
        datosPS2: in std_logic;
        codigo: out std_logic_vector(7 downto 0);
        datovalido: out std_logic;
        error: out std_logic
    );
end PS2Transductor;

architecture Behavioral of PS2Transductor is

    signal reloj_anterior: std_logic := '1';
    signal reloj_sync: std_logic_vector(1 downto 0) := "11";
    signal datos_sync: std_logic_vector(1 downto 0) := "11";
    signal registro: std_logic_vector(10 downto 0) := (others => '1');
    signal contador: integer range 0 to 10 := 0;

begin

    process(clk)
    begin
        if rising_edge(clk) then

            reloj_sync(1) <= reloj_sync(0); 
            reloj_sync(0) <= relojPS2;
            datos_sync(1) <= datos_sync(0); --Sirve para sincronizar las señales por las diferencias entre los relojes del teclado y el FPGA
            datos_sync(0) <= datosPS2;

            reloj_anterior <= reloj_sync(1);

        end if;
    end process;

    process(clk)
    begin
        if rising_edge(clk) then

            datovalido <= '0';
            error <= '0';

            if reset = '1' then
                contador <= 0;
                registro <= (others => '1');
                codigo <= (others => '0');

            elsif reloj_anterior = '1' and reloj_sync(1) = '0' then --Guardar los datos

                registro(contador) <= datos_sync(1);
                if contador = 10 then
                    contador <= 0;
                    
                    if registro(0) = '0' and datos_sync(1) = '1' then

                        codigo <= registro(8 downto 1); --Nos quedamos con los datos que queremos
                        datovalido <= '1';

                    else
                        error <= '1';

                    end if;

                else
                    contador <= contador + 1;

                end if;

            end if;
        end if;
    end process;
end Behavioral;
