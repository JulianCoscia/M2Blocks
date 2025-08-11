:- module(proylcc, 
	[  
		randomBlock/2,
		shoot/5	
	]).

/* Hechos */
esVacio(0).
esVacio('-').

/**
 * shoot(+Block, +Column, +Grid, +NumOfColumns, -Effects) 
 * 
 * RGrids es la lista de grillas representando el efecto, en etapas, de combinar las celdas del camino Path
 * en la grilla Grid, con número de columnas NumOfColumns. El número 0 representa que la celda está vacía. 
 */

shoot(Bloque,Columna,Grilla ,NumOfColums,Effects):-
    buscarPrimerEspacioLibre(Columna, NumOfColums, Grilla, Indice),
    reemplazarEnIndice(Indice, Bloque, Grilla, GrillaConBloque),
    PrimerEfecto = [effect(GrillaConBloque,[combo(0)])],
	chequearColisiones(GrillaConBloque, NumOfColums, Indice, PrimerEfecto, Efectos),
    nuevaInfo(Efectos, Effects).

nuevaInfo(EfectosBase, EfectosAtualizados):-
    last(EfectosBase, effect(Grilla,InfoVieja)),
    findall(Bloque, (member(effect(_,Detalles), EfectosBase), member(newBlock(Bloque), Detalles)), BloquesGenerados),
    maxList(BloquesGenerados, BloqueGenMaximo),
    bloquesPermitidos(BloqueGenMaximo, _, NuevaInfo),
    append(SinUltimo, [effect(Grilla, InfoVieja)], EfectosBase),
    append(SinUltimo, [effect(Grilla, NuevaInfo)], EfectosAtualizados).

chequearColisiones(Grilla, CantColumnas, PosBloque, EfectosIn, EfectosOut):-
    length(Grilla, Largo),
    chequearColumna(Grilla, CantColumnas, PosBloque, EfectosIn, EfectosColumna),
    EfectosIn \= EfectosColumna,
    Columna is (PosBloque mod CantColumnas),
    obtenerColumnasVecinas(Largo, CantColumnas, Columna, ColumnaIzquierda, ColumnaDerecha),
    
    %Obtengo la ultima grilla y chequeo la columna vecina izquierda
    last(EfectosColumna, effect(GrillaActualizada,_)),
    chequearColisiones(GrillaActualizada, CantColumnas, ColumnaIzquierda, EfectosColumna, EfectosColumnaIzRec),
    
    %Obtengo la ultima grilla y chequeo la columna vecina derecha
    last(EfectosColumnaIzRec, effect(GrillaActualizada2,_)),
    chequearColisiones(GrillaActualizada2, CantColumnas, ColumnaDerecha, EfectosColumnaIzRec, EfectosColumnaDerRec),
    EfectosOut = EfectosColumnaDerRec.

%Caso base, entra en el caso donde los efectos de entrada son los mismos que los efectos
% de salida, luego de chequear una columna.
chequearColisiones(_Grilla, _CantColumnas, _PosBloque, Efectos, Efectos).

% Caso donde la columna es el borde izquierdo
obtenerColumnasVecinas(Largo, CantColumnas, 0, -1, ColumnaDer):-
    ColumnaDer is (Largo - CantColumnas) + 1.

% Caso donde la columna es el borde derecho
obtenerColumnasVecinas(Largo, CantColumnas, 4, ColumnaIz, -1):-
    ColumnaIz is (Largo - 2).

% Caso donde la columa es interna
obtenerColumnasVecinas(Largo, CantColumnas, Col, ColumnaIz, ColumnaDer):-
    ColumnaIz is Col + (Largo - CantColumnas) - 1,
    ColumnaDer is Col + (Largo - CantColumnas) + 1.

chequearColumna(_Grilla, _CantColumnas, PosicionBloqueAChequear, Efectos, Efectos):-
   	PosicionBloqueAChequear < 0,!.

chequearColumna(_Grilla, _CantColumnas, PosicionBloqueAChequear, Efectos, Efectos):-
   	PosicionBloqueAChequear > 35,!.

