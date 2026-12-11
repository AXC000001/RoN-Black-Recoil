-- RoN Black Recoil. Requiere UE4SS. Licencia GPL-3.0.
-- Culatazos aleatorios alrededor del punto de mira, que crecen con el fuego seguido.
-- F7 activa o desactiva el mod en partida, para compararlo con el original.

local cfg = require("config")
local intensidad = require("nivel") -- multiplica todos los radios

local activo = true
local calor = 0.0
local objetivoP, objetivoY = 0.0, 0.0 -- hacia dónde empuja el último culatazo
local actualP, actualY = 0.0, 0.0     -- desvío ya aplicado a la cámara
local ultimoTiempo = os.clock()
local ultimoDisparo = 0.0
local jugador = nil
local originales = {} -- retroceso original de cada arma tocada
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

    local escala = factor * intensidad
    local perfil = {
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
    local nueva = not originales[clave]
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
end

-- El golpe de inclinación de cada bala se acumula en automático y levanta la mira
-- del arma. Se quita solo al apuntar; desde la cadera queda el original.
local function ajustarAngulo(arma, apuntando)
    local o = originales[arma:GetFullName()]
    if o then arma.RecoilAngleStrength = apuntando and o.angulo * cfg.inclinacionApuntando or o.angulo end
end

-- Al apuntar, el modelo del arma no se mueve: la mira se queda en el centro y toda
-- la dificultad la ponen los culatazos de cámara. Desde la cadera queda el original.
local function aquietarModelo(arma, apuntando)
    local o = originales[arma:GetFullName()]
    if not o or not cfg.modeloQuietoApuntando then return end
    if not apuntando then
        arma.bCalculateProcRecoil = o.calculaModelo
        return
    end
    arma.bCalculateProcRecoil = false
    -- Lo que ya estuviera desplazado vuelve a su sitio
    for _, v in ipairs({ arma.ProcRecoil_Trans, arma.ProcRecoil_Trans_Buildup }) do
        v.X, v.Y, v.Z = 0.0, 0.0, 0.0
    end
    for _, r in ipairs({ arma.ProcRecoil_Rot, arma.ProcRecoil_Rot_Buildup }) do
        r.Pitch, r.Yaw, r.Roll = 0.0, 0.0, 0.0
    end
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

-- Sacudida de cámara del juego: se escala la plantilla de cada tipo y las ya creadas.
-- Al disparar seguido deja la vista inclinada y la mira del arma fuera del centro, así
-- que apuntando se quita lo que la desplaza. Desde la cadera queda la normal.
local sacudidas = {} -- valores originales de cada tipo tocado

local function amplitudes(s)
    return { s.RotOscillation.Pitch, s.RotOscillation.Yaw, s.RotOscillation.Roll,
             s.LocOscillation.X, s.LocOscillation.Y, s.LocOscillation.Z, s.FOVOscillation }
end

-- mueve: cabeceo, giro y desplazamiento; inclina: Roll; zoom: FOV (estos dos no
-- sacan la mira del centro)
local function escalarSacudida(tipo, mueve, inclina, zoom)
    local objetos = { tipo.plantilla }
    for _, s in ipairs(FindAllOf(tipo.nombre) or {}) do objetos[#objetos + 1] = s end
    for _, s in ipairs(objetos) do
        if valido(s) then
            for i, a in ipairs(amplitudes(s)) do
                a.Amplitude = tipo.amplitud[i] * (i == 3 and inclina or i == 7 and zoom or mueve)
            end
            s.AnimScale = tipo.animacion * mueve
        end
    end
end

local function suavizarSacudida(arma, apuntando)
    local clase = arma.FireCameraShake
    if not valido(clase) then return end
    local nombre = clase:GetFName():ToString()
    local tipo = sacudidas[nombre]
    if not tipo then
        local plantilla = clase:GetCDO()
        tipo = { nombre = nombre, plantilla = plantilla, amplitud = {}, animacion = plantilla.AnimScale }
        for i, a in ipairs(amplitudes(plantilla)) do tipo.amplitud[i] = a.Amplitude end
        sacudidas[nombre] = tipo
    end
    local quieta = apuntando and cfg.modeloQuietoApuntando or false
    if tipo.quieta == quieta then return end -- solo cuando cambia
    tipo.quieta = quieta

    local base = cfg.sacudida[(nombre:gsub("_C$", ""))] or 1.0
    if quieta then
        escalarSacudida(tipo, 0.0, base * cfg.inclinacionSacudidaApuntando, base)
    else
        escalarSacudida(tipo, base, base, base)
    end
end

local function restaurarSacudidas()
    for _, tipo in pairs(sacudidas) do escalarSacudida(tipo, 1.0, 1.0, 1.0) end
    sacudidas = {}
end

local function culatazo(perfil, apuntando, intervalo)
    local porDisparo = apuntando and perfil.calor or perfil.calorCad
    porDisparo = porDisparo * math.max(cfg.calorMinimoPorCadencia, math.min(1.0, intervalo / cfg.intervaloNormal))
    local tope = apuntando and perfil.apuntar or perfil.cadera
    local radio = perfil.minimo + (tope - perfil.minimo) * calor

    -- Ocho direcciones (cruz y diagonales) con un poco de ruido
    local angulo = math.random(0, 7) * math.pi / 4 + (math.random() - 0.5) * 0.3
    local fuerza = radio * (0.4 + 0.6 * math.random())
    objetivoP = math.sin(angulo) * fuerza
    objetivoY = math.cos(angulo) * fuerza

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
    culatazo(perfil, p.bAiming, intervalo)
end

local function cadaPaso()
    local ahora = os.clock()
    local dt = math.min(ahora - ultimoTiempo, 0.1)
    ultimoTiempo = ahora
    if dt <= 0 then return end

    local p = jugadorLocal()
    if not p then
        calor, objetivoP, objetivoY, actualP, actualY = 0.0, 0.0, 0.0, 0.0, 0.0
        return
    end

    local enMano = p:GetEquippedWeapon()
    if valido(enMano) then
        armaVista, balasVistas = enMano:GetAddress(), enMano:GetAmmo()
    end

    if not activo then return end

    local perfil = nil
    if valido(enMano) then
        perfil = perfilDe(enMano)
        anularVanilla(enMano)
        ajustarAngulo(enMano, p.bAiming)
        aquietarModelo(enMano, p.bAiming)
        suavizarSacudida(enMano, p.bAiming) -- antes del primer disparo
    end
    -- Subida que el juego tenga pendiente de aplicar
    if cfg.quitarVanilla then
        local pendiente = p.PendingRecoil
        pendiente.Pitch, pendiente.Yaw, pendiente.Roll = 0.0, 0.0, 0.0
    end
    local enfria = perfil and perfil.enfria or cfg.categorias.fusil.enfria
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

RegisterKeyBind(Key.F7, function()
    ExecuteInGameThread(function()
        activo = not activo
        calor, objetivoP, objetivoY, actualP, actualY = 0.0, 0.0, 0.0, 0.0, 0.0
        if not activo then
            restaurarVanilla()
            restaurarSacudidas()
        end
        log(activo and "activado" or "desactivado (retroceso original)")
    end)
end)

log(string.format("cargado (intensidad x%.2f). F7 para activar o desactivar.", intensidad))
