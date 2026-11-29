Especificación Técnica y Arquitectura de Software: RFAF Manager HTML5



El desarrollo de un videojuego de gestión deportiva en entorno web para dispositivos móviles exige combinar un rendimiento de alta velocidad con una mantenibilidad rigurosa del código. Para lograr una experiencia nativa fluida en navegadores móviles sin depender de entornos pesados de compilación, este documento define la especificación técnica completa y la arquitectura de software para la implementación del videojuego RFAF Football Manager Móvil.



1\. Arquitectura del Sistema y Principios de Diseño



La arquitectura del videojuego se articula sobre un modelo Model-View-Controller (MVC) desacoplado, estructurado íntegramente mediante Módulos ECMAScript (ES Modules) nativos. La premisa fundamental del diseño es la separación estricta entre la lógica de simulación matemática (Core Engine) y la interfaz gráfica basada en el Document Object Model (DOM).



// Ejemplo de arquitectura desacoplada: EventBus para comunicación entre Motor y UI

export class EventBus {

&#x20;   constructor() {

&#x20;       this.events = {};

&#x20;   }



&#x20;   on(event, listener) {

&#x20;       if (!this.events\[event]) this.events\[event] = \[];

&#x20;       this.events\[event].push(listener);

&#x20;   }



&#x20;   emit(event, data) {

&#x20;       if (this.events\[event]) {

&#x20;           this.events\[event].forEach(listener => listener(data));

&#x20;       }

&#x20;   }

}



export const globalBus = new EventBus();





Principios Fundamentales



\* Desacoplamiento Estricto: El motor de cálculo (MatchSimulator, YouthAcademy) opera como un módulo puro que recibe estados y retorna nuevos estados. No posee referencias a elementos visuales ni manipulaciones directas de HTML.

\* Comunicación Asíncrona vía EventBus: Todas las mutaciones relevantes del estado del juego emiten eventos a través del patrón Observador (Pub-Sub). La interfaz se suscribe a estos eventos para actualizar la presentación sin bloqueos.

\* Sin Dependencias de Bundlers Obligatorios: El código está diseñado para ejecutarse directamente mediante la especificación ES6 import/export en el navegador, aunque se recomienda el uso de Vite en desarrollo por su servidor HMR (Hot Module Replacement).



2\. Entorno Móvil, PWA y Optimizaciones Web



Para ofrecer una experiencia App-Like indistinguible de una aplicación nativa instalada en iOS o Android, se aplican configuraciones avanzadas a nivel de Viewport, almacenamiento manifest y estilos CSS de última generación.



Configuración del Viewport y Gestos Táctiles



El archivo index.html incorpora directivas estrictas para anular comportamientos no deseados del navegador móvil:



<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">





En la capa de hojas de estilo (CSS), se previene el rebote de desplazamiento (overscroll bounce) y las selecciones de texto accidentales al interactuar con las pestañas o la pizarra táctica:



html, body {

&#x20;   width: 100%;

&#x20;   height: 100dvh;

&#x20;   overflow: hidden;

&#x20;   overscroll-behavior: none;

&#x20;   -webkit-user-select: none;

&#x20;   user-select: none;

&#x20;   -webkit-touch-callout: none;

}





Manifest y Progressive Web App (PWA)



Un archivo manifest.json en la raíz del proyecto permite la instalación directa en la pantalla de inicio del dispositivo:



{

&#x20; "short\_name": "RFAF Manager",

&#x20; "name": "RFAF Football Manager Móvil",

&#x20; "icons": \[

&#x20;   {

&#x20;     "src": "assets/icons/icon-192.png",

&#x20;     "type": "image/png",

&#x20;     "sizes": "192x192"

&#x20;   },

&#x20;   {

&#x20;     "src": "assets/icons/icon-512.png",

&#x20;     "type": "image/png",

&#x20;     "sizes": "512x512"

&#x20;   }

&#x20; ],

&#x20; "start\_url": "./index.html",

&#x20; "background\_color": "#0d1117",

&#x20; "theme\_color": "#1f2937",

&#x20; "display": "standalone",

&#x20; "orientation": "portrait"

}





Un Service Worker básico intercepta las peticiones de recursos estáticos (.json, .js, .css, .svg) para garantizar que el juego funcione con un rendimiento del 100% en modo Offline.



3\. Base de Datos en Ficheros JSON



Toda la base de datos estática y los parámetros del juego se distribuyen en archivos JSON independientes, simulando tablas relacionales en una arquitectura de almacenamiento ligero.



Organización de Archivos JSON



Fichero	Descripción y Estructura

data/leagues\_rfaf.json	Jerarquía de divisiones (División de Honor, 1ª a 5ª Andaluza), indicando ámbito (Autonómico o Provincial) y subgrupos comarcales (ej. Granada Metro 1, Metro 2, Centro, Sur).

data/clubs\_database.json	Registro completo de clubes y filiales (A, B, C), incluyendo identificador único, provincia, división asignada, presupuesto inicial y colores corporativos CSS.

data/name\_generator.json	Listado masivo de nombres y apellidos regionales andaluces para la generación procedimental de futbolistas jóvenes.

data/game\_constants.json	Parámetros de ajuste: escalas de edad F7/F11, rangos salariales, costes de traspaso por nivel y tablas de probabilidad de tarjetas según categoría.



Esquema de Ejemplo: clubs\_database.json



