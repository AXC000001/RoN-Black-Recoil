param([string]$Version = "0.3.0")
# Empaqueta RoN Black Recoil en un instalador FOMOD bilingüe con tres niveles de intensidad.
$ErrorActionPreference = 'Stop'
$T = (Resolve-Path "$PSScriptRoot\..").Path
$out = "$T\dist\RoN Black Recoil"
$destino = 'Binaries\Win64\ue4ss\Mods\RoNBlackRecoil'
if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Force "$out\fomod", "$out\niveles" | Out-Null
# La carpeta va completa (con el nivel 1) para poder instalarla a mano copiando y pegando
Copy-Item "$T\RoNBlackRecoil" "$out\RoNBlackRecoil" -Recurse
Copy-Item "$T\LICENSE" "$out\LICENSE"

$niveles = @(
  @{ N = 1; V = '1.00'; Name = 'Level 1 - Veteran / Nivel 1 - Veterano'
     Desc = "EN: VETERAN. You know your way around a gun. (Recommended)`nIntensity x1.00. Kicks of about 1.1-1.5 degrees aiming, 2-3.5 from the hip.`nControl: easy. Even full auto behaves.`n`nES: VETERANO. Sabes manejar armas. (Recomendado)`nIntensidad x1,00. Culatazos de unos 1,1-1,5 grados apuntando, 2-3,5 desde la cadera.`nControl: fácil. Hasta en automático se porta bien." }
  @{ N = 2; V = '1.35'; Name = 'Level 2 - Cadet / Nivel 2 - Cadete'
     Desc = "EN: CADET. Not half bad.`nIntensity x1.35 (35% more). Kicks of about 1.5-2 degrees aiming, 2.5-4.5 from the hip.`nControl: medium. Short bursts will keep you out of trouble.`n`nES: CADETE. No se te da tan mal.`nIntensidad x1,35 (35% más). Culatazos de unos 1,5-2 grados apuntando, 2,5-4,5 desde la cadera.`nControl: medio. En ráfagas cortas no pasas apuros." }
  @{ N = 3; V = '1.80'; Name = 'Level 3 - Rookie / Nivel 3 - Rookie'
     Desc = "EN: ROOKIE. Better spend some more time at the range.`nIntensity x1.80 (80% more). Kicks of about 2-2.7 degrees aiming, 3.5-6 from the hip.`nControl: hard. Full auto only up close... the only safe place is where you are aiming.`n`nES: ROOKIE. Mejor practica un poco más.`nIntensidad x1,80 (80% más). Culatazos de unos 2-2,7 grados apuntando, 3,5-6 desde la cadera.`nControl: difícil. Automático solo de cerca... el único lugar seguro es donde apuntas." }
)
function Esc([string]$s) { [Security.SecurityElement]::Escape($s) }

$plugins = foreach ($n in $niveles) {
  New-Item -ItemType Directory -Force "$out\niveles\$($n.N)" | Out-Null
  "-- Nivel $($n.N)`nreturn $($n.V)`n" | Set-Content "$out\niveles\$($n.N)\nivel.lua" -Encoding utf8NoBOM -NoNewline
  $tipo = if ($n.N -eq 1) { 'Recommended' } else { 'Optional' }
  @"
            <plugin name="$(Esc $n.Name)">
              <description>$(Esc $n.Desc)</description>
              <files><file source="niveles\$($n.N)\nivel.lua" destination="$destino\Scripts\nivel.lua" priority="1" /></files>
              <typeDescriptor><type name="$tipo" /></typeDescriptor>
            </plugin>
"@
}

@"
<?xml version="1.0" encoding="UTF-8"?>
<config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://qconsulting.ca/fo3/ModConfig5.0.xsd">
  <moduleName>RoN Black Recoil</moduleName>
  <requiredInstallFiles>
    <folder source="RoNBlackRecoil" destination="$destino" priority="0" />
  </requiredInstallFiles>
  <installSteps order="Explicit">
    <installStep name="Intensity / Intensidad">
      <optionalFileGroups order="Explicit">
        <group name="Recoil intensity / Intensidad del retroceso" type="SelectExactlyOne">
          <plugins order="Explicit">
$($plugins -join "`n")
          </plugins>
        </group>
      </optionalFileGroups>
    </installStep>
  </installSteps>
</config>
"@ | Set-Content "$out\fomod\ModuleConfig.xml" -Encoding utf8NoBOM

@"
<?xml version="1.0" encoding="UTF-8"?>
<fomod>
  <Name>RoN Black Recoil</Name>
  <Author>AXC000001</Author>
  <Version>$Version</Version>
  <Description>Random recoil kicks around your point of aim, per weapon type. Requires UE4SS. / Culatazos aleatorios alrededor de la mira, segun el tipo de arma. Requiere UE4SS.</Description>
</fomod>
"@ | Set-Content "$out\fomod\info.xml" -Encoding utf8NoBOM

@"
RoN Black Recoil $Version (GPL-3.0)

EN - Requires UE4SS (https://github.com/UE4SS-RE/RE-UE4SS).

Mod Organizer 2: needs the Ready or Not plugin
https://github.com/AXC000001/Ready-or-Not-MO2-Plugin
1. Install UE4SS from MO2 too (Install a new mod from an archive, pick the UE4SS zip). Skip if you have it.
2. Install this zip the same way and pick a level.
3. Enable both and launch the game from MO2.

Manual:
1. Install UE4SS in Ready Or Not\ReadyOrNot\Binaries\Win64
2. Copy the "RoNBlackRecoil" folder into Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods
3. Optional, for level 2 or 3: copy niveles\2 or niveles\3\nivel.lua into RoNBlackRecoil\Scripts (replace).
To uninstall, delete the RoNBlackRecoil folder. F7 turns the mod on and off in game (change tecla in Scripts\config.lua if it clashes).

ES - Requiere UE4SS.

Mod Organizer 2: necesita el plugin de Ready or Not (enlace de arriba).
1. Instala UE4SS también desde MO2 (Instalar un nuevo mod desde un archivo, abre el zip de UE4SS). Si ya lo tienes, salta este paso.
2. Instala este zip igual y elige un nivel.
3. Activa los dos y lanza el juego desde MO2.

Manual:
1. Instala UE4SS en Ready Or Not\ReadyOrNot\Binaries\Win64
2. Copia la carpeta "RoNBlackRecoil" en Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods
3. Opcional, para el nivel 2 o 3: copia niveles\2 o niveles\3\nivel.lua en RoNBlackRecoil\Scripts (reemplazar).
Para desinstalar, borra la carpeta RoNBlackRecoil. F7 activa o desactiva el mod en partida (cambia tecla en Scripts\config.lua si choca).
"@ | Set-Content "$out\README - LEEME.txt" -Encoding utf8NoBOM

# Validación: XML bien formado y todo lo referenciado existe
foreach ($f in 'ModuleConfig.xml', 'info.xml') { [void]([xml](Get-Content "$out\fomod\$f" -Raw)) }
$x = [xml](Get-Content "$out\fomod\ModuleConfig.xml" -Raw)
foreach ($r in @($x.SelectNodes('//file|//folder') | ForEach-Object { $_.source })) {
  if (-not (Test-Path (Join-Path $out $r))) { throw "El FOMOD apunta a algo que no existe: $r" }
}

$zip = "$T\dist\RoN-Black-Recoil-$Version.zip"
if (Test-Path $zip) { Remove-Item $zip }
Compress-Archive -Path "$out\*" -DestinationPath $zip
"{0}: {1:N0} bytes" -f $zip, (Get-Item $zip).Length
