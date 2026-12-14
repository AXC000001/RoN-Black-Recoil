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
        -- Empujón parecido al de una escopeta, algo menos seco por el peso del arma
        lanzagranadas = { minimo = 1.40, apuntar = 2.40, cadera = 4.20, calor = 0.30, calorCad = 0.40,
                          enfria = 0.25, referencia = 2.0, potencia = { 1.00, 1.00 } },
        noLetal  = { minimo = 0.40, apuntar = 1.20, cadera = 2.50, calor = 0.12, calorCad = 0.20,
                     enfria = 0.40, referencia = 2.0, potencia = { 0.80, 1.20 } },
    },

    -- Armas que no siguen la categoría que les da el juego (parte de su nombre)
    porNombre = { Python = "magnum", LARGrizzly = "magnum",
                  VKS = "noLetal",         -- VPL-25, de bolas de pimienta
                  M32 = "lanzagranadas" },  -- M32A1 y M320
    -- Potencia fija para armas cuyo retroceso original no refleja su calibre
    -- (1.27 = como la G3A4, la GA51 y la MK17). El .357 y la MK V (.50 AE) patean como
    -- magnums: con lo que calcula el juego quedaban por debajo de su calibre.
    potenciaPorNombre = { RTWC = 1.27, Python = 1.45, LARGrizzly = 1.45 },
    -- Fuerza fija del ladeo y del pulso de zoom al apuntar, sin tocar el culatazo. Las
    -- pistolas van por calibre: la 9 mm es la base (1.00) y el resto en proporción.
    -- Un nombre de arma manda sobre su categoría.
    efectosPorCategoria = { pistola = 1.00 },  -- 9 mm: G19, G18, M92, P229, P250, P99, PFC9, FN509, USP, S2011
    efectosPorNombre = {
        FiveSeven = 0.80,                       -- 5.7x28: cartucho ligero
        M1911 = 1.20, Kimber1911 = 1.20,        -- .45 ACP
        M2011 = 1.20, M45A1 = 1.20,
        TCR = 1.25,                             -- 5.56 en pistola: mucho fogonazo
        Python = 1.55,                          -- .357 Magnum
        LARGrizzly = 1.55,                      -- .50 AE: MK V y MK V HC
    },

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
    -- apuntar. Solo quedan el ladeo de la vista y el pulso de zoom, que no la sacan del
    -- centro.
    -- Ladeo al apuntar, en grados, por categoría. Se multiplica por la potencia del arma
    -- (los rifles pesados ladean más) y crece con el calor. 0 = sin ladeo.
    ladeoApuntando = { pistola = 5.0, magnum = 6.5, subfusil = 2.5, fusil = 3.5,
                       escopeta = 7.0, lanzagranadas = 7.0, noLetal = 2.0 },
    -- Al apuntar, todas las sacudidas usan estos tiempos (segundos): cuánto dura el golpe
    -- (el ladeo va a un lado y vuelve en ese tiempo; en automático, lo que tarda el
    -- siguiente disparo) y cuánto tarda en volver la vista
    duracionSacudida = 0.2,
    salidaSacudida = 0.4,
    -- Pulso de zoom al apuntar, en grados de campo de visión, igual en todas las armas
    -- (algunas sacudidas del juego lo traen muy fuerte y otras nada)
    zoomApuntando = 1.5,
    -- Con el calor al máximo, ladeo y zoom crecen esta parte (0.3 = un 30% más)
    sacudidaPorCalor = 0.3,
    -- En automático apuntando, fuerza de la sacudida extra que se lanza en cada disparo
    -- (el juego solo la da completa al soltar el gatillo). 0 = como el juego.
    sacudidaRafaga = 0.8,
    -- Y el zoom por categoría: las armas que patean más se sienten más pesadas
    zoomApuntandoCategoria = { pistola = 1.25, magnum = 1.40, escopeta = 1.25, lanzagranadas = 1.30 },
    -- Animación de disparo de los brazos al apuntar, que levanta el cañón. Por categoría,
    -- segundos que tarda en entrar: 0 = se ve entera (arma viva), 0.2 = se ve una parte,
    -- 5 = casi nada (arma rígida). Las categorías que no estén aquí no se tocan. También
    -- vale una parte del nombre del arma, que manda sobre su categoría.
    animacionQuieta = { pistola = 0.12, magnum = 0.15, noLetal = 5.0,
                        Python = 0.0 },  -- .357: entera, su animación es más corta que la de la MK V

    -- Anula el retroceso original del juego
    quitarVanilla = true,
}
