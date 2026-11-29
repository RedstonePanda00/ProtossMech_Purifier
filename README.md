# Protoss Mech - Test Build

Feel free to download and play, but **please do not upload to the Steam Workshop or share the files directly.** If you want to share it, please send the link of this repository.

**Note before downloading:**
1. This is a test version; updates may be frequent and could change core mechanics.
2. Art assets (textures) may be missing or use placeholders.

**Requirement:**
This mod requires [PandaLib](https://github.com/RedstonePanda00/PandaLib).

Builds require .NET SDK 10 or later and use SDK framework reference assemblies.
Do not reference the game's `System*.dll` or `System.Private.CoreLib.dll`; public
mod types must remain consumable by ordinary `net10.0` projects. Game/engine and
Harmony references keep Copy Local disabled. ProtossMech, GunSmithFramework and
the CE adapter share this configuration.

Future development targets RimWorld 1.7 only. Open the projects in `Source/1.7`
directly in Rider, or build from the repository root:

```powershell
dotnet build Source/1.7/ProtossMech/ProtossMech.csproj
dotnet build Source/1.7/GunSmithFramework.CE/GunSmithFramework.CE.csproj
```

Both projects build their `GunSmithFramework` dependency automatically. Outputs go
to `1.7/Assemblies` and `1.7/CE/Assemblies`; the installed RimWorld 1.7 directory
can be overridden with `-p:RimWorldDir="path"`.
The 1.6 release is frozen; its distribution files remain in `1.6`.
Shared Textures, Sounds and Languages remain at the mod root.
Third-party 1.7 compatibility packs are deferred.

Builds generate their intermediate files under `artifacts/Build/`.
The Judgment Cut End shader definitions are in `1.7/Defs/ShaderDefs/JudgmentEnd.xml`
and reference the GLSL files in `1.7/Shaders/`.

For each 1.7 mod release, increase the numeric `modVersion` in `About/About.xml`
and update `Keyed/ReleaseNotes.xml` in both 1.7 languages. The first launch
records the installed version. Later upgrades show the latest notes once at the
main menu for that local settings profile.
