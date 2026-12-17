# Localización

La fase jugable está disponible en español e inglés. El español es el idioma
inicial; el selector se encuentra en **Ajustes → Idioma** y la preferencia se
guarda en `user://settings.cfg`.

Las traducciones se registran mediante `TranslationServer` en
`game/systems/game_locale.gd`. Los textos nuevos deben usar `tr("texto fuente")`
y aportar su traducción a ambos idiomas. Mantén las claves completas y estables,
incluidos los signos y acentos, y evita concatenar fragmentos de frases.
