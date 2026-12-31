<div align="center">

<img src="media/portada.png" alt="RoN Black Recoil" width="100%">

# RoN Black Recoil

**A recoil overhaul for Ready or Not.**<br>
Each shot kicks around your point of aim, and then your sights return. Your officer is trained: the muzzle never climbs forever.

[![Nexus Mods](https://img.shields.io/badge/Download-Nexus%20Mods-ee4036?style=flat-square&labelColor=14171f)](https://www.nexusmods.com/readyornot/mods/9657)
[![GitHub Releases](https://img.shields.io/badge/Download-GitHub-3884ff?style=flat-square&labelColor=14171f)](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest)
![Steam build](https://img.shields.io/badge/Steam%20build-27084019-8a929c?style=flat-square&labelColor=14171f)
[![License](https://img.shields.io/badge/License-GPL--3.0-8a929c?style=flat-square&labelColor=14171f)](LICENSE)

[How it works](#how-it-works) · [Features](#features) · [Levels](#levels) · [Installation](#installation) · [Settings](#settings) · [Compatibility](#compatibility) · **[Español](#español)**

</div>

> **New in 0.3.0:** sights stay centred while aiming, every shot tilts the view and pushes the FOV by calibre, magnums and grenade launchers hit harder, and pistols keep a little muzzle rise.

## How it works

<img src="media/como-funciona-en.png" alt="1. The shot kicks up, down, sideways or diagonal, around the point you are aiming at. 2. Your aim comes back on its own. 3. Each shot kicks a little more during sustained fire, and a pause cools it down." width="100%">

There is no constant climb to fight and no pattern to memorize. Controlled pairs stay tight, and long bursts open up. The mod only changes the weapon in your hands. AI officers and suspects shoot as they always did.

## Features

| | |
|---|---|
| **Values for each weapon type** | Pistols, magnums, SMGs, rifles, shotguns, grenade launchers and less-lethal each behave differently, based on every weapon's original recoil. |
| **Aiming matters** | From the hip the kick opens much faster and wider. Keep it for close quarters. |
| **Stance matters** | 20% less kick while crouching and up to 30% more while moving. |
| **Attachments count** | Muzzle devices, grips, stocks and the rest use their own in-game values: up to 25% less or 30% more kick. |
| **Sights stay centred** | While aiming, neither the weapon model nor the game's camera shake push your sights off the target. |
| **Every shot is felt** | When you aim, each shot tilts the view to one side and back, alternating sides, with a short FOV push. It grows with heat and never drags your sights away, even on full auto. |
| **Pistols by calibre** | 5.7 is the lightest, then 9 mm, .45 ACP and 5.56. The .357 Python and the LAR Grizzly (MK V) kick like the magnums they are. Pistols and revolvers keep a little muzzle rise. |
| **Gentler from the hip** | The harshest weapons (LAR Grizzly, Python, M14, Mossberg 590M and others) shake the camera less from the hip. |
| **No dry kick** | Pulling the trigger on an empty magazine does not kick. |

## Levels

Choose one when you install the mod. You can switch later by reinstalling and picking another.

<img src="media/niveles-en.png" alt="Veteran: up to 1.5 degrees aiming and 3.5 from the hip. Cadet: 2.0 and 4.5. Rookie: 2.7 and 6.0." width="100%">

| Level | Strength | What to expect |
|---|:---:|---|
| **VETERAN** (recommended) | x1.00 | *You know your way around a gun.* Easy to control, even on full auto. |
| **CADET** | x1.35 | *Not half bad.* Medium. Stick to short bursts. |
| **ROOKIE** | x1.80 | *Better spend some more time at the range.* Hard. Full auto only up close. |

## Installation

**Required**

- [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases)
- With Mod Organizer 2, also the [Ready or Not MO2 plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). It lets UE4SS see the mods that MO2 manages, and the installer's paths depend on it.

**With Mod Organizer 2**

1. Install the Ready or Not MO2 plugin.
2. Install UE4SS from MO2: **Install a new mod from an archive** and pick the UE4SS zip. The plugin puts it where it belongs. Skip this if you already have it.
3. Download RoN Black Recoil from [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) or [GitHub Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest), install it the same way and choose a level.
4. Enable both and launch the game from MO2.

**Manual**

1. Install UE4SS in `Ready Or Not\ReadyOrNot\Binaries\Win64`.
2. Copy the `RoNBlackRecoil` folder from the zip into `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
3. That is VETERAN. For CADET or ROOKIE, copy `niveles\2\nivel.lua` or `niveles\3\nivel.lua` into `RoNBlackRecoil\Scripts\` and replace the file.

**To uninstall,** remove it in MO2, or delete the `RoNBlackRecoil` folder.

## Settings

**F7** turns the mod on and off in game, so you can compare it with vanilla.

Everything else is in [`Scripts\config.lua`](RoNBlackRecoil/Scripts/config.lua) (comments in Spanish). Restart the game after editing it.

| Setting | What it does |
|---|---|
| `tecla` | Toggle key, if F7 clashes with something: `"F10"`, `"NUM_ZERO"`, `"CTRL+K"`... |
| `accesorios` | `false` ignores attachments |
| `postura` | `false` ignores crouching and moving |

Updating the mod replaces `config.lua`, so note your changes first. [SETUP.md](SETUP.md) lists every other setting.

## Compatibility

| | |
|---|---|
| **Game version** | Steam build 27084019 |
| **Works with** | [RoN Black](https://github.com/AXC000001/RoN-Black), which is not required |
| **Not tested yet** | Multiplayer. Reports are welcome. |
| **Conflicts** | Other recoil mods. This one overrides the recoil of the weapon in your hands. |
| **Not changed** | AI recoil, and every weapon you are not holding |

## Development

<details>
<summary>Project structure, building and testing</summary>

<br>

The code and its comments are in Spanish. **[SETUP.md](SETUP.md)** explains how to change, test and package the mod, and what each part of the code does, in English and Spanish. The mod writes what it applied to each weapon in `UE4SS.log`.

| Folder | Contents |
|---|---|
| `RoNBlackRecoil/Scripts` | The mod (UE4SS Lua) |
| `tools` | The installer builder (FOMOD with the three levels) and the image scripts |
| `media` | Cover and figures for the descriptions |

To build the installer into `dist\` (PowerShell 7):

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.3.0
```

To redraw the cover and the figures (Python 3 with Pillow):

```powershell
python tools/portada.py
python tools/figuras.py
```

</details>

## Credits and license

Thanks to VOID Interactive for Ready or Not, and to the UE4SS team for the framework this mod runs on.

Free and open source under the [GPL-3.0](LICENSE) license.

<sub>Unofficial fan mod. Ready or Not and its assets belong to VOID Interactive. No game files are included.</sub>

---

<div align="center">

# Español

**Un cambio completo al retroceso de Ready or Not.**<br>
Cada disparo patea alrededor de donde apuntas, y luego la mira regresa. Tu operador está entrenado: el arma nunca sube sin parar.

</div>

> **Nuevo en la 0.3.0:** la mira se queda en el centro al apuntar, cada disparo ladea la vista y empuja el FOV según el calibre, los magnum y los lanzagranadas pegan más fuerte, y las pistolas conservan un poco de subida del cañón.

## Cómo funciona

<img src="media/como-funciona-es.png" alt="1. El disparo patea arriba, abajo, a los lados o en diagonal, alrededor de donde apuntas. 2. Tu puntería vuelve sola. 3. En fuego seguido cada disparo patea un poco más, y una pausa lo enfría." width="100%">

La mira no sube sin parar y no hay patrones que memorizar. Por parejas se controla y las ráfagas largas se abren. El mod solo cambia el arma que tienes en las manos. Los oficiales de la IA y los sospechosos disparan como siempre.

## Características

| | |
|---|---|
| **Valores para cada tipo de arma** | Pistolas, magnum, subfusiles, fusiles, escopetas, lanzagranadas y no letales se comportan distinto, según el retroceso original de cada arma. |
| **Importa si apuntas** | Desde la cadera la patada se abre mucho más y más rápido. Déjala para distancias cortas. |
| **Importa la postura** | 20% menos patada agachado y hasta 30% más en movimiento. |
| **Los accesorios cuentan** | Bocachas, empuñaduras, culatas y demás usan sus valores del juego: hasta 25% menos o 30% más patada. |
| **La mira se queda en el centro** | Al apuntar, ni el modelo del arma ni la sacudida de cámara del juego te sacan la mira del blanco. |
| **Cada disparo se siente** | Al apuntar, cada disparo ladea la vista hacia un lado y vuelve, alternando lados, con un empujón corto del FOV. Crece con el calor y nunca te saca la mira, ni en automático. |
| **Pistolas por calibre** | La 5.7 es la más ligera, luego 9 mm, .45 ACP y 5.56. El .357 Python y la LAR Grizzly (MK V) patean como los magnum que son. Pistolas y revólveres conservan un poco de subida del cañón. |
| **Más suave desde la cadera** | Las armas más bruscas (LAR Grizzly, Python, M14, Mossberg 590M y otras) sacuden menos la cámara desde la cadera. |
| **Sin culatazo en seco** | Jalar el gatillo con el cargador vacío no patea. |

## Niveles

Elige uno al instalar el mod. Puedes cambiarlo después reinstalando y escogiendo otro.

<img src="media/niveles-es.png" alt="Veterano: hasta 1,5 grados apuntando y 3,5 desde la cadera. Cadete: 2,0 y 4,5. Rookie: 2,7 y 6,0." width="100%">

| Nivel | Intensidad | Qué esperar |
|---|:---:|---|
| **VETERANO** (recomendado) | x1,00 | *Sabes manejar armas.* Fácil de controlar, incluso en automático. |
| **CADETE** | x1,35 | *No se te da tan mal.* Medio. Mejor en ráfagas cortas. |
| **ROOKIE** | x1,80 | *Mejor practica un poco más.* Difícil. Automático solo de cerca. |

## Instalación

**Necesario**

- [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases)
- Con Mod Organizer 2, también el [plugin de Ready or Not para MO2](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). Permite que UE4SS vea los mods de MO2, y las rutas del instalador dependen de él.

**Con Mod Organizer 2**

1. Instala el plugin de Ready or Not para MO2.
2. Instala UE4SS desde MO2: **Instalar un nuevo mod desde un archivo** y abre el zip de UE4SS. El plugin lo coloca donde va. Si ya lo tienes, salta este paso.
3. Descarga RoN Black Recoil de [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) o de [GitHub Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest), instálalo igual y escoge un nivel.
4. Activa los dos y lanza el juego desde MO2.

**Manual**

1. Instala UE4SS en `Ready Or Not\ReadyOrNot\Binaries\Win64`.
2. Copia la carpeta `RoNBlackRecoil` del zip en `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
3. Eso es VETERANO. Para CADETE o ROOKIE, copia `niveles\2\nivel.lua` o `niveles\3\nivel.lua` en `RoNBlackRecoil\Scripts\` y reemplaza el archivo.

**Para desinstalar,** quítalo en MO2, o borra la carpeta `RoNBlackRecoil`.

## Ajustes

**F7** activa o desactiva el mod en partida, para compararlo con el juego original.

Todo lo demás está en [`Scripts\config.lua`](RoNBlackRecoil/Scripts/config.lua). Reinicia el juego después de editarlo.

| Ajuste | Qué hace |
|---|---|
| `tecla` | Tecla para activar o desactivar, si F7 choca con algo: `"F10"`, `"NUM_ZERO"`, `"CTRL+K"`... |
| `accesorios` | `false` ignora los accesorios |
| `postura` | `false` ignora agacharse y moverse |

Al actualizar el mod se reemplaza `config.lua`, así que apunta tus cambios antes. [SETUP.md](SETUP.md) explica todos los demás ajustes.

## Compatibilidad

| | |
|---|---|
| **Versión del juego** | Build de Steam 27084019 |
| **Funciona con** | [RoN Black](https://github.com/AXC000001/RoN-Black), que no es necesario |
| **Sin probar todavía** | Multijugador. Se agradecen los reportes. |
| **Conflictos** | Otros mods de retroceso. Este reemplaza el retroceso del arma que tienes en las manos. |
| **No cambia** | El retroceso de la IA, ni las armas que no tienes en las manos |

## Créditos y licencia

Gracias a VOID Interactive por Ready or Not, y al equipo de UE4SS por el framework en el que corre este mod.

Libre y de código abierto con licencia [GPL-3.0](LICENSE).

<sub>Mod de fans, no oficial. Ready or Not y sus recursos pertenecen a VOID Interactive. No incluye archivos del juego.</sub>
