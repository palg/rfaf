### Especificación Técnica y Documento de Diseño: RFAF Football Manager Móvil

#### 1\. Resumen Ejecutivo del Concepto y Visión del Juego

El proyecto  **RFAF Football Manager Móvil**  es un videojuego de gestión deportiva en formato HTML5 concebido específicamente para dispositivos móviles con pantalla en orientación vertical. El juego traslada la experiencia clásica de un simulador táctico y estratégico de fútbol al entorno del fútbol regional y de cantera andaluz, tomando como marco regulatorio y competitivo la estructura oficial de la Real Federación Andaluza de Fútbol (RFAF).  
A diferencia de los simuladores comerciales centrados exclusivamente en el fútbol profesional de alto nivel, esta propuesta pone el foco en el fútbol modesto y en el ciclo de vida completo del deportista. El jugador asume la dirección técnica y ejecutiva de cualquier club o filial de la geografía andaluza, gestionando el crecimiento de jóvenes promesas desde los 6 años en la categoría Prebenjamín hasta su consolidación en el equipo Sénior o su traspaso en el mercado territorial.  
**Propuesta de Valor Principal** : Ofrecer una experiencia de simulación táctica ágil y profunda donde el desarrollo orgánico de la cantera, la adaptación progresiva entre el Fútbol 7 y el Fútbol 11, y la gestión de presupuestos realistas del fútbol territorial se combinan en una interfaz optimizada para partidas verticales ejecutables con una sola mano.

#### 2\. Arquitectura de Interfaz y Experiencia de Usuario Móvil (UI/UX)

La interfaz del juego está diseñada siguiendo los principios de la arquitectura responsiva  *mobile-first* . La distribución de la pantalla se organiza en tres capas funcionales fijas para garantizar que la navegación sea fluida, intuitiva y manejable mediante el pulgar en pantallas táctiles de cualquier tamaño.

##### Capa Superior de Estado Continuo

La parte superior de la pantalla muestra de forma permanente la información estratégica clave del club. Esta barra de estado permite al usuario monitorizar la salud financiera y el clima anímico de la entidad sin importar en qué submenú se encuentre navegando.

* **Identificador de Entidad y Equipo** : Muestra la denominación oficial del club y el equipo específico seleccionado (por ejemplo,  *Reino de Granada C* ), acompañado del distintivo visual de su división actual.  
* **Balance Financiero en Tiempo Real** : Muestra el presupuesto disponible en euros del club, actualizándose al instante tras cada pago salarial, traspaso o ingreso por inicio de temporada.  
* **Barra de Moral Colectiva** : Indicador visual que mide el estado de ánimo general del vestuario, el cual influye directamente en el rendimiento de los futbolistas durante las simulaciones.

##### Estructura de Navegación por Pestañas

La zona inferior de la pantalla incorpora una barra de navegación fija dividida en cinco secciones principales que permiten alternar entre los distintos módulos del simulador:

1. 📋  **Plantilla** : Panel de gestión integral de los futbolistas divididos por categorías de edad. Permite consultar fichas individuales, asignar dorsales, revisar la forma física y configurar la alineación titular.  
2. 🏟️  **Táctica** : Pizarra táctica interactiva adaptada automáticamente al formato del campo (Fútbol 7 o Fútbol 11). Incluye selectores visuales de formación, asignación de posiciones y tres deslizadores de instrucciones estratégicas.  
3. 📊  **Clasificación** : Centro de información competitiva con la tabla de posiciones en vivo, el histórico de resultados de la jornada, el calendario completo de la temporada y la tabla de máximos goleadores.  
4. 🌟  **Cantera y Fichajes** : Módulo de operaciones de mercado. Integra el listado de jugadores libres provinciales, las propuestas de traspaso enviadas por otros clubes, la gestión de cesiones entre filiales y el reporte de nuevos talentos incorporados a Prebenjamín.  
5. ⚽  **Día de Partido** : Botón de acción principal que desencadena la simulación de la siguiente jornada y da paso a la pantalla de resumen post-partido.

