-- RoN Black Recoil. Requiere UE4SS. Licencia GPL-3.0.
-- Culatazos aleatorios alrededor del punto de mira, que crecen con el fuego seguido.
-- Una tecla (F7, configurable) activa o desactiva el mod en partida, para comparar.

local cfg = require("config")
local intensidad = require("nivel") -- multiplica todos los radios

local activo = true
local calor = 0.0
local objetivoP, objetivoY = 0.0, 0.0 -- hacia dónde empuja el último culatazo
local actualP, actualY = 0.0, 0.0     -- desvío ya aplicado a la cámara
local ultimoTiempo = os.clock()
local ultimoDisparo = 0.0
local jugador = nil
local ultimaBusqueda = nil
local originales = {} -- retroceso original de cada arma tocada
local mano = {}       -- lo ya preparado del arma en mano
local disparos = 0    -- disparos propios, para saber si hay sacudidas nuevas
local REPASO = 0.25   -- segundos entre repasos del arma en mano
-- Balas del arma en mano justo antes del disparo, para ignorar el clic en vacío
local armaVista, balasVistas = nil, 0

local function log(texto)
    print("[RoNBlackRecoil] " .. texto .. "\n")
end

local function valido(obj)
    return obj ~= nil and obj:IsValid()
end

local function jugadorLocal()
    if valido(jugador) and jugador:IsLocalPlayer() then return jugador end
    jugador = nil
    -- En menús no hay jugador: buscarlo en cada paso sería gastar por nada
    local ahora = os.clock()
    if ultimaBusqueda and ahora - ultimaBusqueda < 0.5 then return nil end
    ultimaBusqueda = ahora
    for _, p in ipairs(FindAllOf("PlayerCharacter") or {}) do
        if p:IsValid() and p:IsLocalPlayer() then
            jugador = p
            break
        end
    end
    return jugador
end

-- RecoilPattern: la subida disparo a disparo del juego
local function leerPatron(arma)
    local patron = {}
    arma.RecoilPattern:ForEach(function(i, elemento)
        local r = elemento:get()
        patron[i] = { r.Pitch, r.Yaw, r.Roll }
    end)
    return patron
end

local function escribirPatron(arma, patron)
    arma.RecoilPattern:ForEach(function(i, elemento)
        local r = elemento:get()
        local v = patron and patron[i]
        r.Pitch, r.Yaw, r.Roll = v and v[1] or 0.0, v and v[2] or 0.0, v and v[3] or 0.0
    end)
end

-- Categoría según EWeaponType del juego. Las desconocidas se tratan como fusil.
local TIPOS = { [1] = "fusil", [2] = "subfusil", [3] = "escopeta",
                [4] = "pistola", [5] = "noLetal", [6] = "noLetal" }
local perfiles = {} -- valores ya calculados de cada arma

-- Hay que llamarla antes de anular el patrón: de él sale la potencia.
local function perfilDe(arma)
    local clave = arma:GetFullName()
    if perfiles[clave] then return perfiles[clave] end

    local nombre = TIPOS[arma.WeaponType] or "fusil"
    local clase = clave:match("^%S+") or clave
    for parte, categoria in pairs(cfg.porNombre) do
        if clase:find(parte, 1, true) then nombre = categoria end
    end
    local base = cfg.categorias[nombre]
    local suma, n = 0.0, 0
    for _, v in pairs(leerPatron(arma)) do
        suma, n = suma + math.abs(v[1]), n + 1
    end
    local factor = 1.0
    if suma > 0 then
        factor = math.sqrt(suma / n / base.referencia)
        factor = math.max(base.potencia[1], math.min(base.potencia[2], factor))
    end
    -- Armas cuyo retroceso original no refleja su calibre
    for parte, valor in pairs(cfg.potenciaPorNombre) do
        if clase:find(parte, 1, true) then factor = valor end
    end

    -- Fuerza del ladeo y del pulso de zoom: la potencia, salvo que se fije aparte (por
    -- categoría, y un nombre de arma manda sobre su categoría)
    local efectos = (cfg.efectosPorCategoria or {})[nombre] or factor
    for parte, valor in pairs(cfg.efectosPorNombre or {}) do
        if clase:find(parte, 1, true) then efectos = valor end
    end

    local escala = factor * intensidad
    local perfil = {
        categoria = nombre, potencia = factor, efectos = efectos, clase = clase,
        minimo = base.minimo * escala, apuntar = base.apuntar * escala, cadera = base.cadera * escala,
        calor = base.calor, calorCad = base.calorCad, enfria = base.enfria,
    }
    perfiles[clave] = perfil
    log(string.format("perfil: %s | %s | potencia x%.2f | primero %.2f | tope %.2f apuntando, %.2f cadera",
        clase, nombre, factor, perfil.minimo, perfil.apuntar, perfil.cadera))
    return perfil
