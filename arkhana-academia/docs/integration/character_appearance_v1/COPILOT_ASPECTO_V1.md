# ARKHANA: La Academia — Aspecto V1 · integración piloto
19/12/2026 · Complemento al GDD V3. No modifica reglas oficiales ni decisiones anteriores.

## Objetivo y límites
Integrar la pantalla **Aspecto** como tercer paso del flujo existente Identidad → Clan → Aspecto → Ficha. Usar la maqueta HTML autónoma y el manifiesto como referencia, sin sustituir el motor Godot/Popochiu ni reconstruir las otras pantallas. Trabajar incrementalmente y no asumir que las rutas de archivos del prototipo coinciden con las del repositorio. 
**Alcance:** piloto Phalantas: tres apariencias completas por sexo, cada una en uniforme y en expedición (12 figuras en seis atlas). Dos atlas base ya están aprobados y se reutilizan del proyecto. Cuatro nuevos atlas son propuestas pendientes de ratificación visual del autor. No instalar nuevas dependencias, no cambiar reglas, no tocar creación de ficha, no alterar diseños previamente aprobados. No expandir a otros clanes hasta aprobar el piloto.
Los atlas son ilustraciones estáticas RGBA; no son sprites animados, máscaras ni capas intercambiables. Las características físicas descritas son etiquetas de la ilustración, no características RPG.

## Decisiones de diseño confirmadas
- Personalización física D: sistema híbrido/limitado por identidad del clan; mantener sexo, clan y aspectos de identidad definidos en la creación. El formato definitivo de las variantes independientes se validará después del piloto.
- Evolución física D: representar heridas, cicatrices y manifestaciones de corrupción persistentes cuando los sistemas de juego correspondientes lo indiquen. No inventar umbrales, reglas de transformación, curación, colores de corrupción ni efectos mecánicos. La representación visual es una consecuencia del estado RPG, no lo contrario.
- Modificación durante el curso B: desde la habitación propia, sin consumir una de las tres visitas diarias. Sin tienda, coste ni moneda. Propuesta a confirmar: permitir cambios cosméticos aprobados (p. ej. peinado y prendas disponibles), no cambiar clan, sexo, tez, rostro base, ojos ni alterar cicatrices o corrupción mediante el editor. No habilitar combinaciones sin recursos definitivos.
- Uniforme académico común, atuendo propio de clan en expediciones. No teñir toda la ilustración. Prohibido el morado en ropa, telas, ojos y rasgos ordinarios.
- Aldaleon: tez morena oscura cálida según diseño aprobado. Portos: igual o más oscura, según diseño aprobado, también en uniforme común, retrato y avatar. No convertir color de piel en modificador, ni permitir que el piloto blanquee las variantes existentes.
- La identidad visual de cada clan va mucho más allá del color: Kali vendas y vestimenta marcial, Orestes sombrero y guantelete característicos, Orfeo cadenas (sin arco). Respetar ADENDA_ARTISTICA_APROBADA.md y los 14 atlas aprobados. Firan sin rasgos animales permanentes inventados. Hire y Auguste no seleccionables.
- Vista de vestimenta no concede objetos, armas, armadura, habilidades, Arkhánicos o bonificaciones. Equipamiento real determinado por el sistema RPG, no por el editor.