#### 3\. Sistema de Ligas y Competiciones de la RFAF

El modelo de competición reproduce la pirámide de ligas oficial de la Real Federación Andaluza de Fútbol, estructurando los torneos entre el ámbito autonómico andaluz y la gestión provincial descentralizada a través de sus ocho delegaciones territoriales (Almería, Cádiz, Córdoba, Granada, Huelva, Jaén, Málaga y Sevilla).

##### Estructura de la Pirámide de Ligas

Las competiciones se organizan en seis niveles jerárquicos conectados mediante un sistema directo de ascensos y descensos al término de cada temporada regular. La siguiente tabla detalla la distribución de estas categorías:  
Nivel Jerárquico,Denominación Oficial,Ámbito Geográfico,Categorías Admitidas,Estructura de Grupos  
Nivel 1,División de Honor Andaluza,Autonómico (Toda Andalucía),Infantil a Sénior,Grupo único autonómico  
Nivel 2,Primera Andaluza,Autonómico (Toda Andalucía),Infantil a Sénior,Grupos territoriales andaluces  
Nivel 3,Segunda Andaluza,Provincial,Prebenjamín a Sénior,Grupo único por provincia  
Nivel 4,Tercera Andaluza,Provincial,Prebenjamín a Sénior,Subgrupos provinciales  
Nivel 5,Cuarta Andaluza,Provincial / Comarcal,Prebenjamín a Sénior,Subgrupos por comarcas  
Nivel 6,Quinta Andaluza,Comarcal / Local,Prebenjamín a Sénior,"Grupos comarcales (ej. Metro, Centro, Sur)"

##### Desglose Geográfico Comarcal (Ejemplo Delegación de Granada)

Para reflejar la proximidad geográfica y reducir los costes de desplazamiento en el fútbol base y modesto, la Quinta Andaluza en provincias con elevado número de inscritos (como Granada) se divide en tres grupos locales independientes:

* **Quinta Andaluza \- Grupo Metropolitano** : Agrupa a los equipos de Granada capital y su cinturón urbano (subdividido en Metro 1 y Metro 2 según la cantidad de inscritos).  
* **Quinta Andaluza \- Grupo Centro** : Reúne a los conjuntos de las comarcas interiores y la vega granadina.  
* **Quinta Andaluza \- Grupo Sur** : Integra a los clubes de la Costa Tropical y las comarcas meridionales.

##### Elección Libre de Clubes y Estructura de Filiales

Al iniciar una nueva partida, el jugador puede elegir libremente cualquier entidad o filial registrado en la federación ( **Equipo A, Equipo B o Equipo C** ). Asumir el mando de un equipo filial como el  *Reino de Granada C*  o el  *C.D. Utrera B*  en Quinta Andaluza supone competir con un presupuesto modesto, pero otorga la ventaja competitiva de recibir jugadores cedidos desde el primer equipo para potenciar la plantilla.

#### 4\. Motor de Cantera, Desarrollo y Atributos de Jugadores

El desarrollo de los futbolistas combina atributos simplificados para mantener la agilidad de la interfaz con un sistema profundo de progresión basado en el envejecimiento anual automático y el desarrollo por potencial oculto.

##### Atributos Fundamentales del Jugador

Cada jugador generado por el sistema cuenta con cinco parámetros visibles y un indicador clave oculto:

* **Media General (OVR)** : Puntuación numérica entre 1 y 99 que define la habilidad global del futbolista en su puesto.  
* **Posición Natural** : Clasificación del jugador en una de las cuatro posiciones principales: Portero (POR), Defensa (DEF), Centrocampista (MED) o Delantero (DEL).  
* **Edad Cronológica** : Edad exacta en años, que determina de forma estricta la categoría en la que debe competir.  
* **Cansancio / Forma Física** : Porcentaje de energía disponible que disminuye tras los partidos y se recupera con el descanso intersemanal.  
* **Moral Individual** : Nivel de satisfacción del jugador, influido por los minutos disputados, los resultados del equipo y su situación contractual.  
* **Potencial Oculto (Hidden OVR)** : Parámetro interno que marca el límite máximo de Media General al que el futbolista puede aspirar durante su carrera.

