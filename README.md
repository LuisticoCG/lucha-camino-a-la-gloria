# LUCHA: Camino a la Gloria

RPG de lucha libre por turnos con modo carrera, en pixel art 2D y con identidad mexicana.
Desarrollado por **Luístico Game Studios** con Godot 4 y GDScript.

🎮 **[¡Juégalo en tu navegador!](https://luisticocg.itch.io/lucha-libre-camino-a-la-gloria)**

> Estado: **v1.1**, carrera completa jugable de principio a fin.

![Pantalla de título](docs/screenshots/titulo.png)

## Concepto

Eres **el Último Rey**: un novato del barrio que recibe la máscara negra con corona dorada de su entrenador,
Don Chuy, un excampeón al que le robaron el título hace veinte años. Tu misión es subir desde el
gimnasio del barrio hasta la **Arena Metrópoli** y recuperar la corona en el Campeonato Nacional.

## Qué incluye

- **Creación de personaje:** nombre, estilo de combate (Aéreo, Técnico o Brawler), bando (Técnico o Rudo), colores de máscara y traje, y reparto de puntos.
- **Bandos:** los técnicos tienen a la afición de su lado (+25 % de momentum); los rudos juegan sucio (+10 % de daño). El público aplaude o abuchea según tu bando.
- **Modo carrera** de 12 luchas en 5 arenas, cada una con su historia previa.
- **12 rivales originales** inspirados en arquetipos clásicos de la lucha libre (el galán, el enmascarado de las alas, el vampiro, el profeta, el médico plateado…).
- **5 arenas con ambiente propio:** Gimnasio Don Chuy, Estacionamiento Plaza Las Palmas, Arena del Puerto, Coliseo de la Ciudad y Arena Metrópoli.
- **Combate por turnos** con atributos, tipos de movimiento, aéreos arriesgados, rendiciones, reversiones, momentum y remate.
- **Entrenamiento:** cada victoria da puntos para mejorar atributos, y suben la salud y la stamina.
- **Guardado y carga** automáticos en JSON.
- **Música y sonidos originales** estilo chiptune, con trompetas en terceras como el mariachi: tema de menú, tema de combate, fanfarria de victoria, campana, golpes, conteo y público. Se generan con `tools/generate_audio.py`.
- **Arte 100 % por código:** luchadores, máscaras, público animado, papel picado, luces y cinturón se dibujan con `_draw()`, sin imágenes externas.

| Creación de personaje | Carrera |
|---|---|
| ![Creación](docs/screenshots/creacion.png) | ![Carrera](docs/screenshots/carrera.png) |

| Combate | Arena Metrópoli |
|---|---|
| ![Combate](docs/screenshots/combate.png) | ![Arena Metrópoli](docs/screenshots/arena_metropoli.png) |

![Campeón](docs/screenshots/campeon.png)

## Cómo jugar

1. **Nueva partida** → crea a tu luchador → **¡Subir al ring!**
2. En la carrera lee la historia y pulsa **¡A LUCHAR!**
3. En tu turno elige un movimiento. Cada uno gasta **stamina** (barra azul).
4. Al conectar golpes llenas el **momentum** (barra dorada). Lleno, se activa tu **remate**.
5. Se gana con el **conteo de tres** (Cubrir) o por **rendición**. Cubrir funciona mejor si el rival tiene poca salud.
6. **Descansar** recupera stamina. Los aéreos que fallan te dañan a ti.
7. Después de cada victoria, **Entrenar** reparte tus puntos nuevos.

Pasa el mouse sobre un botón para ver daño, costo y precisión. Presiona **M** para silenciar el audio.

## Arquitectura

```
scripts/
  autoload/game_state.gd   Estado global de la partida y guardado JSON (autoload)
  autoload/audio_manager.gd  Música y efectos de sonido (autoload)
  data/move_library.gd     Catálogo de movimientos
  data/roster.gd           Estilos del jugador y los 12 rivales
  data/career.gd           Arenas, orden de la carrera e historia
  visual/wrestler_sprite.gd  Luchador en pixel art dibujado por código
  visual/arena_view.gd     Arenas, público y ring dibujados por código
  ui/ui_theme.gd           Tema visual (negro, dorado y blanco)
scenes/
  combat/                  CombatManager, fórmulas y la IA del rival
  fighter/                 Estado y animaciones de cada luchador
  main/                    Escena de combate
  ui/                      Título, creación, carrera, final y HUD
tools/balance_sim.gd       Simulador de balance de la carrera
tools/generate_audio.py    Sintetizador de la música y los efectos (Python + numpy)
assets/audio/              Música y efectos generados
```

Decisiones clave:

- **Datos separados del estado:** `FighterData` describe a un luchador; `Fighter` guarda lo que cambia en la pelea.
- **Señales para desacoplar:** `CombatManager` anuncia lo que pasa y la pantalla reacciona. La lógica de combate no conoce la interfaz.
- **Fórmulas puras y estáticas** en `CombatFormulas`, fáciles de probar y balancear.
- **Guardado en JSON** en `user://`, validado al cargar, en lugar de `.tres` (que puede ejecutar código).

## Balance

`tools/balance_sim.gd` juega la carrera completa cientos de veces con IA en ambos lados e imprime
el porcentaje de victoria por lucha y estilo:

```bash
godot --headless --script res://tools/balance_sim.gd
```

La curva apunta a ~80-90 % al inicio y ~50-65 % en el campeonato (la IA juega peor que una persona).

## Cómo ejecutarlo

1. Instala [Godot 4.7](https://godotengine.org/).
2. Clona el repositorio: `git clone https://github.com/LuisticoCG/lucha-camino-a-la-gloria.git`
3. En Godot: **Importar**, selecciona `project.godot` y ejecuta con **F5**.

## Historial de versiones

- **v1.1:** bandos técnico y rudo separados del estilo de combate, música y efectos de sonido.
- **v1.0:** modo carrera completo, creación de personaje, guardado, 12 rivales, 5 arenas y arte por código.
- **v0.2.0:** combate completo (atributos, tipos de movimiento, rendiciones, reversiones, momentum y remate).
- **v0.1.0:** MVP de combate por turnos.

## Sobre el autor

Mi nombre es Luis Castro, ingeniero en Desarrollo de Software. Soy un fan apasionado de la lucha libre,
así que creé este proyecto para practicar desarrollo de videojuegos con algo que me encanta.

Todos los personajes son originales y ficticios. Cualquier parecido con luchadores reales es solo de arquetipo.
