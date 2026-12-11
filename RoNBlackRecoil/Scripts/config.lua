-- RoN Black Recoil: valores para ajustar. Los ángulos están en grados.
--
--   minimo     radio del primer disparo (apuntando o desde la cadera)
--   apuntar    tope apuntando (patrón rojo)
--   cadera     tope desde la cadera (patrón naranja)
--   calor      lo que sube el "calor" (0 a 1) con cada disparo apuntando
--   calorCad   lo mismo desde la cadera
--   enfria     calor que se pierde por segundo
--   referencia subida original "normal" en la categoría, para medir la potencia
--   potencia   límites del multiplicador por potencia {menos potente, más potente}
return {
    -- Tecla para activar o desactivar el mod en partida. Si choca con otro mod, cámbiala:
    -- "F7", "F10", "NUM_ZERO", "CTRL+F7", "SHIFT+ALT+K"... Reinicia el juego al cambiarla.
    -- (Al actualizar el mod este archivo se reemplaza.)
    tecla = "F7",

    -- Los accesorios del arma cambian el culatazo según sus propios valores del juego.
    accesorios = true,
    limiteAccesorios = { 0.75, 1.30 }, -- lo máximo que pueden reducir o aumentar

    -- Postura: multiplica el culatazo. 1.0 = sin efecto.
    postura = true,
    agachado = 0.80,        -- agachado
    enMovimiento = 1.30,    -- caminando o corriendo
    velocidadPlena = 250.0, -- velocidad (cm/s) con la que el movimiento pesa por completo

    -- true = escribe en UE4SS.log la postura de cada disparo, para ajustar valores
    depurar = false,

    categorias = {
        pistola  = { minimo = 0.90, apuntar = 2.35, cadera = 3.80, calor = 0.24, calorCad = 0.34,
                     enfria = 0.42, referencia = 2.0, potencia = { 0.95, 1.22 } },
        -- Revólver y pistolas enormes. El juego ya les sacude mucho la cámara.
        magnum   = { minimo = 1.40, apuntar = 2.60, cadera = 4.00, calor = 0.30, calorCad = 0.40,
                     enfria = 0.30, referencia = 6.0, potencia = { 0.90, 1.15 } },
        subfusil = { minimo = 0.65, apuntar = 2.05, cadera = 4.10, calor = 0.12, calorCad = 0.24,
                     enfria = 0.37, referencia = 1.1, potencia = { 0.98, 1.10 } },
        fusil    = { minimo = 0.60, apuntar = 2.00, cadera = 4.50, calor = 0.12, calorCad = 0.25,
                     enfria = 0.35, referencia = 2.0, potencia = { 1.00, 1.40 } },
        -- Lentas: golpe fuerte desde la primera y se enfrían despacio
        escopeta = { minimo = 1.60, apuntar = 2.80, cadera = 4.50, calor = 0.30, calorCad = 0.40,
                     enfria = 0.20, referencia = 5.0, potencia = { 0.85, 1.20 } },
        noLetal  = { minimo = 0.40, apuntar = 1.20, cadera = 2.50, calor = 0.12, calorCad = 0.20,
                     enfria = 0.40, referencia = 2.0, potencia = { 0.80, 1.20 } },
    },

    -- Armas que no siguen la categoría que les da el juego (parte de su nombre)
    porNombre = { Python = "magnum", LARGrizzly = "magnum" },

    -- Cadencia: si entre dos disparos pasa menos que esto (en segundos), cada bala
    -- calienta menos, para que las armas muy rápidas no lleguen al tope al instante.
    intervaloNormal = 0.085,
    calorMinimoPorCadencia = 0.60,

    -- Sacudida de cámara propia del juego, suavizada en las más bruscas.
    -- 1.0 = original, 0.5 = la mitad. Las que no aparecen no se tocan.
    sacudida = {
        C_Generic_Fire_Grizzly    = 0.40, -- LAR Grizzly (unos 5.4 grados en el original)
        C_Generic_Fire_M14        = 0.60, -- Python y M14 (unos 3.5)
        C_Generic_Fire_Shaky_590M = 0.85, -- Mossberg 590M (unos 2.3)
    },

    -- Movimiento de la cámara (más alto = más brusco)
    velocidadGolpe   = 35.0,
    velocidadRetorno = 9.0,

    -- Inclinación que el modelo del arma recibe por bala al apuntar.
    -- 0 = ninguna (la mira no trepa), 1 = original.
    inclinacionApuntando = 0.0,

    -- true = al apuntar el modelo del arma no se mueve al disparar (la mira queda en el
    -- centro y la dificultad la ponen los culatazos). false = empujón original del juego.
    modeloQuietoApuntando = true,
    -- Con lo anterior en true, la sacudida de cámara del juego tampoco mueve la mira al
    -- apuntar. Esto es cuánto se conserva de su inclinación lateral (0 a 1).
    inclinacionSacudidaApuntando = 0.4,

    -- Anula el retroceso original del juego
    quitarVanilla = true,
}
