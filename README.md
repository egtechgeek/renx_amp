## Renegade X server template for use with AMP, running on Debian 12+.

## NOTE: Firestorm template is not yet functional.

## Firestorm Linux notes

Linux AMP hosting uses Wine and the `firestorm` client package, the same product tag as the official Firestorm server guide.

The Linux Winescript Download stage currently fetches `https://raw.githubusercontent.com/egtechgeek/renx_amp/refs/heads/main/firestormwinescript.sh`. After Firestorm is merged into AMPTemplates, roll that URL back to `https://raw.githubusercontent.com/egtechgeek/AMPTemplates/refs/heads/main/firestormwinescript.sh`.

Linux Patcher Download is not OneShot, so each update can replace `tapatcher` when Totem Arts publishes a newer binary. `OverwriteExistingFiles` stays true.

Linux uses the `cubecoders/ampbase:wine-stable` image and starts with `xvfb-run`, matching Renegade X and the official Firestorm Linux server command. The default map is `CQ-Phoenix`. The map list uses Firestorm CQ maps from the public client package. The Firestorm winescript installs `xact_x64`, `d3dx9_43`, `d3dcompiler_43`, `d3dx9`, `d3dx11_43`, and `vcrun2022`. `msxml3` is installed before `vcrun2022`. If the Visual C++ 2022 installer fails under Wine, the update continues only when the 64-bit `vcruntime140.dll`, `vcruntime140_1.dll`, and `msvcp140.dll` files are already present. After `dotnet452`, it checks that `Framework64\v4.0.30319\clr.dll` is present and fails the update if that 64-bit .NET runtime is missing.

AMP follows `UDKGame/Logs/Launch.log`. The server starts with `-log -forcelogflush`, and the console uses the same log-tail method as Renegade X. Child-process monitoring matches the Wine `UDK.exe` path so stop tracks the game process. On Linux, `X connection to :N broken` is the virtual display closing.

## Renegade X dedicated server notes

These lines show up on a normal start of the shipped dedicated server. They come from the 2015 UDK game and the map assets. The server still loads the map, ticks, and accepts players.

PhysX damping
  DevPhysics: Actor::setLinearDamping / setAngularDamping: Actor must be dynamic!
  The map calls those functions on static actors. The actors stay static. Gameplay does not use that damping.

Convex cooking
  WARNING: Cooking Convex For Actor ... Please go and set PreCachedPhysScale
  UDK builds collision for a mesh scale that was not stored in the asset. The cook finishes. PreCachedPhysScale can only be set in the mesh package.

CPU skinning
  CPU skinned ... SK_BU_Silo
  The dedicated server has no GPU, so that skeletal mesh is skinned on the CPU. The server does not render it.

Silo trace sockets
  BUILDING ERROR: No Trace2d_X sockets exist in Rx_Building_Silo_Internals_0
  The silo mesh has no radar-trace sockets. The building still spawns.

The same boot also logs missing Manifest.txt, a missing HUD font, Steam client unavailable, and a failed stats API post. Those do not stop the server either.

On Linux, "X connection to :99 broken" is the virtual display closing. The process keeps running after it.