% Caso recursivo chequea una columna hasta llegar hasta arriba
chequearColumna(Grilla, CantColumnas, PosicionBloqueAChequear, EfectosIn, EfectosOut):-
    chequearColisionesIndice(Grilla, CantColumnas, PosicionBloqueAChequear, EfectosIn, EfectosActualizados),
    NuevaPosicion is PosicionBloqueAChequear - CantColumnas,
    last(EfectosActualizados, effect(UltimaGrilla,_)),!,
   	chequearColumna(UltimaGrilla, CantColumnas, NuevaPosicion, EfectosActualizados, EfectosOut).

/**
 * Caso base 1 de chequearColisionesIndice cuando se llama con un elemento '-', indica que el bloque se movio 
 * por un desplazamiento de columna
 */
chequearColisionesIndice(Grilla, _CantColumnas, PosicionBloqueAChequear, Efectos, Efectos):-
    nth0(PosicionBloqueAChequear, Grilla, Elemento),
    Elemento == '-'.
    
/**
 * Caso base 2 de chqeuarColisiones cuando se llama con un bloque valido pero este no tiene vecinos iguales.
 */
chequearColisionesIndice(Grilla, CantColumnas, PosicionBloqueAChequear, Efectos, Efectos):-
    nth0(PosicionBloqueAChequear, Grilla, Elemento),
    Elemento \= '-',
    vecinos(PosicionBloqueAChequear, CantColumnas, Grilla, Vecinos),
    contarApariciones(Elemento, Vecinos, Apariciones),
    Apariciones == 0.

% Caso recursivo de chequearColisionesIndice, cuando actualiza su valor se vuelve a chequear
chequearColisionesIndice(Grilla, CantColumnas, PosicionBloqueAChequear, EfectosIn, EfectosOut):-
    nth0(PosicionBloqueAChequear, Grilla, Elemento),
    Elemento \= '-',
    vecinos(PosicionBloqueAChequear, CantColumnas, Grilla, Vecinos),
    contarApariciones(Elemento, Vecinos, Apariciones),
    NuevoValorAColocar is Elemento*(2^Apariciones),
    vecinoArriba(PosicionBloqueAChequear, CantColumnas, Grilla, IndiceVecinoArriba, VecinoArriba),
    vecinoDerecha(PosicionBloqueAChequear, CantColumnas, Grilla, IndiceVecinoDerecha, VecinoDerecha),
    vecinoIzquierda(PosicionBloqueAChequear, CantColumnas, Grilla, IndiceVecinoIzquierda, VecinoIzquierda),
    vecinoAbajo(PosicionBloqueAChequear, CantColumnas, Grilla, IndiceVecinoAbajo, VecinoAbajo),
   
    %Verifica los vecinos iguales
    unirElementos(Elemento, VecinoDerecha,IndiceVecinoDerecha, Grilla, NuevaGrilla1),
    unirElementos(Elemento, VecinoIzquierda,IndiceVecinoIzquierda, NuevaGrilla1, NuevaGrilla2),
    unirElementos(Elemento, VecinoArriba,IndiceVecinoArriba, NuevaGrilla2, NuevaGrilla3),
    unirElementos(Elemento, VecinoAbajo,IndiceVecinoAbajo, NuevaGrilla3, NuevaGrilla4),
    
    %Coloca el nuevo valor
    reemplazar_en_indice(PosicionBloqueAChequear, NuevaGrilla4, NuevoValorAColocar, GrillaActualizada),
    
    %Colapsa las columnas que tengan un hueco
	colapsarGrilla(Elemento, VecinoDerecha, IndiceVecinoDerecha, GrillaActualizada, NuevaGrilla5),
    colapsarGrilla(Elemento, VecinoIzquierda, IndiceVecinoIzquierda, NuevaGrilla5, NuevaGrilla6),
    colapsarGrilla(Elemento, VecinoArriba, IndiceVecinoArriba, NuevaGrilla6, NuevaGrilla7),
    colapsarGrilla(Elemento, VecinoAbajo, IndiceVecinoAbajo, NuevaGrilla7, NuevaGrilla8),
    findall(N, (member(effect(_, Detalles), EfectosIn), member(combo(N), Detalles)), ListaCombos),
    last(ListaCombos, UltimoCombo),

    %Calculo del combo actual y las apariciones de un bloque + el combo recursivo
    ComboAcumulado is UltimoCombo + Apariciones,
    Info = [newBlock(NuevoValorAColocar), combo(ComboAcumulado)],
    append(EfectosIn,[effect(GrillaActualizada,Info), effect(NuevaGrilla8,[])], EfectosActualizados),
    
    %Se vuelve a chquear el bloque pero con su valor actualizado y la lista colapsada
    chequearColisionesIndice(NuevaGrilla8, CantColumnas, PosicionBloqueAChequear, EfectosActualizados, EfectosOut),!.