\[

&#x20; {

&#x20;   "id": "reino\_granada\_c",

&#x20;   "name": "Reino de Granada C",

&#x20;   "parent\_club\_id": "reino\_granada\_a",

&#x20;   "province": "Granada",

&#x20;   "division": "5a\_andaluza",

&#x20;   "group": "metropolitana\_1",

&#x20;   "initial\_budget": 1200,

&#x20;   "primary\_color": "#ff0000",

&#x20;   "secondary\_color": "#ffffff"

&#x20; }

]





4\. Estructura de Módulos JavaScript (Core Engine)



El motor lógico se divide en módulos especializados con responsabilidades únicas:



/js/

├── core/

│   ├── GameEngine.js        <- Control del bucle temporal y avance de jornadas

│   ├── MatchSimulator.js    <- Algoritmo de cálculo de partidos

│   ├── YouthAcademy.js      <- Progresión de potencial, envejecimiento y F7/F11

│   ├── TransferMarket.js    <- Sistema de traspasos, salarios y cesiones

│   └── SaveSystem.js        <- Persistencia en IndexedDB / JSON





Especificación de Módulos Clave



MatchSimulator.js



Ejecuta la simulación instantánea de cada encuentro. Compara la media efectiva (OVR\_{efectiva}) de los 11 (o 7) titulares ajustada por cansancio, posición correcta y bonus táctico:



OVR\_{efectiva} = \\sum\_{i=1}^{N} \\left( OVR\_i \\times PenalizaciónPosición \\times \\frac{Moral\_i + Cansancio\_i}{200} \\right)



El motor calcula la probabilidad de gol por intervalos y aplica la frecuencia de tarjetas en función de la categoría de edad asignada en game\_constants.json (probabilidad cercana a cero en Prebenjamín, incrementándose linealmente hasta Sénior).



YouthAcademy.js



Gestiona el ciclo de vida de los futbolistas procedimentales:



1\. Paso de Temporada: Incrementa en +1 la edad de toda la base de datos de jugadores.

2\. Promoción Automática: Reasigna al jugador a la plantilla de la siguiente categoría de edad (ej. de Alevín a Infantil al cumplir 11-12 años).

3\. Generación de Cantera: Crea anualmente entre 5 y 10 niños de 6 a 7 años en la categoría Prebenjamín con atributos visibles iniciales y un atributo potential\_ovr oculto.

4\. Evolución por Potencial: Aplica un crecimiento estocástico de la media (OVR) hacia el Potential\\\_OVR durante los entrenamientos anuales.



SaveSystem.js



Utiliza la librería Dexie.js (wrapper ligero de IndexedDB) para gestionar las partidas guardadas en el navegador del dispositivo:



import Dexie from 'https://unpkg.com/dexie@latest/dist/modern/dexie.mjs';



const db = new Dexie('RFAFManagerDB');

db.version(1).stores({

&#x20;   saves: 'slotId, clubId, currentSeason, timestamp',

&#x20;   players: 'id, clubId, age, category',

&#x20;   standings: 'id, divisionId, season'

});



export class SaveSystem {

&#x20;   static async saveGame(slotId, gameState) {

&#x20;       await db.saves.put({ slotId, ...gameState, timestamp: Date.now() });

&#x20;   }



&#x20;   static async loadGame(slotId) {

&#x20;       return await db.saves.get(slotId);

&#x20;   }

}





5\. Controladores de Interfaz de Usuario (UI Layer)



La presentación visual está gobernada por un enrutador simple (UIManager.js) que intercambia las vistas activas sin recargar la página.



/js/

└── ui/

&#x20;   ├── UIManager.js         <- Router central y escucha de navegación por pestañas

&#x20;   └── views/

&#x20;       ├── SquadView.js     <- Listado de plantilla y fichas de jugadores

&#x20;       ├── TacticView.js    <- Pizarra táctica interactiva (Fútbol 7 y Fútbol 11)

&#x20;       ├── StandingsView.js <- Tablas de clasificación y calendario

&#x20;       ├── MarketView.js    <- Filtros de fichajes, ofertas y cesiones

&#x20;       └── MatchDayView.js  <- Botón de simulación y resumen post-partido





Pizarra Táctica Interactiva (TacticView.js)



Detecta automáticamente si la categoría actual del equipo requiere un esquema de Fútbol 7 (Prebenjamín, Benjamín, Alevín) o Fútbol 11 (Infantil a Sénior). Renderiza en un lienzo SVG o contenedor CSS Grid las posiciones tácticas (ej. 3-2-1 en F7 vs 4-4-2 en F11) permitiendo intercambiar jugadores titulares y suplentes mediante eventos de arrastre táctil (Touch Events).



6\. Rendimiento, Web Workers y Estrategia de Pruebas



Para mantener la respuesta táctil en menos de 16 milisegundos por fotograma (60 FPS):



1\. Simulación Masiva en Web Worker: Al presionar el botón "Simular Jornada", el cálculo de los 50+ partidos simultáneos de las distintas divisiones andaluzas se delega a un hilo secundario mediante un Web Worker (MatchWorker.js). Esto evita que la interfaz principal sufra micro-bloqueos.

2\. Estrategia de Renderizado Virtual: En listas largas (como la tabla de fichajes o la plantilla completa de todas las categorías del club), se aplica Virtual Scrolling o renderizado condicional por fragmentos de DOM (DocumentFragment) para no saturar la memoria del dispositivo móvil.