end

local function anularVanilla(arma, repasar)
    if not cfg.quitarVanilla or not valido(arma) then return end
    local clave = arma:GetFullName()
    -- En otra misión puede haber un arma nueva con el mismo nombre que una ya borrada
    local nueva = not originales[clave] or not valido(originales[clave].arma)
    if nueva then
        originales[clave] = {
            arma = arma,
            pitch = arma.RecoilMultiplierPitch,
            yaw = arma.RecoilMultiplierYaw,
            primero = arma.FirstShotRecoil,
            patron = leerPatron(arma),
            ladoArma = arma.RecoilPositionBuildup.X,
            fondoArma = arma.RecoilPositionBuildup.Y,
            alturaArma = arma.RecoilPositionBuildup.Z,
            empuje = arma.RecoilFireADSModifier,
            empujeAngulo = arma.RecoilAngleADSModifier,
            empujeAcumulado = arma.RecoilBuildupADSModifier,
            calculaModelo = arma.bCalculateProcRecoil,
            giroPitch = arma.RecoilRotationBuildup.Pitch,
            giroYaw = arma.RecoilRotationBuildup.Yaw,
            giroRoll = arma.RecoilRotationBuildup.Roll,
            angulo = arma.RecoilAngleStrength,
        }
    end
    arma.RecoilMultiplierPitch = 0.0
    arma.RecoilMultiplierYaw = 0.0
    arma.FirstShotRecoil = 0.0
    -- El arma en pantalla (y su mira) no debe irse desplazando con el fuego seguido:
    -- ni subir (Z), ni acercarse a la cara (Y), ni irse de lado (X)
    arma.RecoilPositionBuildup.X = 0.0
    arma.RecoilPositionBuildup.Y = 0.0
    arma.RecoilPositionBuildup.Z = 0.0
    -- Multiplicadores que el juego usa solo al apuntar: sin movimiento del modelo
    if cfg.modeloQuietoApuntando then
        arma.RecoilFireADSModifier = 0.0
        arma.RecoilAngleADSModifier = 0.0
        arma.RecoilBuildupADSModifier = 0.0
    end
    -- Tampoco girarlo. En el espacio del modelo, Roll es lo que levanta el cañón.
    arma.RecoilRotationBuildup.Pitch = 0.0
    arma.RecoilRotationBuildup.Yaw = 0.0
    arma.RecoilRotationBuildup.Roll = 0.0
    if nueva or repasar then escribirPatron(arma, nil) end
    return originales[clave]
end

-- El golpe de inclinación de cada bala se acumula en automático y levanta la mira
-- del arma. Se quita solo al apuntar; desde la cadera queda el original.
local function ajustarAngulo(arma, o, apuntando)
    if o then arma.RecoilAngleStrength = apuntando and o.angulo * cfg.inclinacionApuntando or o.angulo end
end

-- Al apuntar, el modelo del arma no se mueve: la mira se queda en el centro y toda
-- la dificultad la ponen los culatazos de cámara. Desde la cadera queda el original.
local function aquietarModelo(arma, o, apuntando)
    if o and cfg.modeloQuietoApuntando then
        arma.bCalculateProcRecoil = not apuntando and o.calculaModelo
    end
end