colapsarGrilla(Elemento, Vecino, IndiceVecino, Grilla, NuevaGrilla):-
    Elemento = Vecino,
    colapsarColumna(IndiceVecino, 5, Grilla, GrillaFinal),
    NuevaGrilla = GrillaFinal.

%Si el elemento no es igual al vecino
colapsarGrilla(_Elemento, _Vecino, _IndiceVecino, Grilla, NuevaGrilla):-
    NuevaGrilla = Grilla.

%Si el elemento es igual al vecino
unirElementos(Elemento, Vecino, IndiceVecino, Grilla, NuevaGrilla):-
    Elemento = Vecino,

    %Reemplaza en el lugar de vecino por "-"
    reemplazar_en_indice(IndiceVecino, Grilla, -, GrillaConHueco),
    NuevaGrilla = GrillaConHueco.

%Si el elemento no es igual al vecino
unirElementos(_Elemento, _Vecino, _IndiceVecino, Grilla, NuevaGrilla):-
    NuevaGrilla = Grilla.

calcularIndice(LargoGrilla, CantidadColumnas, ColumnaElegida, Indice):-
	Indice is LargoGrilla - 1 -(CantidadColumnas - ColumnaElegida).

sumar(ValorASumar, CantidadVeces, Resultado):-
	Resultado is ValorASumar*(CantidadVeces+1).

contarApariciones(_Elemento, [], 0).

contarApariciones(Elemento, [X|Xs], Apariciones):-
    Elemento == X,
	contarApariciones(Elemento, Xs, Apariciones2),!,
	Apariciones is Apariciones2+1.

contarApariciones(Elemento, [X|Xs], Apariciones):-
    Elemento \= X,
	contarApariciones(Elemento, Xs, Apariciones2),!,
    Apariciones = Apariciones2.

boosterHint(Bloque, Grilla, NumOfColums, EfectosJugadas):-
    rango(1, NumOfColums, Columnas),
    %Columnas = [1,2,3,4,5],
    findall(jugada(Col, Puntos), 
            (
            member(Col, Columnas), 
            shootVisual(Bloque,Col,Grilla,NumOfColums, jugada(Col, Puntos))
            ),
            EfectosJugadas).

shootVisual(Bloque,Columna,Grilla,NumOfColums, jugada(Columna, Puntaje)):-
    buscarPrimerEspacioLibre(Columna, NumOfColums, Grilla, Indice),
    reemplazarEnIndice(Indice, Bloque, Grilla, GrillaConBloque),
  	PrimerEfecto = [effect(GrillaConBloque,[combo(0)])],
    chequearColisiones(GrillaConBloque, NumOfColums, Indice, PrimerEfecto, Efectos),
    sumarPuntaje(Efectos, Puntaje),!.

shootVisual(_Bloque,Columna,_Grilla,_NumOfColums, jugada(Columna, 0)).
    