##### Rangos de Edad y Categorías Federativas

La progresión por edad sigue de forma estricta los tramos reglamentarios de la RFAF, estableciendo el traspaso automático de los jugadores al equipo de la siguiente categoría al finalizar la temporada:  
\[Prebenjamín: 6-7 años\] ──\> \[Benjamín: 8-9 años\] ──\> \[Alevín: 10-11 años\]  
                                                                │  
                                            (Salto a F11) ──────┘  
                                                                ▼  
\[Sénior: 19+ años\] \<── \[Juvenil: 16-18 años\] \<── \[Cadete: 13-15 años\] \<── \[Infantil: 11-12 años\]

1. **Prebenjamín (6 y 7 años)** : Modalidad Fútbol 7\. Entrada de los niños a la cantera del club.  
2. **Benjamín (8 y 9 años)** : Modalidad Fútbol 7\. Etapa inicial de aprendizaje y desarrollo técnico.  
3. **Alevín (10 y 11 años)** : Modalidad Fútbol 7\. Cierre de la fase de formación en campo reducido.  
4. **Infantil (11 y 12 años)** : Modalidad Fútbol 11\. Transición crítica al campo grande y expansión de la plantilla titular.  
5. **Cadete (13, 14 y 15 años)** : Modalidad Fútbol 11\. Consolidación de conceptos tácticos y crecimiento físico.  
6. **Juvenil (16, 17 y 18 años)** : Modalidad Fútbol 11\. Última etapa formativa previa al fútbol de categoría absoluta.  
7. **Sénior (19 años o más)** : Modalidad Fútbol 11\. Rendimiento máximo, gestión salarial y traspasos profesionales.

##### Generación de Talentos y Progresión Anual

Al comienzo de cada ejercicio, la cantera del club genera de forma automática entre 5 y 10 nuevos niños de 6 y 7 años que se incorporan a la plantilla Prebenjamín con nombres procedimentales, medias acordes al nivel de la entidad y potenciales ocultos heterogéneos.  
El crecimiento anual de la Media General (OVR) se rige por la siguiente relación de progresión:  
\$\$\\Delta \\text{OVR} \= f(\\text{Potencial Oculto} \- \\text{OVR Actual}, \\text{Edad}, \\text{Nivel del Cuerpo Técnico})\$\$  
Los futbolistas experimentan incrementos notables en su media entre los 6 y los 22 años siempre que dispongan de minutos y un cuerpo técnico cualificado. Entre los 23 y los 27 años alcanzan su meseta de rendimiento, iniciando un declive físico paulatino a partir de los 31 años.

#### 5\. Modelo Táctico, Formaciones y Transición F7 a F11

El motor táctico adapta automáticamente la disposición del equipo según la categoría en la que compite el club, diferenciando claramente entre el Fútbol 7 de campo reducido y el Fútbol 11 de campo reglamentario.

##### Formaciones Disponibles por Modalidad

El manager dispone de esquemas tácticos específicos diseñados para optimizar la ocupación del espacio en cada terreno de juego:

###### *Formaciones de Fútbol 7 (Prebenjamín, Benjamín y Alevín)*

* **3-2-1** : Esquema defensivo y ordenado. Ofrece máxima seguridad atrás con tres defensas fijos, dos mediocentros de contención y un delantero de referencia.  
* **3-1-2** : Apuesta de presión alta. Utiliza un pivote organizador en el medio y dos puntas para finalizar con rapidez.  
* **2-3-1** : Estilo asociativo y de posesión. Dispone dos defensas centrales y tres centrocampistas para adueñarse del balón y atacar por bandas.  
* **2-2-2** : Dibujo simétrico de transiciones rápidas. Divide al equipo en dos bloques definidos de contención y ataque.

