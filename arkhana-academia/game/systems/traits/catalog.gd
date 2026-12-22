extends RefCounted
const ADV = {
  "11": {
    "name": "Sentidos Agudizados",
    "effect": "Lanza 1D6. 1-2: Vista, 3-4: Oído, 5-6: Olfato. Obtienes +10 a ITC y reduces en 1 nivel la dificultad cuando una acción dependa directamente del sentido agudizado."
  },
  "12": {
    "name": "Secreto",
    "effect": "A elección del DJ. El personaje posee un hecho extraordinario en su pasado que puede repercutir positivamente durante la campaña."
  },
  "13": {
    "name": "Talismán",
    "effect": "A elección del DJ. El personaje comienza con un objeto de poder."
  },
  "14": {
    "name": "Voz Encantadora",
    "effect": "+10 PRE. Reduce en 1 nivel la dificultad de interacciones sociales amistosas relacionadas con Mentir, Persuadir o Seducir."
  },
  "15": {
    "name": "Guapo",
    "effect": "+10 PRE."
  },
  "16": {
    "name": "Alerta",
    "effect": "Una vez por sesión, el personaje puede detectar automáticamente una trampa, una persona oculta o recibir del DJ una información adicional relevante para la situación."
  },
  "21": {
    "name": "Fortachón",
    "effect": "+10 FUE."
  },
  "22": {
    "name": "Robusto",
    "effect": "+10 CON."
  },
  "23": {
    "name": "Elástico",
    "effect": "+10 AGI."
  },
  "24": {
    "name": "Alto",
    "effect": "+5 PRE y +5 CON."
  },
  "25": {
    "name": "Sagaz",
    "effect": "+10 INT."
  },
  "26": {
    "name": "Atlético",
    "effect": "+5 FUE y +5 AGI."
  },
  "31": {
    "name": "Extrovertido",
    "effect": "Las Habilidades de interacción social cuestan la mitad de PX al mejorarse mediante experiencia."
  },
  "32": {
    "name": "Habilidoso",
    "effect": "Las Habilidades de oficio cuestan la mitad de PX al mejorarse mediante experiencia."
  },
  "33": {
    "name": "Veloz",
    "effect": "+2 a las tiradas de Iniciativa."
  },
  "34": {
    "name": "Mascota",
    "effect": "El personaje comienza con un animal menor domesticado, elegido con aprobación del DJ."
  },
  "35": {
    "name": "Estoico",
    "effect": "+10 TR de Dolor."
  },
  "36": {
    "name": "Resistencias",
    "effect": "Lanza 1D6. 1-3: +10 TR de Dolor y +10 TR de Venenos. 4-6: +10 TR de Dolor y +10 TR de Enfermedades."
  },
  "41": {
    "name": "Don Natural para la Música",
    "effect": "Mejorar Habilidades relacionadas con la música mediante experiencia cuesta la mitad de PX."
  },
  "42": {
    "name": "Balanceado",
    "effect": "+10 TR de Estabilidad."
  },
  "43": {
    "name": "Resistencia Arkhana",
    "effect": "+10 TR de Arkhana."
  },
  "44": {
    "name": "Don Natural para el Arte",
    "effect": "Mejorar Habilidades relacionadas con el arte mediante experiencia cuesta la mitad de PX."
  },
  "45": {
    "name": "Identidad Confundida",
    "effect": "El personaje es confundido con una persona bondadosa, respetada o con algún héroe. Otros personajes suelen mostrarse inicialmente receptivos a hablar con él."
  },
  "46": {
    "name": "Suerte",
    "effect": "Una vez por sesión, permite repetir una tirada de 1D20."
  },
  "51": {
    "name": "Juvenil / Maduro",
    "effect": "El personaje aparenta una edad distinta a la real. Puede parecer más joven o más adulto de lo que es, y esta apariencia puede influir positivamente en cómo otros valoran sus opiniones, según la situación."
  },
  "52": {
    "name": "Afinidad Animal",
    "effect": "Los animales no atacarán al personaje mientras este no se muestre agresivo hacia ellos."
  },
  "53": {
    "name": "Reflejos Rápidos",
    "effect": "Mejorar Esquivar mediante experiencia cuesta la mitad de PX."
  },
  "54": {
    "name": "Memoria Fotográfica",
    "effect": "El personaje puede recordar imágenes, textos o secuencias con gran fidelidad. El DJ y el jugador determinarán qué información concreta puede recordar."
  },
  "55": {
    "name": "Tutor",
    "effect": "El personaje comienza con 1 Arkhánico adicional de tipo Básico."
  },
  "56": {
    "name": "Sueño Ligero",
    "effect": "El personaje puede despertarse voluntariamente y no puede ser sorprendido mientras duerme."
  },
  "61": {
    "name": "Amistad con...",
    "effect": "Lanza 1D6. 1-2: Sémures, 3-4: Elfos, 5-6: Enanos. El personaje ha mantenido buenas relaciones con esa raza y suele ser bien recibido entre sus miembros. Las interacciones sociales con esa raza reducen su dificultad en 2 niveles."
  },
  "62": {
    "name": "Favor",
    "effect": "El personaje cuenta con el favor, apoyo o consejo de un Arkhano más poderoso. El DJ determinará quién es y hasta dónde llega esa relación."
  },
  "63": {
    "name": "Conductividad Arkhana",
    "effect": "+20 puntos a la Reserva máxima inicial de Arkhana."
  },
  "64": {
    "name": "Silencioso",
    "effect": "Mejorar Ocultarse y Esconder mediante experiencia cuesta la mitad de PX."
  },
  "65": {
    "name": "Jinete Experto",
    "effect": "Mejorar Montar mediante experiencia cuesta la mitad de PX."
  },
  "66": {
    "name": "Don de Lenguas",
    "effect": "Mejorar Habilidades de Idioma mediante experiencia cuesta la mitad de PX."
  }
}
const DIS = {
  "11": {
    "name": "Sentidos atrofiados",
    "effect": "Lanza 1D6 para determinar el sentido afectado (1–2, vista, 3–4, oído, 5–6, olfato). El personaje recibe −10 a ITC. La dificultad aumenta 1 nivel cuando la acción depende del sentido atrofiado."
  },
  "12": {
    "name": "Secreto",
    "effect": "El DJ elige un suceso terrible del pasado del personaje que tendrá consecuencias negativas para él."
  },
  "13": {
    "name": "Vínculo",
    "effect": "El personaje necesita un objeto concreto para lanzar trucos arkhánicos. El DJ determina de qué objeto se trata."
  },
  "14": {
    "name": "Tartamudo",
    "effect": "−10 a PRE. La dificultad de las interacciones sociales amistosas relacionadas con Mentir, Persuadir o Seducir aumenta 1 nivel."
  },
  "15": {
    "name": "Feo",
    "effect": "−10 a PRE."
  },
  "16": {
    "name": "Despistado",
    "effect": "Una vez por sesión, el DJ puede hacer que el personaje falle una tirada para detectar una trampa o a una persona oculta."
  },
  "21": {
    "name": "Débil",
    "effect": "−10 a FUE."
  },
  "22": {
    "name": "Enfermizo",
    "effect": "−10 a CON."
  },
  "23": {
    "name": "Rígido",
    "effect": "−10 a AGI."
  },
  "24": {
    "name": "Bajo",
    "effect": "−5 a PRE y −5 a CON."
  },
  "25": {
    "name": "Pasmado",
    "effect": "−10 a INT."
  },
  "26": {
    "name": "Sedentario",
    "effect": "−5 a FUE y −5 a AGI."
  },
  "31": {
    "name": "Introvertido",
    "effect": "Mejorar las Habilidades de interacción social cuesta el doble de PX."
  },
  "32": {
    "name": "Patoso",
    "effect": "Mejorar las Habilidades de oficio cuesta el doble de PX."
  },
  "33": {
    "name": "Lento",
    "effect": "−2 a las tiradas de Iniciativa."
  },
  "34": {
    "name": "Dependencia",
    "effect": "El personaje comienza la partida con una persona a su cargo de la que debe ocuparse."
  },
  "35": {
    "name": "Bajo umbral del dolor",
    "effect": "−10 a la TR de Dolor."
  },
  "36": {
    "name": "Debilidad",
    "effect": "Lanza 1D6. Con 1–3, −10 a la TR de Dolor y −10 a la TR de Venenos. Con 4–6, −10 a la TR de Dolor y −10 a la TR de Enfermedades."
  },
  "41": {
    "name": "Sin oído musical",
    "effect": "Mejorar las Habilidades de música cuesta el doble de PX."
  },
  "42": {
    "name": "Vértigo",
    "effect": "−10 a la TR de Estabilidad."
  },
  "43": {
    "name": "Vulnerabilidad Arkhana",
    "effect": "−10 a la TR de Arkhana."
  },
  "44": {
    "name": "Sin talento artístico",
    "effect": "Mejorar las Habilidades de arte cuesta el doble de PX."
  },
  "45": {
    "name": "Acusado injustamente",
    "effect": "Confunden al personaje con alguien malvado o con un criminal. Los demás personajes siempre intentarán evitarlo."
  },
  "46": {
    "name": "Mala suerte",
    "effect": "Una vez por sesión, el DJ puede obligar al personaje a repetir una tirada exitosa de 1D20."
  },
  "51": {
    "name": "Niñez / Envejecido",
    "effect": "El personaje aparenta más o menos edad de la que tiene. Por este motivo, los demás no toman en consideración sus ideas."
  },
  "52": {
    "name": "Repulsión animal",
    "effect": "Los animales evitan acercarse al personaje. Si se acercan, lo hacen de forma agresiva."
  },
  "53": {
    "name": "Reflejos lentos",
    "effect": "Mejorar la Habilidad Esquivar cuesta el doble de PX."
  },
  "54": {
    "name": "Errado",
    "effect": "El personaje puede olvidar una imagen, un texto o una secuencia. El DJ determina qué olvida."
  },
  "55": {
    "name": "Peleado con su clan",
    "effect": "El personaje comienza únicamente con el primer truco arkhánico de su clan."
  },
  "56": {
    "name": "Dormilón",
    "effect": "El personaje cae en un sueño tan profundo que no puede despertarse hasta haber dormido ocho horas."
  },
  "61": {
    "name": "Enemistad con…",
    "effect": "Lanza 1D6 para determinar la raza afectada (1–2, sémures, 3–4, elfos, 5–6, enanos). Sus miembros rechazan al personaje por sus malas relaciones en el pasado. La dificultad de las interacciones sociales con ellos aumenta 2 niveles."
  },
  "62": {
    "name": "Ofensa",
    "effect": "El personaje tiene por rival a un Arkhano más poderoso que él. El DJ elige al rival."
  },
  "63": {
    "name": "Repulsión Arkhana",
    "effect": "−20 puntos a la Reserva máxima inicial de Arkhana."
  },
  "64": {
    "name": "Ruidoso",
    "effect": "Mejorar las Habilidades Ocultarse y Esconder cuesta el doble de PX."
  },
  "65": {
    "name": "Hipofobia",
    "effect": "Mejorar la Habilidad Montar cuesta el doble de PX."
  },
  "66": {
    "name": "Negado para los idiomas",
    "effect": "Mejorar las Habilidades de Idioma cuesta el doble de PX."
  }
}
const BASE = {
 "V11":{"ITC":10},"V14":{"PRE":10},"V15":{"PRE":10},"V21":{"FUE":10},
 "V22":{"CON":10},"V23":{"AGI":10},"V24":{"PRE":5,"CON":5},"V25":{"INT":10},
 "V26":{"FUE":5,"AGI":5}
}
const EXTRA = {
 "V11":["Vista","Vista","Oído","Oído","Olfato","Olfato"],
 "V36":["Dolor y Venenos","Dolor y Venenos","Dolor y Venenos","Dolor y Enfermedades","Dolor y Enfermedades","Dolor y Enfermedades"],
 "V61":["Sémures","Sémures","Elfos","Elfos","Enanos","Enanos"]
}