% Recorre la lista de efectos y devuelve el puntaje total
sumarPuntaje([], 0).
sumarPuntaje([effect(_, Info) | Resto], PuntajeTotal):-
    obtenerPuntaje(Info, PuntosActuales),
    sumarPuntaje(Resto, PuntajeResto),
    PuntajeTotal is PuntosActuales + PuntajeResto.
    
% Dada una lista effect(Grilla, Info) obtengo si existe el valor de newBlock(P)
obtenerPuntaje(Info, P):-
    member(newBlock(P), Info).
obtenerPuntaje(_, 0).

rango(Inicio, Fin, []):-
    Inicio > Fin,!.

rango(Inicio, Fin, [Inicio | Resto]):-
    Inicio =< Fin,
    SiguienteNumero is Inicio + 1,
    rango(SiguienteNumero, Fin, Resto).

/**
 * bloquesPermitidos(+Maximo, -Lista, -Info).
 * Bloques permitidos siguiendo la tabla
 */

bloquesPermitidos(0,[2,4],[]).

bloquesPermitidos(Max_grilla,[2,4],[]):-
    member(Max_grilla, [2,4,8]).

bloquesPermitidos(16,[2,4,8],[]).

bloquesPermitidos(32,[2,4,8,16],[]).

bloquesPermitidos(64,[2,4,8,16,32],[]).

bloquesPermitidos(Max_grilla,[2,4,8,16,32,64],[]):-
    member(Max_grilla,[128,256,512]).

bloquesPermitidos(1024,[4,8,16,32,64,128],[bloqueAgregado(128),bloqueEliminado(2)]).

bloquesPermitidos(2048,[8,16,32,64,128,256],[bloqueAgregado(256),bloqueEliminado(4)]).

bloquesPermitidos(Max_grilla,[16,32,64,128,256,512],[bloqueAgregado(512),bloqueEliminado(8)]):-
    member(Max_grilla,[4096,8192]).

bloquesPermitidos(16384,[32,64,128,256,512,1024],[bloqueAgregado(1024),bloqueEliminado(16)]).

maxList([],0).
maxList(List, Maximo):-
    max_list(List, Maximo).

/**
 * randomBlock(+Grid, -Block)
 */

randomBlock(Grilla, Block):-
    findall(Bloque, (member(Bloque, Grilla), not(esVacio(Bloque))), Lista),
	maxList(Lista, Max),
    bloquesPermitidos(Max, Permitidos,_),!,
    random_member(Block, Permitidos).

/*
OBS: Funciona para encontrar la primera ubicacion libre en el init del proyecto.
Quiza haya que hacer un forall (- reemplazar por 0.)
*/

/* 
  buscarPrimerEspacioLibre(+Columna, +NumColumnas, +Lista, -Index)
  buscarPrimerEspacioLibre busca el primer lugar vacio en la columna indicada.
  Funciona como predicado cascara para los predicados buscarEspacioLibre.
*/
buscarPrimerEspacioLibre(Columna, NumColumnas, Lista, Index):-
    Nav is Columna-1,
    length(Lista, Largo),
    LargoLista is Largo-1,
    Nav < LargoLista,
    buscarEspacioLibre(Nav, NumColumnas, Lista, LargoLista, Resultado),
    Resultado = Index.

/*
buscarEspacioLibre(+Navegador,+NumColumnas,+Lista,+LargoLista,-Index)
Devuelve la posicion del primer lugar vacio de la columna indicada.

Caso base: Si el elemento leido en la posicion actual es un 0,
ese lugar representa un espacio vacio en la columna.
*/
buscarEspacioLibre(Navegador,_NumColumnas, Lista,_LargoLista, Index):-
    nth0(Navegador, Lista, Elem),
	esVacio(Elem),
    Index = Navegador.

/*
Caso recursivo: El primer lugar vacio de la lista L sera igual al primer lugar vacio de lalista L',
donde L' es la lista L sin su primer elemento.
*/
buscarEspacioLibre(Navegador, NumColumnas, Lista, LargoLista, Index):-
    NuevoNavegador is Navegador + NumColumnas,
    NuevoNavegador =< LargoLista,
    buscarEspacioLibre(NuevoNavegador, NumColumnas, Lista, LargoLista, Index).