###### *Formaciones de Fútbol 11 (Infantil, Cadete, Juvenil y Sénior)*

* **4-4-2** : El esquema tradicional más equilibrado y accesible para cualquier plantilla.  
* **4-3-3** : Dibujo de vocación ofensiva que busca generar superioridad por bandas con extremos natos.  
* **4-2-3-1** : Estructura de control que combina un doble pivote defensivo con una línea de mediapuntas creativos.  
* **3-5-2** : Sistema de tres centrales con dos carrileros de amplio recorrido.  
* **5-3-2** : Planteamiento ultradefensivo orientado a replegar el equipo y salir al contraataque.

##### Parámetros Tácticos y Penalización por Demarcación

El rendimiento del equipo durante los partidos depende de la posición en la que se ubique a cada jugador y de tres selectores tácticos globales:  
Selector Táctico,Opciones Configurables,Impacto en la Simulación  
Mentalidad,Defensiva / Equilibrada / Ofensiva / Ataque Total,Ajusta el volumen de llegadas al área contraria y el riesgo defensivo.  
Estilo de Pase,En Corto (Posesión) / Directo (Balón Largo),Determina la precisión del juego según la calidad media de los medios.  
Presión,Baja (Esperar en Campo Propio) / Alta (Asfixia Rival),Aumenta las recuperaciones de balón a costa de acelerar el cansancio.  
**Penalización por Posición Incorrecta** : Si un futbolista es alineado fuera de su demarcación natural (por ejemplo, colocar a un Delantero en la posición de Defensa Central), su Media General (OVR) efectiva sufre una penalización automática del  **30%**  en los cálculos de la simulación.

#### 6\. Economía del Club y Mecánica del Mercado de Fichajes

El modelo económico del simulador se fundamenta en la asignación de un  **presupuesto directo por temporada** , simplificando la gestión financiera para centrar el foco en el mercado de fichajes y la masa salarial ajustada al fútbol modesto.

##### Presupuestos por Categoría de Liga

Al inicio de cada temporada, la entidad recibe una partida económica en función del nivel competitivo en el que se encuentre:

* **Quinta Andaluza** : Presupuestos modestos orientados al fútbol local (rango entre 500 € y 1.000 € por temporada).  
* **Primera Andaluza / División de Honor** : Presupuestos de mayor alcance territorial (rango entre 15.000 € y 30.000 € por temporada).

##### Operaciones de Mercado y Escala de Traspasos

El mercado permanece abierto en dos periodos:  **Pretemporada (Verano)**  y  **Mercado de Invierno** . Los valores de compra y los salarios se adaptan a la categoría correspondiente:  
\[5ª Andaluza: 10 € \- 50 € por traspaso\] ──\> \[1ª Andaluza: 1.500 € \- 2.500 € por traspaso\]

###### *Sistema de Cesiones entre Club Matriz y Filiales*

Los clubes que cuentan con equipos filiales en su estructura ( **Reino de Granada A, B y C** ) pueden realizar  **cesiones directas sin coste de traspaso** . El equipo A puede ceder promesas al equipo C para que acumulen minutos y desarrollen su potencial oculto, mientras que el equipo C puede solicitar futbolistas del equipo A para reforzar puestos clave durante la competición.

#### 7\. Motor de Partido, Algoritmo de Simulación y Sistema Disciplinario

El motor de simulación ejecuta un cálculo matemático instantáneo al pulsar el botón  **"Simular Partido"** , procesando las métricas de ambos conjuntos para generar el marcador, la lista de goleadores y el acta de sanciones del encuentro.

##### Algoritmo de Simulación de Encuentros

El simulador evalúa las siguientes variables ponderadas para determinar el resultado:

1. **Fuerza Efectiva de la Alineación (**  **\$\\text{OVR}\_{\\text{efectivo}}**\$  **)** : Suma de la media de los jugadores titulares tras aplicar los coeficientes de cansancio y penalización por posición.  
2. **Enfrentamiento Táctico** : Comparación entre los estilos de ambos managers (por ejemplo, una táctica de  *Ataque Total*  frente a un repliegue en  *5-3-2*  genera un choque con alto número de ocasiones pero expuesto a contragolpes).  
3. **Factor Campo** : Bonificación del 5% sobre el rendimiento global del equipo local.

