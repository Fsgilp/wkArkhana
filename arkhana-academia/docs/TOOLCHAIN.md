# Toolchain fijada

| Componente | Versión | Evidencia |
|---|---:|---|
| Godot Standard, Windows x64 | 4.7 estable | [Archivo oficial](https://godotengine.org/download/archive/4.7-stable/), publicado el 18-06-2026 |
| Popochiu | 2.2.1 | [Release oficial](https://github.com/carenalgas/popochiu/releases/tag/v2.2.1); el README oficial asigna 2.2.1 a Godot 4.7 |
| Popochiu ZIP | `popochiu-v2.2.1.zip` | SHA-256 `76603443ad2cf06f777389aaa9d5ab42b6e5f84632fac673302c4417f6202fba` (coincide con la API de releases de GitHub) |
| VS Code Godot Tools | Recomendación | `geequlim.godot-tools`; no está instalada en la lista consultada |

Se eligió Popochiu 2.2.1 aunque existe una release posterior 2.2.2: el README
oficial consultado aún especifica la pareja 4.7 / 2.2.1, y no se dio por
verificada la compatibilidad de 2.2.2 con Godot 4.7.

## Estado de este equipo

- Windows 10 Home x64, PowerShell 5.1.
- Git y VS Code CLI están disponibles.
- Godot no aparece en PATH. Con autorización, se descargó la build portable oficial
  en `tools/.local/godot-4.7/`; no se instaló software del sistema ni se modificó PATH.
- Versión observada: `4.7.stable.official.5b4e0cb0f`. SHA-256 del ZIP:
  `02a5312236f4e0209c78bcb2f52135b1963e6b8888c873c9cee81459e60bcd71`;
  coincide con el digest de GitHub. Firma Authenticode válida de Prehensile Tales B.V.
- El addon 2.2.1 se descargó de la release oficial, se comprobó su hash y se
  extrajo en este proyecto; se conserva `LICENSE`.
- La extensión Godot Tools, las plantillas de exportación y la configuración del
  editor externo no están configuradas; la extensión no aparece instalada.

Godot es autocontenido. Para evitar cambios globales, se puede descargar el ZIP
oficial y ejecutarlo desde una ruta elegida por el usuario. Confirmar la versión
4.7 exacta y sus plantillas antes de exportar.