/*
finDeJuego(+NumColumns, +Lista).
Chequea el fin del juego.
Funciona como predicado cascara para los predicados chequearUltimaFila.
*/
finDeJuego(NumColumns, Lista):-
	length(Lista, Longitud),
	Navegador is Longitud-NumColumns,
	chequearUltimaFila(Navegador, Lista, Longitud).

/*
chequearUltimaFila(+Navegador, +Lista, +Longitud).
Chequea si la ultima fila de la tabla este completa o no.

Caso base: Si la lista L tiene un unico elemento y este es distinto a 0,
La lista L tiene su ultima fila completa.
*/
chequearUltimaFila(Navegador, Lista, Longitud):-
	Navegador is Longitud-1,!,
	nth0(Navegador, Lista, Elem),
	not(esVacio(Elem)).

/*
Caso recursivo: La lista L tendra su ultima fila completa si la lista L' tiene su ultima fila
Completa. La lista L' es la lista L sin su primer elemento.
*/
chequearUltimaFila(Navegador, Lista, Longitud):-
	Navegador2 is Navegador+1,
    Navegador2 < Longitud,
	chequearUltimaFila(Navegador2, Lista, Longitud),
	nth0(Navegador, Lista, Elem),
	not(esVacio(Elem)).

/**
 * vecinoArriba(+IndiceElem, +ListaEntrada, -IndiceVecinoArriba, -ElemVecinoArriba)
 * este metodo y sus variantes utilizan nth0/3 de la libreria library(lists) de prolog
 * para encontrar el i-esimo elemento de una lista
 */
vecinoArriba(IndiceElem, NumColumnas, ListaEntrada, IndiceVecinoArriba, ElemVecinoArriba) :-
	IndiceVecinoArriba is IndiceElem - NumColumnas,
	IndiceVecinoArriba >= 0,
	nth0(IndiceVecinoArriba, ListaEntrada, ElemVecinoArriba). 

vecinoArriba(IndiceElem, NumColumnas, _ListaEntrada, 0, -) :-
    IndiceVecinoArriba is IndiceElem - NumColumnas,
    IndiceVecinoArriba < 0.

/**
 * vecinoAbajo(+IndiceElem, +ListaEntrada, -IndiceVecinoAbajo, -ElemVecinoAbajo)
 */
vecinoAbajo(IndiceElem, NumColumnas, ListaEntrada, IndiceVecinoAbajo, ElemVecinoAbajo) :-
	IndiceVecinoAbajo is IndiceElem + NumColumnas,
    length(ListaEntrada, Largo),
    IndiceVecinoAbajo < (Largo),
	nth0(IndiceVecinoAbajo, ListaEntrada, ElemVecinoAbajo). 

vecinoAbajo(IndiceElem, NumColumnas, ListaEntrada, 0, -) :-
    IndiceVecinoAbajo is IndiceElem + NumColumnas,
    length(ListaEntrada, Largo),
    IndiceVecinoAbajo >= (Largo).

/**
 * vecinoDerecha(+IndiceElem, +ListaEntrada, -IndiceVecinoDerecha, -ElemVecinoDerecha)
 */
vecinoDerecha(IndiceElem, NumColumnas, ListaEntrada, IndiceVecinoDerecha, ElemVecinoDerecha) :-
	Columna is IndiceElem mod NumColumnas,
	Columna < (NumColumnas - 1),
	%verifica que Elem no este en la ultima columna
	IndiceVecinoDerecha is IndiceElem + 1,
    length(ListaEntrada, Largo),
    IndiceVecinoDerecha < Largo,
	nth0(IndiceVecinoDerecha, ListaEntrada, ElemVecinoDerecha). 

vecinoDerecha(IndiceElem, NumColumnas, _ListaEntrada, 0, -) :-
    Columna is IndiceElem mod NumColumnas,
    Columna >= (NumColumnas - 1).