##### Sistema Disciplinario Adaptado por Edad

Uno de los detalles de mayor realismo en el juego es la adaptación de la frecuencia de tarjetas amarillas y rojas según el rango de edad de la categoría, imitando el criterio pedagógico del arbitraje en el fútbol base:  
\[Prebenjamín / Benjamín: \~0% Tarjetas\] ──\> \[Infantil / Cadete: Frecuencia Moderada\] ──\> \[Sénior: Frecuencia Estándar\]

* **Prebenjamín y Benjamín** : Probabilidad de amonestación o expulsión cercana al cero (\~0%). El simulador refleja un entorno educativo sin sanciones disciplinarias de importancia.  
* **Alevín e Infantil** : Aparición eventual de tarjetas amarillas por lances del juego.  
* **Cadete y Juvenil** : Incremento paulatino del rigor arbitral e intensidad competitiva.  
* **Sénior** : Aplicación completa del reglamento disciplinario con tarjetas amarillas, rojas y acumulación de sanciones para jornadas posteriores.

#### 8\. Especificaciones Técnicas de Desarrollo en HTML5

Para asegurar una ejecución óptima en navegadores web móviles sin necesidad de instalar aplicaciones nativas, el proyecto se desarrollará bajo una arquitectura ligera e independiente.

##### Pilares Tecnológicos

* **HTML5** : Estructura semántica de menús, pestañas y componentes táctiles.  
* **CSS3 (Flexbox & Grid)** : Diseño responsivo adaptado a pantallas móviles verticales con soporte para temas visuales.  
* **JavaScript (ES6+)** : Lógica pura estructurada en módulos independientes (Gestor de Jugadores, Simulador de Partidos, Motor Económico y Controlador de UI).  
* **Storage API** : Persistencia de partidas mediante localStorage para guardar y cargar progresos de forma instantánea.

##### Flujo Principal del Bucle de Juego ( *Core Game Loop* )

El siguiente diagrama detalla la secuencia lógica que sigue el simulador desde el inicio de la temporada hasta la resolución de las jornadas:  
┌─────────────────────────────────────────────────────────────────┐  
│                    Inicio de Temporada                          │  
│  \- Asignación de Presupuesto según División                    │  
│  \- Promoción Automática de Edad (+1 Año a Jugadores)            │  
│  \- Generación de Cantera en Prebenjamín (5-10 niños)            │  
└────────────────────────────────────────┬────────────────────────┘  
                                         │  
                                         ▼  
┌─────────────────────────────────────────────────────────────────┐  
│                     Gestión Semanal del Club                    │  
│  \- Ajustes de Alineación y Táctica (F7 / F11)                   │  
│  \- Negociación de Fichajes y Cesiones con Filiales              │  
│  \- Gestión del Entrenamiento y Salud Física                     │  
└────────────────────────────────────────┬────────────────────────┘  
                                         │  
                                         ▼  
┌─────────────────────────────────────────────────────────────────┐  
│                    Simulación de la Jornada                     │  
│  \- Pulsación del Botón "Simular Partido"                        │  
│  \- Cálculo de OVR Efectivo, Estilos Tácticos y Tarjetas por Edad │  
│  \- Generación de Marcador, Goleadores y Clasificación           │  
└────────────────────────────────────────┬────────────────────────┘  
                                         │  
                                         ▼  
┌─────────────────────────────────────────────────────────────────┐  
│                      Fin de Temporada                           │  
│  \- Evaluación de Ascensos / Descensos de Categoría              │  
│  \- Balance Financiero y Renovación de Contratos                 │  
└─────────────────────────────────────────────────────────────────┘

Este documento constituye la especificación completa y detallada para abordar el desarrollo e implementación del prototipo del juego.  