## Ficheros y acciones
1. Leer primero `ARKHANA_CONTEXT_INDEX.md`, GDD V3, decisiones posteriores, `.github/copilot-instructions.md`, PROGRESS.md, IMPLEMENTATION_STATUS.md, catálogo de clanes, adenda artística, y código real de creación de personaje. Identificar fuentes de verdad, rutas, nodos, señales, guardado actual, idiomas, estado de vestimenta, emblemas. Si hay incompatibilidad con canon, documentarla y detener esa parte, no inventar.
2. Mantener el ZIP descomprimido en `docs/integration/character_appearance_v1/` (incluye .gdignore para staging). Revisar `ARKHANA_ASPECTO_V1.html` localmente y el manifiesto. Copiar solamente los cuatro WebP nuevos a un directorio artístico de producción coherente con el repositorio. No reemplazar atlas aprobados existentes. Propagar los créditos/licencia de la fuente si se reutiliza el archivo de fuente, o referenciar el existente.
3. Construir un Control Godot acorde a la interfaz establecida: salón original, degradado oscuro, tipografía dorada Cormorant Garamond, emblema del clan, tarjeta con 3 retratos seleccionables, descripción de cabello/ojos/tez, figura a la derecha, dos botones de indumentaria, restablecer, volver y continuar. Sin etiquetas de prototipo en pantalla. El HTML tiene un selector chico/chica para inspeccionar arte; **en el juego real, sexo procede de Identidad y no se cambia desde Aspecto**. Volver conserva elección; cambiar deliberadamente clan/sexo aguas arriba revalida el aspecto. Pestaña Ficha no antes de validar Aspecto.
4. Los atlas tienen 1536×1024, división exacta en dos regiones 768×1024. Chico: Rect2(0,0,768,1024). Chica: Rect2(768,0,768,1024). Cargar mediante AtlasTexture o mecanismo existente; conservar proporción, pies, escala y transparencia, sin deformar ni recortar la cabeza. Las miniaturas pueden usar región superior y encuadre ajustado sobre el retrato existente de cada figura. Validar visualmente al 1280×720 y fullscreen, ajustar a 1920×1080.
5. Conmutar prendas mantiene preset y sexo. Las opciones de preview indican disponibilidad de arte, no inventario. Si falta una combinación, deshabilitar esa opción y mostrar motivo. No renderizar el modelo de otro clan como alternativa. En otros clanes conservar el comportamiento previo, sus diseños y los tonos ya elegidos; no mostrar presets Phalantas. El emblema debe provenir del catálogo existente.
6. Los dos candidatos nuevos requieren aprobación antes de activar en release. Integrar tras un ajuste/flag local de preview o autorizar provisionalmente en entorno dev. No migrar partidas ni modificar ficha hasta verificar el contrato actual de persistencia.
7. Añadir claves al sistema de localización existente (CSV de referencia ES/EN). No endurecer texto codificado en escena. Ayudas emergentes en botones, retratos y atributos descriptivos; no añadir botones ficticios de capas no implementadas. 
8. Registrar avances y resultados reales en PROGRESS.md e IMPLEMENTATION_STATUS.md. Mantener VS0/VS1 y pruebas P0 sin regresión; esta adenda no da por cerradas sus auditorías.

## Contrato de datos propuesto, a adaptar al proyecto 
Ejemplo mínimo lógico, no schema persistente definitivo:
```json
{
  "appearance_profile": {
    "version": 1,
    "base_preset_id": "alt02",
    "cosmetic_preferences": {}
  }
}
```
Clan y sexo se leen de identidad existente, no duplicarlos como campos divergentes. El ID base estable está limitado por catálogo clan/sexo. Antes de guardar valida la disponibilidad y la versión; para partidas previas sin campo utiliza el diseño aprobado existente; no sobrescribir datos desconocidos. No guardar índice visual ni ruta de archivo como identidad. El atuendo que se está viendo pertenece solamente al estado de preview. 
El estado persistente narrativo/mecánico (heridas, corrupción, condiciones) debe proceder de los sistemas existentes. Para aplicar cambios en el dormitorio, usar una operación cosmética explícita que no modifica fecha, visitas, características, inventario ni condiciones. Si estos contratos no existen, deja interfaces/documentación y el marcador PENDIENTE, no inventar sistema de guardado o reglas.

## Próxima fase artística: personalización modular
Los tres presets permiten validar el encuadre y UX, no constituyen todavía edición independiente de peinado, color, ojos o tez. Cuando autor apruebe los diseños, acordar cantidad de opciones por clan/sexo incluyendo restricciones reales; no fijar 4 peinados, 5 colores u otras cantidades como canon. 
Crear capas alineadas por anclajes comunes antes de habilitar edición libre (cuerpo, rostro/ojos, pelo trasero/delantero, uniforme/atuendo, accesorios, marcas narrativas compatibles, orden de profundidad). Paletas controladas por máscara por región/material, no modulación RGB global. La misma identidad debe aparecer en uniforme, expedición, retrato, exploración y combate. Preparar sprites/animaciones más adelante con validación por clan. Si heridas/corrupción necesitan assets propios, definirlos con autor y reglamento antes de producirlos. 
Para el dormitorio, separar claramente cosmética disponible, identidad base inmutable y estado narrativo persistente. No resetear efectos de historia y no consumir visita. No implementar esa pantalla de juego completa en esta tarea.

## Criterios de aceptación
- Flujo Identidad → Clan → Aspecto → Ficha, vuelta sin perder datos; no continuar con preset inválido.
- Phalantas: seis apariencias humanas (3×2); 12 visuales según indumentaria; cambios coherentes entre uniforme y expedición; región del atlas correcta.
- Las tres variantes muestran el emblema, piel y colores según su arte; sin morado; controles y texto legibles.
- Otros clanes conservan todas sus funciones y diseños; Aldaleon/Portos conservan tez aprobada. No seleccionar un clan no permitido.
- Sin cambios de inventario, reglas, habilidades, recursos, visitas ni tiempo debido al preview.
- ES/EN y ayudas emergentes; navegación ratón/teclado.
- Guardado compatible sólo si contrato auditado, migración probada y aprobación; de lo contrario, preview exclusivamente.
- Ejecutar importación y pruebas de regresión existentes, revisión visible 1280×720 y fullscreen, informe honesto PASS/FAIL/NOT RUN.
- No declarar terminado el sistema modular o la evolución física; son fases futuras dependientes de arte y reglas.
