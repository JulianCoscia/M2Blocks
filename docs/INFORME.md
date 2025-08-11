# Informe de la Resolución del Proyecto
*M2 Blocks - Lógica para Cs. de la Computación - 2025*

**Comisión `33`**:
- `Barrios, Ever.`
- `Coscia, Julian.`
- `Matus, Bernardo Ezequiel.`
---

## Índice

1. Explicación de cada requerimiento funcional
   - A. Generación del bloque aleatorio
   - B. Efecto de disparo del bloque
   - C. Combos
   - D. Limpieza de bloques retirados
   - E. Booster hint jugada
   - F. Booster bloque siguiente
   - G. Extras
2. Aspectos positivos
3. Desafíos y cómo los enfrentamos
4. Capturas de pantalla

---

## 1. Explicación de cada requerimiento funcional

### A. Generación del bloque aleatorio

El objetivo es generar un nuevo bloque aleatorio válido según el estado actual del tablero.

Primero se filtra la lista que representa el tablero del juego, conservando solo los valores correspondientes a bloques no vacíos. Luego se obtiene el valor máximo de la lista filtrada, que se compara con la tabla de generación aleatoria de bloques (las reglas del juego M2Blocks) para determinar los posibles rangos del siguiente bloque a disparar. Una vez obtenida la lista de valores posibles, se elige uno de manera aleatoria.
- Se utilizo el predicado randomBlock/2.

---

### B. Efecto de disparo del bloque

Se resolvió la mecánica dividiendo la funcionalidad en subproblemas más pequeños:

- **Ubicar bloque:** con el dato de la columna seleccionada y el bloque a lanzar, se busca el primer lugar vacío de la columna, desde la base hacia arriba. Se utilizan los predicados buscarPrimerEspacioLibre/4 y reemplazarEnIndice/4.
- **Chequear colisiones:** una vez colocado el bloque, se revisan los vecinos adyacentes. Si son iguales al bloque lanzado, se eliminan y se coloca el nuevo valor resultante en la posición del disparo.
- **Actualizar columnas:** se identifican huecos en las columnas y se desplazan los bloques flotantes hacia abajo usando un algoritmo de burbujeo, eliminando los espacios vacíos generados por combinaciones.
- Estos ultimos subproblemas se resuelven mediante chequearColisiones/5, que se encarga de verificar las colisiones y de actualizar las columnas haciendo caer los bloques que quedan en el aire.

---

### C. Combos

Mientras se procesan las colisiones, se cuenta el número de combinaciones realizadas. Si este número es igual o mayor a tres, se señala que se logró un combo. La lógica de conteo está integrada en el procesamiento de colisiones, comenzando en cero y devolviendo el combo al finalizar. Gráficamente, solo se muestra cuando se alcanza al menos un combo x3. El numero se calcula dentro de chequearColisionesEnIndice/5.

---

### D. Limpieza de bloques retirados

Se eliminan de la grilla los valores que ya no son parte del juego, se actualizan las posiciones de las columnas y se chequean colisiones donde hubo cambios.
Si se da el caso que el próximo bloque a lanzar es un bloque que fue eliminado en la jugada, este se reemplazara por uno aleatorio.
Se utiliza el predicado eliminarBloque/4.

---

### E. Booster hint jugada

Se simula el disparo del bloque en cada columna del tablero utilizando la lógica del predicado shoot/5 pero sin alterar el estado del juego real.
Luego, para cada simulación se genera una lista de efectos que describen las fusiones y movimientos ocurridos y finalmente, a partir de estos efectos, se calcula el puntaje total obtenido con el predicado sumarPuntaje/2.

---

### F. Booster bloque siguiente

La solución consistió en mostrar el bloque actual y generar un bloque siguiente. Al finalizar una jugada, el bloque previamente generado pasa a ser el bloque a lanzar, y se genera uno nuevo bloque de forma aleatoria para ocupar la posición de “siguiente bloque”. Se utilizo el predicado randomBlock/2.

---

### G. Extras

- Se agregó una consulta a Prolog para chequear si el juego terminó. En caso afirmativo, se muestra un mensaje temporal y se bloquea la jugabilidad hasta reiniciar.

---

## 2. Aspectos positivos

- Se utilizó una estrategia de dividir los grandes problemas en subproblemas más pequeños, para lograr funcionalidades más legibles, mantenibles y reutilizables.
- Con comentarios y nombres representativos se logró un código legible y fácil de entender.
- Los nuevos elementos gráficos agregados están bien diseñados y mantienen la estética del juego.
- Se redujo la cantidad de consultas al servidor con el objetivo de reducir la latencia, disminuir la carga en el backend y mejorar la experiencia de usuario. 

---

## 3. Desafíos y cómo los enfrentamos

- **Paradigma de programación:** el cambio de paradigma dificultó la resolución, sobre todo por la falta de una función "if" sencilla de usar.

- **Frontend:** Las herramientas provistas para abordar el desarrollo del frontend nos resultaron insuficientes, lo que nos llevó a investigar por nuestra cuenta para comprender cómo implementar ciertas funcionalidades.

---

## 4. Capturas de pantalla

- **Caso 1:** Colisiones en cascada - El siguiente bloque a lanzar se elimina en la jugada.
![Captura de pantalla 1](/docs/images/1.png)
![Captura de pantalla 2](/docs/images/2.png)
![Captura de pantalla 3](/docs/images/3.png)
![Captura de pantalla 4](/docs/images/4.png)
![Captura de pantalla 5](/docs/images/5.png)
- **Caso 2:** Doble y triple combinación - Se elimina un bloque en la grilla.
![Captura de pantalla 6](/docs/images/22.png)
![Captura de pantalla 7](/docs/images/33.png)
![Captura de pantalla 8](/docs/images/33,5.png)
![Captura de pantalla 9](/docs/images/44.png)
![Captura de pantalla 10](/docs/images/55.png)
![Captura de pantalla 11](/docs/images/66.png)
![Captura de pantalla 12](/docs/images/77.png)
- **Caso 3:** Fin del juego real.
![Captura de pantalla 13](/docs/images/111.png)
![Captura de pantalla 14](/docs/images/222.png)
- **Caso 4:** Fin del juego: disparo final que llena el tablero pero produce una combinación y desencadena el fin real del juego.
![Captura de pantalla 15](/docs/images/1111.png)
![Captura de pantalla 16](/docs/images/2222.png)
![Captura de pantalla 17](/docs/images/3333.png)
![Captura de pantalla 18](/docs/images/4444.png)
- **Caso 5:** Se muestra la mejor jugada para un bloque.
![Captura de pantalla 19](/docs/images/11111.png)

---

