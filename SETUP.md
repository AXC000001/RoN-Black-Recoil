# Modding RoN Black Recoil

How to change the mod, test it and package it. *[Español más abajo](#español).*

## What you need

| Tool | For |
|---|---|
| Ready or Not (Steam) | Tested on build 27084019 |
| [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases) | Runs the Lua scripts |
| Any text editor | Everything is plain text, nothing to compile |
| [PowerShell 7](https://github.com/PowerShell/PowerShell) on Windows | Only to build the zip |
| Python 3 with Pillow | Only to redraw the cover and the figures |
| [MO2](https://www.modorganizer.org/) + [Ready or Not plugin](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin) | Optional |

## Files

| File | What it does |
|---|---|
| `RoNBlackRecoil/enabled.txt` | Tells UE4SS to load the mod |
| `RoNBlackRecoil/Scripts/main.lua` | All the logic |
| `RoNBlackRecoil/Scripts/config.lua` | Values you can tune |
| `RoNBlackRecoil/Scripts/nivel.lua` | Intensity multiplier (a single number) |
| `tools/build-fomod.ps1` | Builds the zip with the FOMOD installer and the three levels |
| `tools/portada.py`, `tools/figuras.py` | Draw the cover and the description figures in `media/` (Python 3 with Pillow) |

Code comments and names are in Spanish. The glossary below helps.

## How `main.lua` works

| Function | What it does |
|---|---|
| `jugadorLocal` | Finds your own character |
| `perfilDe` ("profile of") | Picks the weapon category and scales it by the weapon's original recoil |
| `anularVanilla` ("cancel vanilla") | Saves the weapon's recoil values, then zeroes them |
| `ajustarAngulo` | Removes the per-shot tilt of the weapon model while aiming |
| `restaurarVanilla` | Puts the original values back (toggle key) |
| `factorAccesorios` | Multiplies the kick by the recoil values of the fitted attachments |
| `factorPostura` | Less kick crouched, more while moving |
| `aquietarModelo` / `vaciarModelo` | Keep the weapon model still while aiming, so the sights stay centred |
| `aquietarAnimacion` / `restaurarMontajes` | Mute the arm fire animation while aiming, per category or weapon |
| `suavizarSacudida` / `restaurarSacudidas` | Softens and restores the camera shake; while aiming, sets the tilt and FOV pulse |
| `pulsoLadeo` | Makes each shot tilt once and come back, as long as the time to the next shot |
| `sacudidaRafaga` | Starts a new shake on every full-auto shot while aiming |
| `culatazo` ("kick") | Picks one of 8 directions and a strength, and adds heat |
| `alDisparar` ("on fire") | Runs on every shot of your equipped weapon |
| `cadaPaso` ("every step") | Runs every 8 ms: cools down and moves the camera |

The flow:

1. A hook on `/Script/ReadyOrNot.BaseMagazineWeapon:Server_OnFire` reports each shot (`OnFire` is hooked too, as a backup).
2. `culatazo` sets a target offset: `radius = minimo + (limit - minimo) * heat`, where the limit is `apuntar` or `cadera`.
3. The weapon in your hands is set up again only when you switch it, start or stop aiming, and every 0.25 s.
4. `cadaPaso` moves the camera towards that target and lets it fall back to zero. Only the difference is added, so your mouse keeps working and the view ends where you were aiming.

## Tuning (`config.lua`)

One row per category: `pistola`, `magnum`, `subfusil` (SMG), `fusil` (rifle), `escopeta` (shotgun), `noLetal` (less-lethal).

| Value | Meaning |
|---|---|
| `minimo` | Kick radius of the first shot, in degrees |
| `apuntar` / `cadera` | Radius limit aiming / from the hip |
| `calor` / `calorCad` | Heat added per shot (0 to 1), aiming / hip |
| `enfria` | Heat lost per second |
| `referencia` | "Normal" original recoil of the category |
| `potencia` | Lowest and highest multiplier from the weapon's power |

Other settings:

| Setting | Meaning |
|---|---|
| `tecla` | Toggle key, such as `F7`, `NUM_ZERO` or `CTRL+F7`; an unknown name falls back to F7 |
| `accesorios`, `limiteAccesorios` | Whether attachments count, and the lowest and highest total multiplier |
| `postura`, `agachado`, `enMovimiento`, `velocidadPlena` | Stance multipliers; `velocidadPlena` is the speed (cm/s) at which movement counts fully |
| `depurar` | `true` logs the stance used on every shot |
| `porNombre` | Forces a category for weapons whose class name contains the text |
| `intervaloNormal`, `calorMinimoPorCadencia` | Make very fast guns heat up less per bullet |
| `sacudida` | Camera shake scale by shake class name, without `_C` (1.0 = original) |
| `velocidadGolpe` / `velocidadRetorno` | How snappy the kick and the return are |
| `inclinacionApuntando` | Weapon model tilt while aiming (0 = none, 1 = original) |
| `modeloQuietoApuntando` | `true` keeps the weapon model and the game's camera shake from moving the sights while aiming |
| `potenciaPorNombre` | Fixed power for weapons whose original recoil doesn't match their calibre |
| `efectosPorCategoria` | Fixed strength of the tilt and FOV pulse while aiming for a whole category (pistols: 1.00 = 9 mm) |
| `efectosPorNombre` | Fixed strength of the tilt and FOV pulse while aiming for a weapon, without changing its kick |
| `ladeoApuntando` | Sideways tilt of the view while aiming, per category. Each shot tilts once to one side and back, alternating sides |
| `duracionSacudida`, `salidaSacudida` | Shake length and return time used by every weapon while aiming |
| `zoomApuntando`, `zoomApuntandoCategoria` | Zoom pulse while aiming, the same for every weapon, and per category |
| `sacudidaPorCalor` | How much those two grow at full heat |
| `sacudidaRafaga` | Strength of the extra shake started on every full-auto shot while aiming |
| `animacionQuieta` | Categories (or parts of a weapon name, which win over the category) whose arm fire animation is muted while aiming, and how strongly |
| `quitarVanilla` | `false` keeps the game's recoil and adds the kicks on top |

## Test your changes

1. Edit the files of the installed copy:
   - Manual install: `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\RoNBlackRecoil\`
   - MO2: `<your MO2 instance>\mods\RoN Black Recoil\Binaries\Win64\ue4ss\Mods\RoNBlackRecoil\`
2. Restart the game and go to the shooting range.
3. Press **F7** (or your own key) to compare with vanilla.
4. Check `Binaries\Win64\ue4ss\UE4SS.log` for `[RoNBlackRecoil]` lines:
   - `cargado` (loaded) shows the intensity.
   - `perfil:` (profile) shows the weapon class, category and limits.
   - `accesorios:` (attachments) shows the multipliers found on the weapon.
   - `error` shows what failed.

## Build the zip

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.3.0
```

The result is in `dist\`. The level names, descriptions and multipliers are at the top of `build-fomod.ps1`; if you change them, update the README too.

## Things that are easy to get wrong

- `Server_OnFire` also fires when you pull the trigger on an **empty magazine**. The mod notes the ammo on the previous step; reading it inside the hook would lose the last bullet.
- Zeroing only `RecoilMultiplierPitch/Yaw` **does not stop the climb**. `RecoilPattern`, `FirstShotRecoil` and `PendingRecoil` are needed too.
- The weapon model climbing is `RecoilRotationBuildup.Roll`: in model space, roll lifts the muzzle.
- Read `RecoilPattern` **before** zeroing it: the weapon's power comes from it.
- Change values on the weapon in your hands, not on class defaults, so other mods and the AI are not affected. Camera shake is the exception, and it is restored with F7.

## License

GPL-3.0: if you share a modified version, keep the license, credit the original and publish your source.

---

<a id="español"></a>

# Modear RoN Black Recoil

Cómo cambiar el mod, probarlo y empaquetarlo.

## Qué necesitas

- Ready or Not de Steam (probado en la build 27084019).
- [UE4SS 4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases), que ejecuta los scripts Lua.
- Un editor de texto. Todo es texto plano; no se compila nada.
- [PowerShell 7](https://github.com/PowerShell/PowerShell) en Windows, solo para armar el zip. Para redibujar la portada y las figuras, Python 3 con Pillow.
- Opcional: [MO2](https://www.modorganizer.org/) con el [plugin de Ready or Not](https://github.com/AXC000001/Ready-or-Not-MO2-Plugin).

## Archivos

| Archivo | Qué hace |
|---|---|
| `RoNBlackRecoil/enabled.txt` | Le dice a UE4SS que cargue el mod |
| `RoNBlackRecoil/Scripts/main.lua` | Toda la lógica |
| `RoNBlackRecoil/Scripts/config.lua` | Los valores que puedes ajustar |
| `RoNBlackRecoil/Scripts/nivel.lua` | Multiplicador de intensidad (un solo número) |
| `tools/build-fomod.ps1` | Arma el zip con el instalador FOMOD y los tres niveles |
| `tools/portada.py`, `tools/figuras.py` | Dibujan la portada y las figuras de la descripción en `media/` (Python 3 con Pillow) |

## Cómo funciona `main.lua`

| Función | Qué hace |
|---|---|
| `jugadorLocal` | Encuentra tu personaje |
| `perfilDe` | Elige la categoría del arma y la escala según su retroceso original |
| `anularVanilla` | Guarda los valores de retroceso del arma y los pone a cero |
| `ajustarAngulo` | Quita la inclinación del modelo del arma al apuntar |
| `restaurarVanilla` | Devuelve los valores originales (tecla de activar) |
| `factorAccesorios` | Multiplica el culatazo por los valores de retroceso de los accesorios puestos |
| `factorPostura` | Menos culatazo agachado, más en movimiento |
| `aquietarModelo` / `vaciarModelo` | Dejan quieto el modelo del arma al apuntar, para que la mira no se mueva |
| `aquietarAnimacion` / `restaurarMontajes` | Frenan la animación de disparo de los brazos al apuntar, por categoría o por arma |
| `suavizarSacudida` / `restaurarSacudidas` | Suaviza y restaura la sacudida de cámara; al apuntar, fija el ladeo y el pulso de zoom |
| `pulsoLadeo` | Hace que cada disparo ladee una vez y vuelva, en lo que tarda el siguiente |
| `sacudidaRafaga` | Lanza una sacudida nueva en cada disparo en automático al apuntar |
| `culatazo` | Elige una de 8 direcciones y una fuerza, y sube el calor |
| `alDisparar` | Corre en cada disparo de tu arma en mano |
| `cadaPaso` | Corre cada 8 ms: enfría y mueve la cámara |

El recorrido:

1. Un hook en `/Script/ReadyOrNot.BaseMagazineWeapon:Server_OnFire` avisa de cada disparo (también se engancha `OnFire`, de respaldo).
2. `culatazo` fija un desvío objetivo: `radio = minimo + (tope - minimo) * calor`, donde el tope es `apuntar` o `cadera`.
3. El arma en mano solo se vuelve a preparar al cambiarla, al apuntar o dejar de hacerlo, y cada 0,25 s.
4. `cadaPaso` mueve la cámara hacia ese objetivo y lo deja volver a cero. Solo suma la diferencia, así que el ratón sigue funcionando y la vista termina donde apuntabas.

## Ajustes (`config.lua`)

Cada valor está explicado en los comentarios del propio archivo. Hay una fila por categoría (`pistola`, `magnum`, `subfusil`, `fusil`, `escopeta`, `lanzagranadas`, `noLetal`), y además `tecla`, los accesorios, la postura, `depurar`, `porNombre`, la cadencia, la sacudida de cámara, la velocidad del golpe y del retorno, `inclinacionApuntando`, `modeloQuietoApuntando`, `potenciaPorNombre`, `efectosPorCategoria` y `efectosPorNombre` (fuerza del ladeo y del zoom: las pistolas van por calibre), `ladeoApuntando`, `duracionSacudida` y `salidaSacudida`, `zoomApuntando` y `zoomApuntandoCategoria`, `sacudidaPorCalor`, `sacudidaRafaga`, `animacionQuieta` (también por nombre de arma) y `quitarVanilla`. En `sacudida` se usa el nombre de la clase de sacudida sin `_C`.

## Probar tus cambios

1. Edita la copia instalada:
   - Manual: `Ready Or Not\ReadyOrNot\Binaries\Win64\ue4ss\Mods\RoNBlackRecoil\`
   - MO2: `<tu instancia de MO2>\mods\RoN Black Recoil\Binaries\Win64\ue4ss\Mods\RoNBlackRecoil\`
2. Reinicia el juego y ve al campo de tiro.
3. Pulsa **F7** (o tu tecla) para comparar con el original.
4. Busca las líneas `[RoNBlackRecoil]` en `Binaries\Win64\ue4ss\UE4SS.log`: `cargado` muestra la intensidad, `perfil:` la clase del arma, su categoría y sus topes, `accesorios:` los multiplicadores encontrados, y `error` lo que falló.

## Armar el zip

```powershell
pwsh -File tools\build-fomod.ps1 -Version 0.3.0
```

El resultado queda en `dist\`. Los nombres, descripciones y multiplicadores de los niveles están al principio de `build-fomod.ps1`; si los cambias, actualiza también el README.

## Errores fáciles de cometer

- `Server_OnFire` también salta al apretar el gatillo con el **cargador vacío**. El mod anota las balas en el paso anterior; leerlas dentro del hook haría perder la última bala.
- Poner a cero solo `RecoilMultiplierPitch/Yaw` **no quita la subida**. Hacen falta además `RecoilPattern`, `FirstShotRecoil` y `PendingRecoil`.
- El modelo del arma trepa por `RecoilRotationBuildup.Roll`: en el espacio del modelo, Roll levanta el cañón.
- Lee `RecoilPattern` **antes** de ponerlo a cero: de ahí sale la potencia del arma.
- Cambia valores en el arma que tienes en la mano, no en los de la clase, para no afectar a otros mods ni a la IA. La sacudida de cámara es la excepción, y F7 la restaura.

## Licencia

GPL-3.0: si compartes una versión modificada, mantén la licencia, da crédito al original y publica tu código.