-- Lo que ya estuviera desplazado vuelve a su sitio. Se hace en cada paso al apuntar.
local function vaciarModelo(arma)
    local v = arma.ProcRecoil_Trans
    v.X, v.Y, v.Z = 0.0, 0.0, 0.0
    v = arma.ProcRecoil_Trans_Buildup
    v.X, v.Y, v.Z = 0.0, 0.0, 0.0
    local r = arma.ProcRecoil_Rot
    r.Pitch, r.Yaw, r.Roll = 0.0, 0.0, 0.0
    r = arma.ProcRecoil_Rot_Buildup
    r.Pitch, r.Yaw, r.Roll = 0.0, 0.0, 0.0
end

local function restaurarVanilla()
    for _, o in pairs(originales) do
        if valido(o.arma) then
            o.arma.RecoilMultiplierPitch = o.pitch
            o.arma.RecoilMultiplierYaw = o.yaw
            o.arma.FirstShotRecoil = o.primero
            o.arma.RecoilPositionBuildup.X = o.ladoArma
            o.arma.RecoilPositionBuildup.Y = o.fondoArma
            o.arma.RecoilPositionBuildup.Z = o.alturaArma
            o.arma.RecoilFireADSModifier = o.empuje
            o.arma.RecoilAngleADSModifier = o.empujeAngulo
            o.arma.RecoilBuildupADSModifier = o.empujeAcumulado
            o.arma.bCalculateProcRecoil = o.calculaModelo
            o.arma.RecoilRotationBuildup.Pitch = o.giroPitch
            o.arma.RecoilRotationBuildup.Yaw = o.giroYaw
            o.arma.RecoilRotationBuildup.Roll = o.giroRoll
            o.arma.RecoilAngleStrength = o.angulo
            escribirPatron(o.arma, o.patron)
        end
    end
    originales = {}
end

-- En pistolas y armas no letales, el cañón lo levanta la propia animación de disparo de
-- los brazos. No se puede quitar, pero apuntando se le puede dar una entrada más lenta:
-- cuanto más tarda en entrar, menos se ve. La corredera y los casquillos tienen su animación aparte.
local montajes = {} -- entrada original de cada animación frenada
local DATOS = { "LoadedAnimationData", "LoadedDefaultAnimationData", "LoadedGripAnimationData",
                "LoadedShieldRaisedAnimationData", "LoadedShieldLoweredAnimationData" }
local LISTAS = { "FireSingleSights", "Crouch_FireSingleSights" }
local SUELTAS = { "FireSingleSightsLast", "FireLoopSights", "FireLoopSightsEnd",
                  "Crouch_FireSingleSightsLast", "Crouch_FireLoopSights", "Crouch_FireLoopSightsEnd" }
local DIRECTAS = { "Grip_VFG_Body_FP_Fire_Aim", "Grip_VFG_Body_FP_Fire_Aim_Last",
                   "Grip_AFG_Body_FP_Fire_Aim", "Grip_AFG_Body_FP_Fire_Aim_Last" }

local function frenar(montaje, segundos)
    if not valido(montaje) then return end
    local clave = montaje:GetFullName()
    if not montajes[clave] then
        montajes[clave] = { montaje = montaje, entrada = montaje.BlendIn.BlendTime }
    end
    montaje.BlendIn.BlendTime = segundos
end

local function restaurarMontajes()
    for _, m in pairs(montajes) do
        if valido(m.montaje) then m.montaje.BlendIn.BlendTime = m.entrada end
    end
    montajes = {}
end

local function aquietarAnimacion(arma, perfil, apuntando)
    local segundos = cfg.animacionQuieta[perfil.categoria]
    -- Un nombre de arma manda sobre su categoría
    for parte, valor in pairs(cfg.animacionQuieta) do
        if not cfg.categorias[parte] and perfil.clase and perfil.clase:find(parte, 1, true) then
            segundos = valor
        end
    end
    if not (apuntando and cfg.modeloQuietoApuntando and segundos) then
        restaurarMontajes()
        return
    end
    for _, nombre in ipairs(DATOS) do
        local datos = arma[nombre]
        if valido(datos) then
            for _, campo in ipairs(LISTAS) do
                datos[campo]:ForEach(function(_, elemento) frenar(elemento:get().Body_FP, segundos) end)
            end
            for _, campo in ipairs(SUELTAS) do frenar(datos[campo].Body_FP, segundos) end
            for _, campo in ipairs(DIRECTAS) do frenar(datos[campo], segundos) end
        end
    end
