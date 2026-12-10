param([string]$Version = "0.1.0")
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
  @{ N = 1; V = '1.00'; Name = 'Level 1 - Basic / Nivel 1 - Basico'
     Desc = "EN: Recommended. Noticeable kicks that are easy to control.`n`nES: Recomendado. Culatazos que se notan y se controlan bien." }
  @{ N = 2; V = '1.35'; Name = 'Level 2 - Strong / Nivel 2 - Fuerte'
     Desc = "EN: Kicks 35% stronger than level 1.`n`nES: Culatazos 35% mas fuertes que el nivel 1." }
  @{ N = 3; V = '1.80'; Name = 'Level 3 - Very strong / Nivel 3 - Muy fuerte'
     Desc = "EN: Kicks 80% stronger than level 1. Full auto is only useful up close.`n`nES: Culatazos 80% mas fuertes que el nivel 1. El automatico solo sirve de cerca." }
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
Then install this zip from MO2 and pick a level.

Manual:
1. Install UE4SS in Ready Or Not\ReadyOrNot\Binaries\Win64
2. Copy the "RoNBlackRecoil" folder into Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods
3. Optional, for level 2 or 3: copy niveles\2 or niveles\3\nivel.lua into RoNBlackRecoil\Scripts (replace).
To uninstall, delete the RoNBlackRecoil folder. F7 turns the mod on and off in game.

ES - Requiere UE4SS.

Mod Organizer 2: necesita el plugin de Ready or Not (enlace de arriba).
Luego instala este zip desde MO2 y elige un nivel.

Manual:
1. Instala UE4SS en Ready Or Not\ReadyOrNot\Binaries\Win64
2. Copia la carpeta "RoNBlackRecoil" en Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods
3. Opcional, para el nivel 2 o 3: copia niveles\2 o niveles\3\nivel.lua en RoNBlackRecoil\Scripts (reemplazar).
Para desinstalar, borra la carpeta RoNBlackRecoil. F7 activa o desactiva el mod en partida.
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
