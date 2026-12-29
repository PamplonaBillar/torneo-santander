// ============================================================
//  MARCA DEL ESTABLECIMIENTO · Club Deportivo Santander
//  Cambia aquí el nombre, textos, logo y colores del club.
//  El resto de la aplicación (index.html) es igual para todos.
// ============================================================
window.MARCA = {
  club: "Club Deportivo Santander",
  corto: "Santander",
  clubCorto: "Club Santander",
  tipo: "Club Deportivo",
  ciudad: "Pamplona",
  razon: "Club Deportivo Santander Pamplona S.A.S.",
  direccion: "Cra. 6 # 5-87, Barrio Centro · Pamplona, Norte de Santander",
  sede: "Club Deportivo Santander · Cra. 6 # 5-87, Centro",
  escudo: "escudo-pamplona.png",

  torneo: "Torneo Relámpago",
  anio: "",                                // ej.: "2027" si quieres que aparezca el año
  subtitulo: "Selección de Billar · Billar a tres bandas",
  invitacion: "El Club Deportivo Santander invita a todos los deportistas a su torneo relámpago de billar a tres bandas: inscripción, sorteo de grupos, resultados en vivo y cuadro final.",

  // Reglamento: nota especial y frase de cierre
  nota: "Más que un torneo, es un espacio para compartir en familia, fortalecer la amistad y vivir el deporte con respeto y buen ambiente. El Club Deportivo Santander lo organiza con cariño para todos los que hacen parte de esta gran familia del billar.",
  cierre: "¡Que gane el mejor y que el billar nos siga uniendo! 🎱",
  lema: "Pamplona · desde 1930",

  // Imágenes (súbelas al repositorio junto a index.html)
  logo: "logo-santander.png",
  logoGrande: "santander-grande.png",
  portada: "portada.jpg",
  portadaAlt: "Mesa de billar del Club Deportivo Santander",
  portadaPos: "center 54%",               // qué parte de la foto se ve (arriba 0% · abajo 100%)

  // Colores de la bandera de Pamplona (rojo, blanco y amarillo):
  //  primario = fondos oscuros (azul del escudo) (menú, paneles, cuadro final)
  //  acento   = amarillo de la bandera (botones, números, títulos)
  //  fondoClaro = tono de las páginas y tarjetas claras
  //  franja   = línea con los colores de la bandera arriba de menús y portada
  colores: { primario: "#1c2160", acento: "#ffcc29" },   // azul y dorado del escudo de Pamplona
  fondoClaro: "#f5f6fa",
  estilo: "azul",                         // "azul" = azul del escudo con dorado · "amarillo" = fondos amarillos con letras rojo vino
  navidad: false,                         // false = sin gorros, Papá Noel ni adornos navideños
  // Premiación: inscripción y reparto del dinero recaudado
  //  modo "rec" = porcentajes sobre TODO lo recaudado; lo que no se reparte queda para administración
  premios: {
    insc: 50000,
    modo: "rec",
    mil: true,
    p: [
      { k: "1", n: "Campeón", c: 1, pct: 40, v: 0, e: "Trofeo" },
      { k: "2", n: "Subcampeón", c: 1, pct: 20, v: 0, e: "Medalla de plata" },
      { k: "3", n: "Tercer y cuarto puesto (semifinalistas)", c: 2, pct: 20, v: 0, e: "Medalla de bronce" }
    ],
    s: [
      { k: "mp", n: "Mejor promedio general", v: 0, e: "" },
      { k: "sm", n: "Mejor serie", v: 0, e: "" }
    ]
  },
  franja: ["#da121a", "#ffffff", "#fcdd09"]
};
