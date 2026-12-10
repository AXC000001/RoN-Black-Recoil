# RoN Black Recoil

![RoN Black Recoil](media/portada.png)

Recoil overhaul for **Ready or Not**. Your officer is trained: the muzzle no longer climbs forever. Each shot kicks the view in a random direction around your point of aim, and the kicks grow the longer you keep firing. Requires UE4SS.

**[Download on Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657)**

*Español más abajo.*

## What it does

- **Random kicks** (up, down, sideways and diagonals) that always return to where you were aiming.
- **Sustained fire builds up.** Controlled pairs stay tight; full auto or trigger spam opens up. Pausing cools the weapon down.
- **Hip fire** opens much faster and wider than aiming down sights.
- **Per weapon type** (pistol, magnum, SMG, rifle, shotgun, less-lethal), scaled by each weapon's original recoil. Very high fire rates heat up a bit less per bullet.
- **Sights stay put:** the first-person weapon model no longer drifts upward during bursts.
- **Softer camera shake** on the harshest weapons (LAR Grizzly, Python, M14, Mossberg 590M and others that share their shake).
- **F7** turns the mod on and off in game, to compare with the original.

Only your own weapon is affected. AI recoil is not touched, so it can be used together with [RoN Black](https://github.com/AXC000001/RoN-Black), which is not required. Multiplayer has not been tested.

## Install

Requires [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) (tested with 4.0.0). Install it in `Ready Or Not\ReadyOrNot\Binaries\Win64`.

Download the zip from [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) or from [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases). The zip works both ways: as a FOMOD installer for Mod Organizer 2, or by copying a folder.

| Level | Strength | Kick aiming / hip | Control |
|---|---|---|---|
| 1 – **Veteran**: you know your way around a gun (recommended) | ×1.00 | ~1.1–1.5° / 2–3.5° | Easy, even on full auto |
| 2 – **Cadet**: not half bad | ×1.35 | ~1.5–2° / 2.5–4.5° | Medium, stick to short bursts |
| 3 – **Rookie**: better spend more time at the range | ×1.80 | ~2–2.7° / 3.5–6° | Hard, full auto only up close |

Kick sizes are approximate peaks for lethal weapons, from simulation.

### Mod Organizer 2

1. Install the [Ready or Not MO2 plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). It is required: it lets UE4SS see mods managed by MO2, and the installer's paths depend on it.
2. In MO2, choose **Install a new mod from an archive**, pick the RoN Black Recoil zip and select a level.
3. Enable the mod and launch the game from MO2.

### Manual

1. Copy the `RoNBlackRecoil` folder from the zip into `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
2. That is level 1. For another level, copy `niveles\2\nivel.lua` or `niveles\3\nivel.lua` from the zip into `RoNBlackRecoil\Scripts\` and replace the file.

To uninstall, delete the `RoNBlackRecoil` folder.

## Tuning

All values are in [`RoNBlackRecoil/Scripts/config.lua`](RoNBlackRecoil/Scripts/config.lua) (comments in Spanish). The mod writes the profile it applied to each weapon in `UE4SS.log`.

## Build the installer

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.1.0
```

The zip is created in `dist\`.

## License

GPL-3.0. Ready or Not and its assets belong to VOID Interactive. No game files are included.

---

## Español

Rediseño del retroceso para **Ready or Not**. Tu operador está entrenado: el arma ya no sube sin parar. Cada disparo mueve la vista al azar alrededor del punto al que apuntas, y los culatazos crecen mientras sigas disparando.

- Disparando por parejas se mantiene controlado; en automático o spameando el gatillo se abre. Al pausar, se enfría.
- Desde la cadera se abre mucho más y más rápido que apuntando.
- Cada tipo de arma tiene sus valores, ajustados según su retroceso original.
- El modelo del arma y su mira ya no trepan en las ráfagas.
- **F7** activa o desactiva el mod en partida.

Es compatible con [RoN Black](https://github.com/AXC000001/RoN-Black), pero no lo necesita. No se ha probado en multijugador.

### Instalación

Necesita [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) (probado con 4.0.0), instalado en `Ready Or Not\ReadyOrNot\Binaries\Win64`. El zip se descarga de [Nexus Mods](https://www.nexusmods.com/readyornot/mods/9657) o de [Releases](https://github.com/AXC000001/RoN-Black-Recoil/releases).

| Nivel | Intensidad | Culatazo apuntando / cadera | Control |
|---|---|---|---|
| 1 – **Veterano**: sabes manejar armas (recomendado) | x1,00 | ~1,1–1,5° / 2–3,5° | Fácil, incluso en automático |
| 2 – **Cadete**: no se te da tan mal | x1,35 | ~1,5–2° / 2,5–4,5° | Medio, mejor en ráfagas cortas |
| 3 – **Rookie**: mejor practica un poco más | x1,80 | ~2–2,7° / 3,5–6° | Difícil, automático solo de cerca |

Los tamaños son máximos aproximados en armas letales, según simulación.

**Con Mod Organizer 2**

1. Instala el [plugin de Ready or Not para MO2](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin). Es obligatorio: permite que UE4SS vea los mods de MO2, y las rutas del instalador dependen de él.
2. En MO2, elige **Instalar un nuevo mod desde un archivo**, abre el zip de RoN Black Recoil y escoge el nivel.
3. Activa el mod y lanza el juego desde MO2.

**Manual**

1. Copia la carpeta `RoNBlackRecoil` del zip en `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\`.
2. Eso es el nivel 1. Para otro, copia `niveles\2\nivel.lua` o `niveles\3\nivel.lua` del zip en `RoNBlackRecoil\Scripts\` y reemplaza el archivo.

Para desinstalar, borra la carpeta `RoNBlackRecoil`.