/**
 * vecinoIzquierda(+IndiceElem, +ListaEntrada, -IndiceVecinoIzquierda, -ElemVecinoIzquierda)
 */
vecinoIzquierda(IndiceElem, NumColumnas, ListaEntrada, IndiceVecinoIzquierda, ElemVecinoIzquierda) :-
	Columna is IndiceElem mod NumColumnas,
	Columna > 0,
	%verifica que Elem no este en la primera columna
	IndiceVecinoIzquierda is IndiceElem - 1,
	IndiceVecinoIzquierda >= 0,
	nth0(IndiceVecinoIzquierda, ListaEntrada, ElemVecinoIzquierda). 

vecinoIzquierda(IndiceElem, NumColumnas, _ListaEntrada, 0, -) :-
    Columna is IndiceElem mod NumColumnas,
    Columna =< 0.

/**
 * vecinos(+IndiceElem, +ListaEntrada, -ListaSalida)
 * la lista de salida ordena los vecinos de la forma:
 * [vecinoArriba, vecinoAbajo, vecinoDerecha, vecinoIzquierda]
 */
vecinos(IndiceElem, NumColumnas, ListaEntrada, ListaSalida) :-
	vecinoArriba(IndiceElem, NumColumnas, ListaEntrada, _, ElemVecinoArriba),
	vecinoAbajo(IndiceElem, NumColumnas, ListaEntrada, _, ElemVecinoAbajo),
	vecinoDerecha(IndiceElem, NumColumnas, ListaEntrada, _, ElemVecinoDerecha),
	vecinoIzquierda(IndiceElem, NumColumnas, ListaEntrada, _, ElemVecinoIzquierda),!,
	ListaSalida = [ElemVecinoArriba, ElemVecinoAbajo, ElemVecinoDerecha, ElemVecinoIzquierda].

/**
 * eliminarEnIndice(+Indice, +ListaEntrada, -ListaSalida)
 * asume que Indice es un entero >=0
 * caso base: si el indice es cero, devuelve la lista sin su primer elemento.
 * caso recursivo: llama a recursion con Indice-1 y la lista con un elemento menos.
 */
eliminarEnIndice(0, [_X|Xs], Xs).
eliminarEnIndice(Indice, [X|Xs], [X|ListaSinEliminado]) :-
	IndiceReducido is Indice - 1,
	eliminarEnIndice(IndiceReducido, Xs, ListaSinEliminado).

/**
 * insertarEnIndice(+Indice, +Elemento, +ListaEntrada, -ListaSalida)
 * asume que Indice es un entero >=0
 * Elemento ocupara la posicion Indice en la lista de salida.
 */
insertarEnIndice(0, X, Lista, [X|Lista]).

insertarEnIndice(Indice, Elemento, [X|Xs], [X|ListaConInsertado]) :-
	IndiceReducido is Indice - 1,
	insertarEnIndice(IndiceReducido, Elemento, Xs, ListaConInsertado).

/** 
 * reemplazarEnIndice(+Indice, +Elemento, +ListaEntrada, -ListaSalida)
 * asume que Indice es un entero >=0
 */
reemplazarEnIndice(Indice, Elemento, ListaEntrada, ListaSalida) :-
	eliminarEnIndice(Indice, ListaEntrada, ListaSinElem),
	insertarEnIndice(Indice, Elemento, ListaSinElem, ListaSalida).

/**
 * caerColumna(+Indice, +ListaEntrada, -ListaSalida)
 * Asume que Indice corresponde con algun elemento vacio.
 * Toma el elemento en ese indice y lo intercambia de lugar con su VecinoAbajo,
 * bajando una fila en cada iteracion.
 * ListaSalida habra dezplazado toda la columna una posicion hacia arriba y tendra 
 * dicho elemento en la ultima fila, en su columna correspondiente
 */
