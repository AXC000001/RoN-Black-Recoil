<div align="center">

<img src="media/portada.png" alt="RoN Black Recoil" width="100%">

# RoN Black Recoil

### Trained hands. No endless climb.

A recoil overhaul for **Ready or Not**: every shot kicks around your point of aim, then comes back.

[![Nexus Mods](https://img.shields.io/badge/Download-Nexus%20Mods-ff8a2a?style=for-the-badge)](https://www.nexusmods.com/readyornot/mods/9657)
[![Releases](https://img.shields.io/badge/Download-GitHub%20Releases-ff3b30?style=for-the-badge)](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest)
[![License](https://img.shields.io/badge/License-GPL--3.0-8a929c?style=for-the-badge)](LICENSE)

**VETERAN &nbsp;·&nbsp; CADET &nbsp;·&nbsp; ROOKIE**

[How it feels](#feel) · [Levels](#levels) · [Install](#install) · [Settings](#settings) · [Compatibility](#compat) · [Español](#español)

</div>

---

> **New in 0.3.0:** sights stay centred while aiming · every shot tilts the view and pushes the FOV, scaled by calibre · magnums and grenade launchers hit harder · pistols keep a little muzzle rise.

<a id="feel"></a>

## ▌ How it feels

Your officer is **trained**: the muzzle no longer climbs forever. Each shot kicks your view up, down, sideways or diagonally **around where you are aiming**, and returns. Fire with control and stay tight. Hold the trigger and fight for every round.

### What changes the kick

| | Effect |
|---|---|
| **Sustained fire** | Controlled pairs stay tight. Full auto or trigger spam opens up. Pausing cools the weapon down. |
| **Aiming vs hip** | From the hip it opens much faster and wider: keep it for close quarters. |
| **Weapon type** | Pistols, magnums, SMGs, rifles, shotguns, grenade launchers and less-lethal each have their own values, scaled by their original recoil. The .357 Python and the LAR Grizzly (MK V) kick like the magnums they are. |
| **Crouching** | 20% less. |
| **Moving** | Up to 30% more. |
| **Attachments** | Muzzle, grip, stock and the rest use their own in-game values: up to 25% less or 30% more. |

### Comfort

- **Sights stay centred** while aiming: neither the weapon model nor the game's camera shake push them away.
- **Every shot is felt while aiming:** the view tilts once to one side and back, alternating sides, and the FOV gives a short push. It grows with heat and never drags the sights off centre, even on full auto.
- **Pistols by calibre:** 5.7 is the lightest, then 9 mm, .45 ACP and 5.56, with the .357 and .50 AE on top.
- **Pistols and revolvers keep a little muzzle rise** without going stiff.
- **Softer camera shake** from the hip on the harshest weapons (LAR Grizzly, Python, M14, Mossberg 590M and others that share their shake).
- **Only your weapon changes.** AI recoil is not touched.
- **Dry firing** an empty magazine does not kick.

<a id="levels"></a>

## ▌ Intensity levels

You pick one when installing.

| Level | Strength | Kick aiming / hip | Control |
|---|:---:|:---:|---|
| **VETERAN** (recommended)<br>*You know your way around a gun.* | ×1.00 | ~1.1–1.5° / 2–3.5° | **Easy**, even on full auto |
| **CADET**<br>*Not half bad.* | ×1.35 | ~1.5–2° / 2.5–4.5° | **Medium**, stick to short bursts |
| **ROOKIE**<br>*Better spend some more time at the range.* | ×1.80 | ~2–2.7° / 3.5–6° | **Hard**, full auto only up close... the only safe place is where you are aiming |

<sub>Approximate peaks for lethal weapons, standing still with no attachments, from simulation.</sub>

<a id="install"></a>

## ▌ Installation

You need [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases) and the zip from [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) or [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest).

### Mod Organizer 2

1. Install the [Ready or Not MO2 plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). It is required: it lets UE4SS see mods managed by MO2, and the installer's paths depend on it.
2. Install UE4SS from MO2 too: **Install a new mod from an archive**, pick the UE4SS zip. The plugin puts it where it belongs. Skip this if you already have UE4SS.
3. Install the RoN Black Recoil zip the same way and select a level.
4. Enable both and launch the game from MO2.

### Manual

1. Install UE4SS in `Ready Or Not\ReadyOrNot\Binaries\Win64`.
2. Copy the `RoNBlackRecoil` folder from the zip into `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
3. That is VETERAN. For CADET or ROOKIE, copy `niveles\2\nivel.lua` or `niveles\3\nivel.lua` into `RoNBlackRecoil\Scripts\` and replace the file.

To uninstall, delete the `RoNBlackRecoil` folder.

<a id="settings"></a>

## ▌ Settings

**F7** turns the mod on and off in game, so you can compare with vanilla.

Everything else is in [`Scripts\config.lua`](RoNBlackRecoil/Scripts/config.lua) (comments in Spanish). Restart the game after editing.

| Setting | What it does |
|---|---|
| `tecla` | Toggle key if F7 clashes: `"F10"`, `"NUM_ZERO"`, `"CTRL+K"`... |
| `accesorios` | `false` ignores attachments |
| `postura` | `false` ignores crouching and moving |

> Updating the mod replaces `config.lua`: note your changes first.

<a id="compat"></a>

## ▌ Requirements and compatibility

- [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases). With Mod Organizer 2, also the [Ready or Not plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin).
- Tested on Steam build **27084019**.
- Works with [RoN Black](https://github.com/AXC000001/RoN-Black), which is not required.
- Don't combine it with other recoil mods: this one overrides the recoil of the weapon in your hands.
- Multiplayer is untested.

## ▌ For modders

**[SETUP.md](SETUP.md)** explains how to change, test and package the mod, and what each part of the code does (English and Spanish). The mod writes what it applied to each weapon in `UE4SS.log`.

Build the installer (the zip is created in `dist\`):

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.3.0
```

## ▌ Shout outs

- **VOID Interactive**, for Ready or Not.
- The **UE4SS team**, for the framework this mod runs on.

## ▌ License

Free and open source under [GPL-3.0](LICENSE). Ready or Not and its assets belong to VOID Interactive. No game files are included.

---

<a id="español"></a>

<details>
<summary><h2>▌ Español (clic para abrir)</h2></summary>

> **Nuevo en la 0.3.0:** la mira se queda en el centro al apuntar · cada disparo ladea la vista y empuja el FOV, según el calibre · los magnum y los lanzagranadas pegan más fuerte · las pistolas conservan un poco de subida del cañón.

### Cómo se siente

Tu operador está **entrenado**: el arma ya no sube sin parar. Cada disparo sacude la vista arriba, abajo, a los lados o en diagonal **alrededor de donde apuntas**, y regresa. Dispara con control y se queda cerrado. Deja el dedo puesto y peleas cada bala.

### Qué cambia el culatazo

| | Efecto |
|---|---|
| **Fuego seguido** | Por parejas se controla. En automático o spameando el gatillo se abre. Al pausar, se enfría. |
| **Apuntar o cadera** | Desde la cadera se abre mucho más y más rápido: déjalo para distancias cortas. |
| **Tipo de arma** | Pistolas, magnum, subfusiles, fusiles, escopetas, lanzagranadas y no letales tienen sus valores, según su retroceso original. El .357 Python y la LAR Grizzly (MK V) patean como los magnum que son. |
| **Agachado** | 20 % menos. |
| **En movimiento** | Hasta 30 % más. |
| **Accesorios** | Boca, empuñadura, culata y demás usan sus valores del juego: hasta 25 % menos o 30 % más. |

### Comodidad

- **La mira se queda en el centro** al apuntar.
- **Cada disparo se siente al apuntar:** la vista se ladea una vez hacia un lado y vuelve, alternando lados, y el FOV da un empujón corto. Crece con el calor y nunca saca la mira del centro, ni en automático.
- **Pistolas por calibre:** la 5.7 es la más ligera, luego 9 mm, .45 ACP y 5.56, y arriba el .357 y el .50 AE.
- **Pistolas y revólveres conservan un poco de subida del cañón** sin quedar rígidos.
- **Sacudida de cámara más suave** desde la cadera en las armas más bruscas.
- **Solo cambia tu arma**; la IA no se toca.
- El gatillo sin balas no da culatazo.

### Niveles

| Nivel | Intensidad | Culatazo apuntando / cadera | Control |
|---|:---:|:---:|---|
| **VETERANO** (recomendado)<br>*Sabes manejar armas.* | x1,00 | ~1,1–1,5° / 2–3,5° | **Fácil**, incluso en automático |
| **CADETE**<br>*No se te da tan mal.* | x1,35 | ~1,5–2° / 2,5–4,5° | **Medio**, mejor en ráfagas cortas |
| **ROOKIE**<br>*Mejor practica un poco más.* | x1,80 | ~2–2,7° / 3,5–6° | **Difícil**, automático solo de cerca... el único lugar seguro es donde apuntas |

<sub>Máximos aproximados en armas letales, de pie, quieto y sin accesorios, según simulación.</sub>

### Instalación

Necesitas [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases) y el zip de [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) o de [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases/latest).

**Con Mod Organizer 2**

1. Instala el [plugin de Ready or Not para MO2](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). Es obligatorio: permite que UE4SS vea los mods de MO2, y las rutas del instalador dependen de él.
2. Instala UE4SS también desde MO2: **Instalar un nuevo mod desde un archivo** y abre el zip de UE4SS. El plugin lo coloca donde va. Si ya lo tienes, salta este paso.
3. Instala igual el zip de RoN Black Recoil y escoge el nivel.
4. Activa los dos y lanza el juego desde MO2.

**Manual**

1. Instala UE4SS en `Ready Or Not\ReadyOrNot\Binaries\Win64`.
2. Copia la carpeta `RoNBlackRecoil` del zip en `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
3. Eso es VETERANO. Para Cadete o Rookie, copia `niveles\2\nivel.lua` o `niveles\3\nivel.lua` en `RoNBlackRecoil\Scripts\` y reemplaza el archivo.

Para desinstalar, borra la carpeta `RoNBlackRecoil`.

### Ajustes

**F7** activa o desactiva el mod en partida. En `Scripts\config.lua` puedes cambiar la tecla (`tecla`), ignorar los accesorios (`accesorios = false`) o la postura (`postura = false`). Reinicia el juego al editarlo. Al actualizar el mod, ese archivo se reemplaza.

### Compatibilidad

Probado en la build de Steam 27084019. Funciona con [RoN Black](https://github.com/AXC000001/RoN-Black), pero no lo necesita. No lo combines con otros mods de retroceso. No probado en multijugador.

</details>