end

-- Sacudida de cámara del juego: se escala la plantilla de cada tipo y las ya creadas.
-- Al disparar seguido deja la vista inclinada y la mira del arma fuera del centro, así
-- que apuntando se quita lo que la desplaza. Desde la cadera queda la normal.
local sacudidas = {} -- valores originales de cada tipo tocado
-- Lado del próximo ladeo: alterna en cada disparo, para que la vista se meza y no se
-- quede inclinada hacia un lado en las ráfagas
local ladoLadeo = 1
-- Cada disparo ladea una sola vez: medio ciclo, de ida al lado y vuelta al centro, que
-- dura lo mismo que la sacudida. Con ciclos completos, dos disparos seguidos con lados
-- contrarios se anulan o se suman según la cadencia, y la vista queda cargada a un lado.
-- Medio ciclo se ve menos que uno completo: PULSO lo compensa.
local PULSO = 1.5

local function amplitudes(s)
    return { s.RotOscillation.Pitch, s.RotOscillation.Yaw, s.RotOscillation.Roll,
             s.LocOscillation.X, s.LocOscillation.Y, s.LocOscillation.Z, s.FOVOscillation }
end

-- Ladeo y zoom: las sacudidas que no los traen tienen frecuencia 0, y con frecuencia 0
-- la amplitud no hace nada. Apuntando, el zoom de todas va a esta.
local function oscilantes(s) return { s.RotOscillation.Roll, s.FOVOscillation } end
local FRECUENCIA_ZOOM = 30.0