caerColumna(Indice, NumColumnas, ListaEntrada, ListaEntrada) :-
	/** 
	 * condicion de corte para la recursion: si Indice pertenece a la ultima fila de la matriz
	 * en ese caso no tendra VecinoAbajo, por lo que retorna true sin 
	 * modificar la lista para no seguir reemplazando
	 */
    length(ListaEntrada, Largo),
    Indice >= (Largo - NumColumnas).
	
caerColumna(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	IndiceVecinoAbajo is Indice + NumColumnas,
	nth0(Indice, ListaEntrada, Elemento1),
	nth0(IndiceVecinoAbajo, ListaEntrada, Elemento2),
	reemplazarEnIndice(Indice, Elemento2, ListaEntrada, ListaAux1),
	reemplazarEnIndice(IndiceVecinoAbajo, Elemento1, ListaAux1, ListaAux2),
	caerColumna(IndiceVecinoAbajo, NumColumnas, ListaAux2, ListaSalida).

/**
 * columnaVacia(+Indice, +NumColumnas, +ListaEntrada, -ListaSalida)
 * se hace true si la todos los elementos de la columna son vacios 
 * y retorna la lista sin modificar
 */
% condicion de corte: si Indice se cae de la lista, ya termino el recorrido y deja de iterar 
columnaVacia(Indice, _NumColumnas, ListaEntrada, ListaEntrada) :-
    length(ListaEntrada, Largo),
    Indice >= (Largo).

columnaVacia(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	nth0(Indice, ListaEntrada, Elemento),
	esVacio(Elemento),
	IndiceSiguiente is Indice + NumColumnas,
	columnaVacia(IndiceSiguiente, NumColumnas, ListaEntrada, ListaSalida).

/**
 * colapsarColumna(+Indice, +NumColumnas, +ListaEntrada, -ListaSalida)
 * shell para colapsarColumnaRec que verifica si la columna restante es 
 * vacia, en cuyo caso no llama a recursion
 */
% caso base: la columna tiene todos vacios, no se necesita colapsar
colapsarColumna(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	columnaVacia(Indice, NumColumnas, ListaEntrada, ListaSalida), !.

% caso recursivo: la columna contiene numeros, invocar al metodo recursivo
colapsarColumna(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	colapsarColumnaRec(Indice, NumColumnas, ListaEntrada, ListaSalida).

/**
 * colapsarColumnaRec(+Indice, +NumColumnas, +ListaEntrada, -ListaSalida)
 * desplaza la columna correspondiente a Indice, controlando de esa posicion en adelante,
 * las veces que sea necesario hasta que no queden vacios con numeros debajo
 * 
 * condicion de corte para la recursion: si Indice pertenece a la ultima fila de la
 * matriz. En ese caso ya no restan desplazamientos, se retorna true sin 
 * modificar la lista
 */
colapsarColumnaRec(Indice, NumColumnas, ListaEntrada, ListaEntrada) :-
    length(ListaEntrada, Largo),
    Indice >= (Largo - NumColumnas).

/**
 * caso recursivo 1:
 * el elemento en Indice es vacio, en cuyo caso es desplazado al final de la columna
 * con caerColumna. Luego continua recorriendo la columna desde Indice
 */
colapsarColumnaRec(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	nth0(Indice, ListaEntrada, Elemento),
	esVacio(Elemento),
	caerColumna(Indice, NumColumnas, ListaEntrada, ListaAux),
	colapsarColumna(Indice, NumColumnas, ListaAux, ListaSalida).

/**
 * caso recursivo 2:
 * el elemento en Indice es un numero, permanece en su lugar y 
 * continua recorriendo la columna
 */
colapsarColumnaRec(Indice, NumColumnas, ListaEntrada, ListaSalida) :-
	nth0(Indice, ListaEntrada, Elemento),
	not(esVacio(Elemento)),
	IndiceSiguiente is Indice + NumColumnas,
	colapsarColumnaRec(IndiceSiguiente, NumColumnas, ListaEntrada, ListaSalida).


/**
 * colapsarTodasColumnas(+IndiceActual, +NumColumnas, +GrillaEntrada, -GrillaSalida)
 */
colapsarTodasColumnas(IndiceActual, NumColumnas, GrillaEntrada, GrillaEntrada) :-
    IndiceActual >= NumColumnas.

colapsarTodasColumnas(IndiceActual, NumColumnas, GrillaEntrada, GrillaSalida) :-
    colapsarColumna(IndiceActual, NumColumnas, GrillaEntrada, GrillaActualizada),
    IndiceSiguiente is IndiceActual + 1,
    colapsarTodasColumnas(IndiceSiguiente, NumColumnas, GrillaActualizada, GrillaSalida).


/**
 * chequearColisionEnTodasColumnas(+Grilla, +NumColumnas, +Indice, +EfectosIn, -EfectosOut)
 * Verifica si hay colisiones por ejecutar en toda la grilla, no se detiene
 * cuando dos columnas seguidas terminaron sin cambios. 
 */
chequearColisionEnTodasColumnas(Grilla, _NumColumnas, Indice, EfectosIn, EfectosIn) :-
    length(Grilla, Largo),
    Indice >= Largo.

chequearColisionEnTodasColumnas(Grilla, NumColumnas, Indice, EfectosIn, EfectosOut) :-
    chequearColisiones(Grilla, NumColumnas, Indice, EfectosIn, EfectosColision),
    IndiceSiguiente is Indice + 1, 
    last(EfectosColision, effect(GrillaActualizada,_)),
    chequearColisionEnTodasColumnas(GrillaActualizada, NumColumnas, IndiceSiguiente, EfectosColision, EfectosOut).


/**
 * eliminarBloque(+Grilla, +Bloque, +NumColumnas, -Efectos)
 * Convierte en vacio todas las apariciones de Bloque en Grilla, 
 * luego colapsa todas las columnas para no dejar huecos y busca 
 * combinaciones generadas por las caidas.
 */
eliminarBloque(Grilla, Bloque, NumColumnas, EfectosOut) :-
    convertirAparicionesEnVacio(Bloque, Grilla, GrillaEliminado),
    EfectoEliminacion = [effect(GrillaEliminado,[])],
    colapsarTodasColumnas(0, NumColumnas, GrillaEliminado, GrillaColapsada),
    EfectoColapso = [effect(GrillaColapsada,[combo(0)])],
    append(EfectoEliminacion, EfectoColapso, PrimerEfecto),
    length(Grilla, Largo),
	PrimerColumna is Largo - NumColumnas,
    chequearColisionEnTodasColumnas(GrillaColapsada, NumColumnas, PrimerColumna, PrimerEfecto, EfectosOut),
    !.

/* reemplazar_en_indice(+Indice, +Grilla, +NuevoElem, -NuevaGrilla).*/
reemplazar_en_indice(0, [_|Tail], NuevoElem, [NuevoElem|Tail]).

reemplazar_en_indice(N, [Head|Tail], NuevoElem, [Head|Resto]) :-
    N > 0,
    N1 is N - 1,
    reemplazar_en_indice(N1, Tail, NuevoElem, Resto).

/**
 * convertirVacio(+Buscado, +Elem, -ElemNuevo)
 * Si Elem coincide con Buscado, retorna ElemNuevo. Retorna Elem en caso contrario.
*/
convertirVacio(Buscado, Buscado, '-').

convertirVacio(Buscado, Elem, Elem) :-
	Buscado \= Elem.

/**
 * convertirAparicionesEnVacio(+Elem, +ListaEntrada, -ListaSalida) 
 * Convierte todas las apariciones de Elem en ListaEntrada en el elemento vacio '-'.
 */
convertirAparicionesEnVacio(Elem, Lista, ListaSalida) :-
	maplist(convertirVacio(Elem), Lista, ListaSalida).

%_Calcula la cantidad de filas de una grilla.
%_calcularAltoGrilla(+Grilla, +CantColumnas, -Altura).
calcularAltoGrilla(Grilla, CantColumnas, Altura):-
    length(Grilla, Longitud),
    Altura is Longitud div CantColumnas.