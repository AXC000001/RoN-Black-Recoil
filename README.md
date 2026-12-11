<div align="center">

<img src="media/portada.png" alt="RoN Black Recoil" width="100%">

# RoN Black Recoil

### Trained hands. No endless climb.

Recoil overhaul for **Ready or Not**: random kicks around your point of aim.

[![Nexus Mods](https://img.shields.io/badge/Download-Nexus%20Mods-ff8a2a?style=for-the-badge)](https://www.nexusmods.com/readyornot/mods/9657)
[![Releases](https://img.shields.io/badge/Download-GitHub%20Releases-ff3b30?style=for-the-badge)](https://github.com/AXC000001/RoN-Black-Recoil/releases)
[![License](https://img.shields.io/badge/License-GPL--3.0-8a929c?style=for-the-badge)](LICENSE)

**🔴 VETERAN &nbsp;·&nbsp; 🟠 CADET &nbsp;·&nbsp; 🔴 ROOKIE**

Three intensity levels. Press **F7** in game to compare with vanilla.

[Features](#features) · [Levels](#levels) · [Install](#install) · [Español](#español)

</div>

---

## ▌ Description

Your officer is **trained**: the muzzle no longer climbs forever. Each shot kicks your view in a **random direction around your point of aim** and comes back. The longer you keep firing, the bigger the kicks, up to a limit.

Fire with control and stay tight. Hold the trigger and fight for every round.

<a id="features"></a>

## ▌ Main features

**🔫 How it shoots**

- **Random kicks** up, down, sideways and diagonals, that always return to where you were aiming.
- **Sustained fire builds up:** controlled pairs stay tight, full auto or trigger spam opens up. Pausing cools the weapon down.
- **Aiming vs hip fire:** from the hip it opens much faster and wider, best kept for close quarters.
- **Dry firing** an empty magazine does not kick.
- **Stance matters:** crouching kicks less, shooting on the move kicks more.
- **Attachments matter:** muzzle, grip, stock and the rest change the kick using their own in-game values.

**🎯 Every weapon type has its own feel**

- Pistols, magnums, SMGs, rifles, shotguns and less-lethal.
- Scaled by each weapon's original recoil, so powerful guns still hit harder.
- Very high fire rates heat up a bit less per bullet.

**👁️ Comfort**

- **Sights stay put:** while aiming, the weapon model and the game's camera shake no longer push the sights off centre.
- **Softer camera shake** from the hip on the harshest weapons (LAR Grizzly, Python, M14, Mossberg 590M and others that share their shake).
- Only **your** weapon changes. AI recoil is not touched.
- **Your own toggle key:** F7 by default; set `tecla` in `config.lua` if it clashes with another mod.

<a id="levels"></a>

## ▌ Intensity levels

| Level | Strength | Kick aiming / hip | Control |
|---|:---:|:---:|---|
| 🔴 **VETERAN** (recommended)<br>*You know your way around a gun.* | ×1.00 | ~1.1–1.5° / 2–3.5° | **Easy**, even on full auto |
| 🟠 **CADET**<br>*Not half bad.* | ×1.35 | ~1.5–2° / 2.5–4.5° | **Medium**, stick to short bursts |
| 🔴 **ROOKIE**<br>*Better spend some more time at the range.* | ×1.80 | ~2–2.7° / 3.5–6° | **Hard**, full auto only up close... the only safe place is where you are aiming |

<sub>Kick sizes are approximate peaks for lethal weapons, from simulation.</sub>

<a id="install"></a>

## ▌ Installation

Install [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases) first, in `Ready Or Not\ReadyOrNot\Binaries\Win64`. Then get the zip from [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) or [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases).

### Mod Organizer 2

1. Install the [Ready or Not MO2 plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). It is required: it lets UE4SS see mods managed by MO2, and the installer's paths depend on it.
2. In MO2, choose **Install a new mod from an archive**, pick the RoN Black Recoil zip and select a level.
3. Enable the mod and launch the game from MO2.

### Manual

1. Copy the `RoNBlackRecoil` folder from the zip into `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
2. That is VETERAN. For CADET or ROOKIE, copy `niveles\2\nivel.lua` or `niveles\3\nivel.lua` from the zip into `RoNBlackRecoil\Scripts\` and replace the file.

To uninstall, delete the `RoNBlackRecoil` folder.

## ▌ Requirements and compatibility

- [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases).
- Mod Organizer 2 users: the [Ready or Not plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin).
- Tested on Steam build **27084019**.
- Works with [RoN Black](https://github.com/AXC000001/RoN-Black), which is not required.
- Don't combine it with other recoil mods: this one overrides the recoil of the weapon in your hands.
- Multiplayer is untested.

## ▌ For modders

**[SETUP.md](SETUP.md)** explains how to change, test and package the mod, and what each part of the code does (English and Spanish).

All values are in [`RoNBlackRecoil/Scripts/config.lua`](RoNBlackRecoil/Scripts/config.lua) (comments in Spanish). The mod writes the profile it applied to each weapon in `UE4SS.log`.

Build the installer (the zip is created in `dist\`):

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.1.1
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

**RoN Black Recoil** rediseña el retroceso: tu operador está **entrenado** y el arma ya no sube sin parar. Cada disparo sacude la vista **al azar alrededor de tu punto de mira** y regresa. Cuanto más sigas disparando, más grandes los culatazos, hasta un tope.

### Características

- Por parejas se mantiene controlado; en automático o spameando el gatillo se abre. Al pausar, se enfría.
- Desde la cadera se abre mucho más y más rápido que apuntando.
- Pistolas, magnum, subfusiles, fusiles, escopetas y no letales tienen sus propios valores, según el retroceso original de cada arma.
- Al apuntar, ni el modelo del arma ni la sacudida de cámara del juego sacan la mira del centro. Desde la cadera, la sacudida es más suave en las armas más bruscas.
- Solo cambia **tu** arma; la IA no se toca.
- Agachado el culatazo es menor; disparando en movimiento, mayor.
- Los accesorios del arma (boca, empuñadura, culata y demás) cambian el culatazo según sus valores del juego.
- **F7** activa o desactiva el mod en partida. Si choca con otro mod, cambia `tecla` en `config.lua`.

### Niveles

| Nivel | Intensidad | Culatazo apuntando / cadera | Control |
|---|:---:|:---:|---|
| 🔴 **VETERANO** (recomendado)<br>*Sabes manejar armas.* | x1,00 | ~1,1–1,5° / 2–3,5° | **Fácil**, incluso en automático |
| 🟠 **CADETE**<br>*No se te da tan mal.* | x1,35 | ~1,5–2° / 2,5–4,5° | **Medio**, mejor en ráfagas cortas |
| 🔴 **ROOKIE**<br>*Mejor practica un poco más.* | x1,80 | ~2–2,7° / 3,5–6° | **Difícil**, automático solo de cerca... el único lugar seguro es donde apuntas |

<sub>Los tamaños son máximos aproximados en armas letales, según simulación.</sub>

### Instalación

Instala antes [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases) en `Ready Or Not\ReadyOrNot\Binaries\Win64`. El zip se descarga de [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) o de [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases).

**Con Mod Organizer 2**

1. Instala el [plugin de Ready or Not para MO2](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). Es obligatorio: permite que UE4SS vea los mods de MO2, y las rutas del instalador dependen de él.
2. En MO2, elige **Instalar un nuevo mod desde un archivo**, abre el zip de RoN Black Recoil y escoge el nivel.
3. Activa el mod y lanza el juego desde MO2.

**Manual**

1. Copia la carpeta `RoNBlackRecoil` del zip en `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
2. Eso es VETERANO. Para Cadete o Rookie, copia `niveles\2\nivel.lua` o `niveles\3\nivel.lua` del zip en `RoNBlackRecoil\Scripts\` y reemplaza el archivo.

Para desinstalar, borra la carpeta `RoNBlackRecoil`.

### Compatibilidad

Probado en la build de Steam 27084019. Funciona con [RoN Black](https://github.com/AXC000001/RoN-Black), pero no lo necesita. No lo combines con otros mods de retroceso. No probado en multijugador.

</details>