-- mueve: cabeceo, giro y desplazamiento; inclina: Roll; zoom: FOV (estos dos no
-- sacan la mira del centro). ladeo y zoomFijo: grados fijos de Roll y de FOV al
-- apuntar, iguales en todas las armas; nil para escalar los originales.
local function escalarSacudida(tipo, mueve, inclina, zoom, ladeo, zoomFijo)
    -- Buscar entre todos los objetos del juego cuesta, y solo aparecen sacudidas
    -- nuevas al disparar: sin disparos desde la última búsqueda vale la lista anterior.
    if tipo.buscadoEn ~= disparos then
        tipo.buscadoEn = disparos
        tipo.creadas = FindAllOf(tipo.nombre) or {}
    end
    local objetos = { tipo.plantilla }
    for _, s in ipairs(tipo.creadas) do objetos[#objetos + 1] = s end
    for _, s in ipairs(objetos) do
        if valido(s) then
            for i, a in ipairs(amplitudes(s)) do
                local valor = tipo.amplitud[i] * (i == 3 and inclina or i == 7 and zoom or mueve)
                if i == 3 and ladeo then
                    -- La plantilla lleva el lado del próximo disparo; las que ya corren, el suyo
                    local lado = s == tipo.plantilla and ladoLadeo or (a.Amplitude < 0 and -1 or 1)
                    valor = ladeo * lado
                end
                if i == 7 and zoomFijo then
                    valor = tipo.amplitud[7] < 0 and -zoomFijo or zoomFijo
                end
                a.Amplitude = valor
            end
            -- El ladeo va igual de lento en todas: muy rápido se ve como vibración
            local lista = oscilantes(s)
            local roll, fov = lista[1], lista[2]
            local pulso = tipo.pulso or cfg.duracionSacudida
            if tipo.frecuencia[1] then roll.Frequency = ladeo and 0.5 / pulso or tipo.frecuencia[1] end
            -- Apuntando, el ladeo arranca desde el centro (EOO_OffsetZero) y no de golpe
            if tipo.inicio ~= nil then roll.InitialOffset = ladeo and 1 or tipo.inicio end
            if tipo.frecuencia[2] then fov.Frequency = zoomFijo and FRECUENCIA_ZOOM or tipo.frecuencia[2] end
            -- Apuntando, todas con los mismos tiempos: hay sacudidas muy cortas que diluyen
            -- el ladeo, y otras con duración 0 que no oscilan nada
            local t = tipo.tiempos
            if ladeo then
                s.OscillationDuration = pulso
                s.OscillationBlendInTime = 0.0
                s.OscillationBlendOutTime = cfg.salidaSacudida * (pulso / cfg.duracionSacudida)
            elseif t.duracion then
                s.OscillationDuration, s.OscillationBlendInTime, s.OscillationBlendOutTime =
                    t.duracion, t.entrada, t.salida
            end
            s.AnimScale = tipo.animacion * mueve
        end
    end
end

-- Duración del próximo ladeo. En automático, lo que tarda el siguiente disparo: así
-- vuelve al centro justo cuando el siguiente ladea al otro lado.
local function pulsoLadeo(tipo, segundos)
    tipo.pulso = segundos
    local s = tipo.plantilla
    if not valido(s) then return end
    if tipo.frecuencia[1] then s.RotOscillation.Roll.Frequency = 0.5 / segundos end
    s.OscillationDuration = segundos
    s.OscillationBlendOutTime = cfg.salidaSacudida * (segundos / cfg.duracionSacudida)
end

local AUTOMATICO = { [1] = true, [3] = true } -- EFireMode: FM_Auto, FM_Continuous

-- intervalo: el del disparo que acaba de salir (nil fuera de un disparo)
local function suavizarSacudida(arma, apuntando, perfil, intervalo)
    local clase = arma.FireCameraShake
    if not valido(clase) then return end
    local nombre = clase:GetFName():ToString()
    local tipo = sacudidas[nombre]
    if not tipo or not valido(tipo.plantilla) then
        local plantilla = clase:GetCDO()
        tipo = { nombre = nombre, plantilla = plantilla, amplitud = {}, frecuencia = {},
                 animacion = plantilla.AnimScale, unica = plantilla.bSingleInstance,
                 tiempos = { duracion = plantilla.OscillationDuration,
                             entrada = plantilla.OscillationBlendInTime,
                             salida = plantilla.OscillationBlendOutTime } }
        for i, a in ipairs(amplitudes(plantilla)) do tipo.amplitud[i] = a.Amplitude end
        for j, o in ipairs(oscilantes(plantilla)) do tipo.frecuencia[j] = o.Frequency end
        tipo.inicio = plantilla.RotOscillation.Roll.InitialOffset
        sacudidas[nombre] = tipo
    end
    local quieta = apuntando and cfg.modeloQuietoApuntando or false
    -- Apuntando, la inclinación y el pulso de zoom crecen con el calor (en pasos de 0.1)
    local extra = quieta and 1.0 + cfg.sacudidaPorCalor * math.floor(calor * 10 + 0.5) / 10 or 1.0
    local ladeo, zoomExtra = nil, extra
    if quieta then
        -- Ladeo propio, igual de visible en todas: por categoría, potencia del arma y calor
        ladeo = (cfg.ladeoApuntando[perfil.categoria] or 0.0) * (perfil.efectos or 1.0) * extra * PULSO
        zoomExtra = extra * (cfg.zoomApuntandoCategoria[perfil.categoria] or 1.0) * (perfil.efectos or 1.0)
    end
    local estado = quieta and (ladeo .. "/" .. zoomExtra) or false
    if quieta then
        local segundos = cfg.duracionSacudida
        if intervalo and intervalo <= 0.25 and AUTOMATICO[arma.CurrentFireMode] then
            segundos = math.max(0.06, math.min(segundos, intervalo))
        end
        if segundos ~= tipo.pulso then pulsoLadeo(tipo, segundos) end
    end
    if quieta and tipo.estado == estado then
        local r = tipo.plantilla.RotOscillation.Roll
        r.Amplitude = math.abs(r.Amplitude) * ladoLadeo
    end
    if tipo.estado == estado then return end -- solo cuando cambia
    tipo.estado = estado

    -- Apuntando se permiten varias a la vez, para poder sumar las del automático
    tipo.plantilla.bSingleInstance = (not quieta) and tipo.unica

    local base = cfg.sacudida[(nombre:gsub("_C$", ""))] or 1.0
    if quieta then
        escalarSacudida(tipo, 0.0, 1.0, 1.0, ladeo, cfg.zoomApuntando * zoomExtra)
    else
        escalarSacudida(tipo, base, base, base)
    end
end

-- En automático el juego no lanza una sacudida nueva por disparo: alarga la que ya
-- corre, que se vuelve un vaivén suave y solo se nota al soltar el gatillo. Apuntando,
-- se lanza una nueva en cada disparo de la ráfaga (la primera ya la lanza el juego).
-- La anterior se corta con suavidad: si no, se acumulan y la vista se mece hacia un
-- lado durante la ráfaga. Las armas muy rápidas pesan algo menos por disparo.
local function sacudidaRafaga(p, arma, intervalo)
    if not (p.bAiming and cfg.modeloQuietoApuntando) or cfg.sacudidaRafaga <= 0 then return end
    if intervalo > 0.25 or not AUTOMATICO[arma.CurrentFireMode] then return end
    local clase = arma.FireCameraShake
    local control = p.Controller
    if not valido(clase) or not valido(control) then return end
    local camara = control.PlayerCameraManager
    if not valido(camara) then return end
    local escala = cfg.sacudidaRafaga * math.min(1.0, intervalo / cfg.intervaloNormal)
    camara:StopAllInstancesOfCameraShake(clase, false)
    camara:StartCameraShake(clase, escala, 0, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 })
