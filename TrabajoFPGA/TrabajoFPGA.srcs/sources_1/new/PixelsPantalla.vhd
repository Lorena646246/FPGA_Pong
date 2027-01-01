----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.12.2026 21:38:28
-- Design Name: 
-- Module Name: PixelsPantalla - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- Decidir el color que tomara cada pixel de la pantalla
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

entity PixelsPantalla is
    port (
        x: in unsigned(9 downto 0);
        y: in unsigned(9 downto 0);
        margen: in std_logic; --Son los valores que le va a dar el traductor
        raqueta1_y: in unsigned(9 downto 0);
        raqueta2_y: in unsigned(9 downto 0); --Solo hay y por que la x nunca cambia, se desplazan en vertical
        pelota_x: in unsigned(9 downto 0);
        pelota_y: in unsigned(9 downto 0); --unisged porque si no despues no se puede operar con ellos
        puntos1: in unsigned(3 downto 0);
        puntos2: in unsigned(3 downto 0);
        fin_juego: in std_logic;
        rojo: out std_logic_vector(3 downto 0); --Son los  bits por color que ponia en las especificaciones de la plcaa
        verde: out std_logic_vector(3 downto 0);
        azul: out std_logic_vector(3 downto 0)
    );
end PixelsPantalla;

architecture Behavioral of PixelsPantalla is

function estadentro(posx, posy, px, py, ancho, alto : integer) return boolean is --los pos son las posiciones de los bits, los demas son para medir si esta en el intervalo que deberia o no
    begin
    return posx >= px and posx < px + ancho and posy >= py and posy < py + alto; --El bit 0 es arriba izq y se aumenta segun se baja y se va hacia la dch
end function;

  function digito (value : unsigned(3 downto 0); posx, posy, px, py, ancho, alto : integer) return boolean is --Dibujar los numeros, es lo mas complejo por eso la funcion
    constant grosor : integer := 6;   --Grosor ajustable a futuro
    variable seg : std_logic_vector(6 downto 0);
    variable medio, lado : integer;
begin
    case to_integer(value) is
        when 0 => seg := "1111110";      -- pos 6 arriba, 5 arriba derecha
        when 1 => seg := "0110000"; --4 abajo derecha, 3 abajo 
        when 2 => seg := "1101101"; --2 es abajo izq, 1 arriba izq, 0 medio
        when 3 => seg := "1111001";
        when 4 => seg := "0110011";
        when 5 => seg := "1011011";
        when 6 => seg := "1011111";
        when 7 => seg := "1110000";
        when 8 => seg := "1111111";
        when 9 => seg := "1111011";
        when others => seg := "0000000";
    end case;

    medio := (alto - grosor) / 2;   --Linea del medio
    lado  := alto - medio;   --Lineas verticales

return (seg(6) = '1' and estadentro(posx, posy, px, py, ancho, grosor)) or
           (seg(5) = '1' and estadentro(posx, posy, px + ancho - grosor, py, grosor, lado)) or
           (seg(4) = '1' and estadentro(posx, posy, px + ancho - grosor, py + medio, grosor, lado)) or
           (seg(3) = '1' and estadentro(posx, posy, px, py + alto - grosor, ancho, grosor)) or
           (seg(2) = '1' and estadentro(posx, posy, px, py + medio, grosor, lado)) or
           (seg(1) = '1' and estadentro(posx, posy, px, py, grosor, lado)) or
           (seg(0) = '1' and estadentro(posx, posy, px, py + medio, ancho, grosor));
end function;

begin

    process(x, y, margen, raqueta1_y, raqueta2_y, pelota_x, pelota_y, puntos1, puntos2, fin_juego)

        variable posicionx : integer  ;
        variable posiciony : integer;
        variable blanco : boolean;

    begin

        posicionx := to_integer(x);
        posiciony := to_integer(y);
        blanco := false;

--Raquetas de los jugadores 1 y 2 respecticamente
   if estadentro(posicionx, posiciony, 20, to_integer(raqueta1_y), 10, 70) then blanco := true; --Esta hecho con elseif para que cuando llegue a su respectivo dibujado pare
        elsif estadentro(posicionx, posiciony, 610, to_integer(raqueta2_y), 10, 70) then blanco := true;

--Pelota
        elsif fin_juego = '0' and estadentro(posicionx, posiciony, to_integer(pelota_x), to_integer(pelota_y), 10, 10) then blanco := true;

--Linea que marca centro campo
        elsif posicionx >= 318 and posicionx < 322 and y(4) = '0' then blanco := true;

--Marcadores
elsif digito(puntos1, posicionx, posiciony, 260, 20, 30, 50) then blanco := true;
elsif digito(puntos2, posicionx, posiciony, 350, 20, 30, 50) then blanco := true;

   end if;

--Valores que va a devolver si se ha visto que esta dentro de los intervalos o no, bit a bit
 if margen = '1' and blanco = true then
      rojo <= "1111";
     verde <= "1111";
      azul <= "1111";
  else
     rojo <= "0000";
     verde <= "0000";
     azul <= "0000";
 end if;

    end process;

end Behavioral;
