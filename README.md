# AION: Zona Cero

Prototipo 3D de acción, supervivencia y exploración de ciencia ficción para Godot 4 y Android.

## Sistemas incluidos en el prototipo
- Androide controlable en tercera persona con cámara táctil.
- Joystick virtual, salto, sprint, escáner, pulso y disparo de energía.
- Mira central y disparos por raycast que pueden golpear centinelas.
- Compañero flotante NEX que sigue al jugador.
- Centinelas corruptos que persiguen y dañan al jugador.
- Pulso de energía que daña enemigos cercanos.
- Cristales recolectables que recuperan energía.\n- Cajas de suministros de emergencia que restauran vida y energía al acercarse.\n- Puesto industrial ampliado con antena de comunicaciones, balizas ámbar, charcos reflectantes y escombros.
- Vida, energía y contador de cristales.
- Zona de prueba con ruinas, carretera de servicio, barriles, cajas, barricadas, árboles y niebla ambiental.

## Controles Android
- Joystick izquierdo: moverse.
- Deslizar en la mitad derecha: girar la cámara.
- FIRE: disparar.
- SALTO: saltar.
- PULSO: dañar enemigos cercanos.
- CORRER: sprint.
- SCAN: revelar cristales cercanos.

## Teclado
- WASD o flechas: moverse.
- Espacio: saltar.
- E: pulso.
- Shift: correr.
- Q: escanear.
- F: disparar.

## Cómo abrir en Android
El ZIP no se instala como una aplicación Android. Es el paquete de archivos del proyecto.
1. Descarga el ZIP del repositorio.
2. En el administrador de archivos del teléfono, abre Descargas.
3. Toca el ZIP y elige Extraer o Descomprimir.
4. Abre Godot 4.
5. En el explorador de proyectos, toca Importar.
6. Busca la carpeta que acabas de extraer y selecciona el archivo project.godot.
7. Confirma Importar y después abre el proyecto.
8. Pulsa Ejecutar (triángulo) para probarlo.

Si Android pregunta con qué aplicación abrir el ZIP, elige el administrador de archivos o una herramienta de extracción, no el instalador de paquetes APK.

## Estado honesto
Los sistemas descritos están escritos en el repositorio, pero esta versión todavía debe importarse y probarse en Godot Android. Los personajes y escenarios actuales se construyen con geometría 3D básica por código; para llegar a un acabado visual realista necesitaremos modelos 3D, animaciones, texturas PBR, sonidos y optimización específica para el teléfono.