end

local function restaurarSacudidas()
    for _, tipo in pairs(sacudidas) do
        escalarSacudida(tipo, 1.0, 1.0, 1.0)
        if valido(tipo.plantilla) then tipo.plantilla.bSingleInstance = tipo.unica end
    end
    sacudidas = {}
end

local function limitar(x, minimo, maximo)
    return math.max(minimo, math.min(maximo, x))
end

-- Cada ranura del arma guarda el accesorio puesto, con sus multiplicadores de retroceso
local RANURAS = { "MuzzleAttachment", "UnderbarrelAttachment", "OverbarrelAttachment",
                  "StockAttachment", "GripAttachment", "IlluminatorAttachment", "AmmunitionAttachment" }
local accesoriosVistos = {} -- último resumen escrito en el registro, por arma

local function factorAccesorios(arma)
    if not cfg.accesorios then return 1.0, 1.0 end
    local vertical, horizontal, detalle = 1.0, 1.0, {}
    for _, ranura in ipairs(RANURAS) do
        local a = arma[ranura]
        if valido(a) then
            local v, h = a.VerticalRecoilMultiplier, a.HorizontalRecoilMultiplier
            -- 0 o menos se toma como "no afecta"
            if v <= 0 then v = 1.0 end
            if h <= 0 then h = 1.0 end
            vertical, horizontal = vertical * v, horizontal * h
            if v ~= 1.0 or h ~= 1.0 then
                detalle[#detalle + 1] = string.format("%s %.2f/%.2f", (ranura:gsub("Attachment", "")), v, h)
            end
        end
    end
    local minimo, maximo = cfg.limiteAccesorios[1], cfg.limiteAccesorios[2]
    vertical, horizontal = limitar(vertical, minimo, maximo), limitar(horizontal, minimo, maximo)

    local clave = arma:GetFullName()
    local resumen = string.format("vertical x%.2f, horizontal x%.2f (%s)", vertical, horizontal,
        #detalle > 0 and table.concat(detalle, ", ") or "ninguno cambia el retroceso")
    if accesoriosVistos[clave] ~= resumen then
        accesoriosVistos[clave] = resumen
        log("accesorios: " .. (clave:match("^%S+") or clave) .. " | " .. resumen)
    end
    return vertical, horizontal
end

-- Agachado se controla mejor; en movimiento, peor
local function factorPostura(p)
    if not cfg.postura then return 1.0 end
    local agachado = p.bIsCrouched
    agachado = agachado == true or agachado == 1
    local v = p:GetVelocity()
    local rapidez = math.sqrt(v.X * v.X + v.Y * v.Y)
    local parte = limitar((rapidez - 20.0) / (cfg.velocidadPlena - 20.0), 0.0, 1.0)
    local factor = (agachado and cfg.agachado or 1.0) * (1.0 + (cfg.enMovimiento - 1.0) * parte)
    if cfg.depurar then
        log(string.format("postura: agachado %s, velocidad %.0f, x%.2f", tostring(agachado), rapidez, factor))
    end
    return factor
end

-- Si el juego cambia y una lectura falla, el culatazo sale igual, sin ese ajuste
local avisados = {}
local function seguro(nombre, funcion, objeto)
    local ok, a, b = pcall(funcion, objeto)
    if ok then return a, b end
    if not avisados[nombre] then
        avisados[nombre] = true
        log("no se pudo leer " .. nombre .. ": " .. tostring(a))
    end
    return 1.0, 1.0
end

local function culatazo(perfil, apuntando, intervalo, ajusteP, ajusteY)
    local porDisparo = apuntando and perfil.calor or perfil.calorCad
    porDisparo = porDisparo * math.max(cfg.calorMinimoPorCadencia, math.min(1.0, intervalo / cfg.intervaloNormal))
    local tope = apuntando and perfil.apuntar or perfil.cadera
    local radio = perfil.minimo + (tope - perfil.minimo) * calor

    -- Ocho direcciones (cruz y diagonales) con un poco de ruido
    local angulo = math.random(0, 7) * math.pi / 4 + (math.random() - 0.5) * 0.3
    local fuerza = radio * (0.4 + 0.6 * math.random())
    objetivoP = math.sin(angulo) * fuerza * ajusteP
    objetivoY = math.cos(angulo) * fuerza * ajusteY

    calor = math.min(1.0, calor + porDisparo)
end

local function alDisparar(contexto)
    local arma = contexto:get()
    local p = jugadorLocal()
    if not valido(arma) or not p then return end
    local equipada = p:GetEquippedWeapon() -- así se ignoran los disparos de la IA
    if not valido(equipada) or equipada:GetAddress() ~= arma:GetAddress() then return end

    -- El juego también avisa al apretar el gatillo sin balas. Se mira el valor
    -- anotado antes, para no perder el culatazo de la última bala.
    if armaVista == arma:GetAddress() and balasVistas <= 0 then
        return
    end

    -- Las dos funciones pueden avisar del mismo disparo
    local ahora = os.clock()
    local intervalo = ahora - ultimoDisparo
    if intervalo < 0.03 then return end
    ultimoDisparo = ahora

    if not activo then return end

    local perfil = perfilDe(arma)
    anularVanilla(arma, true)
    disparos = disparos + 1
    local vertical, horizontal = seguro("accesorios", factorAccesorios, arma)
    local postura = seguro("postura", factorPostura, p)
    culatazo(perfil, p.bAiming, intervalo, vertical * postura, horizontal * postura)
    ladoLadeo = -ladoLadeo
    suavizarSacudida(arma, p.bAiming, perfil, intervalo) -- con el calor nuevo
    seguro("sacudida en rafaga", function() sacudidaRafaga(p, arma, intervalo) end)
end

local function cadaPaso()
    local ahora = os.clock()
    local dt = math.min(ahora - ultimoTiempo, 0.1)
    ultimoTiempo = ahora
    if dt <= 0 then return end

    local p = jugadorLocal()
    if not p then
        mano = {}
        calor, objetivoP, objetivoY, actualP, actualY = 0.0, 0.0, 0.0, 0.0, 0.0
        return
    end

    local enMano = p:GetEquippedWeapon()
    local direccion = nil
    if valido(enMano) then
        direccion = enMano:GetAddress()
        armaVista, balasVistas = direccion, enMano:GetAmmo()
    end

    if not activo then return end

    if direccion then
        local apuntando = p.bAiming
        -- Preparar el arma solo al cambiarla, al apuntar o dejar de hacerlo, y de
        -- vez en cuando por si el juego reescribe algún valor
        if direccion ~= mano.direccion or apuntando ~= mano.apuntando or ahora >= mano.repaso then
            mano.direccion, mano.apuntando, mano.repaso = direccion, apuntando, ahora + REPASO
            mano.perfil = perfilDe(enMano)
            mano.original = anularVanilla(enMano)
            ajustarAngulo(enMano, mano.original, apuntando)
            aquietarModelo(enMano, mano.original, apuntando)
            suavizarSacudida(enMano, apuntando, mano.perfil) -- antes del primer disparo
            aquietarAnimacion(enMano, mano.perfil, apuntando)
        end
        if apuntando and mano.original and cfg.modeloQuietoApuntando then vaciarModelo(enMano) end
    else
        mano = {}
    end
    -- Subida que el juego tenga pendiente de aplicar
    if cfg.quitarVanilla then
        local pendiente = p.PendingRecoil
        pendiente.Pitch, pendiente.Yaw, pendiente.Roll = 0.0, 0.0, 0.0
    end
    local enfria = mano.perfil and mano.perfil.enfria or cfg.categorias.fusil.enfria
    calor = math.max(0.0, calor - enfria * dt)

    local retorno = math.exp(-cfg.velocidadRetorno * dt)
    objetivoP, objetivoY = objetivoP * retorno, objetivoY * retorno

    -- Solo se suma la diferencia: el ratón sigue funcionando y, al parar,
    -- la cámara queda donde apuntabas.
    local paso = 1.0 - math.exp(-cfg.velocidadGolpe * dt)
    local dp = (objetivoP - actualP) * paso
    local dy = (objetivoY - actualY) * paso
    if math.abs(dp) < 0.0005 and math.abs(dy) < 0.0005 then return end

    local control = p.Controller
    if not valido(control) then return end
    local r = control:GetControlRotation()
    control:SetControlRotation({ Pitch = r.Pitch + dp, Yaw = r.Yaw + dy, Roll = r.Roll })
    actualP, actualY = actualP + dp, actualY + dy
end

for _, nombre in ipairs({ "Server_OnFire", "OnFire" }) do
    local ok, err = pcall(RegisterHook, "/Script/ReadyOrNot.BaseMagazineWeapon:" .. nombre, function(contexto)
        local bien, fallo = pcall(alDisparar, contexto)
        if not bien then log("error al disparar: " .. tostring(fallo)) end
    end)
    if not ok then log("no se pudo enganchar " .. nombre .. ": " .. tostring(err)) end
end

local ultimoError = nil
LoopInGameThreadWithDelay(8, function()
    local ok, err = pcall(cadaPaso)
    if not ok and tostring(err) ~= ultimoError then
        ultimoError = tostring(err)
        log("error: " .. ultimoError)
    end
    return false
end)

local function alternar()
    ExecuteInGameThread(function()
        activo = not activo
        mano = {}
        calor, objetivoP, objetivoY, actualP, actualY = 0.0, 0.0, 0.0, 0.0, 0.0
        if not activo then
            restaurarVanilla()
            restaurarSacudidas()
            restaurarMontajes()
        end
        log(activo and "activado" or "desactivado (retroceso original)")
    end)
end

-- "F7", "F10", "CTRL+F7", "SHIFT+ALT+K"... Devuelve nil si no se entiende.
local MODIFICADORES = { CTRL = "CONTROL", CONTROL = "CONTROL", SHIFT = "SHIFT", ALT = "ALT" }
local function leerTecla(texto)
    local tecla, mods = nil, {}
    for parte in tostring(texto):upper():gmatch("[^+%s]+") do
        if MODIFICADORES[parte] then
            mods[#mods + 1] = ModifierKey[MODIFICADORES[parte]]
        elseif tecla or not Key[parte] then
            return nil
        else
            tecla = Key[parte]
        end
    end
    return tecla, mods
end

local nombreTecla = tostring(cfg.tecla or "F7"):upper()
local tecla, mods = leerTecla(nombreTecla)
if not tecla then
    log("tecla no reconocida en config.lua: " .. nombreTecla .. ". Se usa F7.")
    nombreTecla, tecla, mods = "F7", Key.F7, {}
end
if #mods > 0 then
    RegisterKeyBind(tecla, mods, alternar)
else
    RegisterKeyBind(tecla, alternar)
end

log(string.format("cargado (intensidad x%.2f). %s para activar o desactivar.", intensidad, nombreTecla))
