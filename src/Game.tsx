import { useEffect, useState, useRef} from 'react';
import PengineClient, { PrologTerm } from './PengineClient';
import Board from './Board';
import Block from './Block';
import { delay } from './util';
import { Modal } from './Modal';



export type Grid = (number | "-")[];
interface EffectTerm extends PrologTerm {
  functor: "effect";
  args: [Grid, EffectInfoTerm[]];
}

type EffectInfoTerm = NewBlockTerm | PrologTerm;
interface NewBlockTerm extends PrologTerm {
  functor: "newBlock";
  args: [number];
}

function Game() {

  // State
  const [pengine, setPengine] = useState<any>(null);
  const [grid, setGrid] = useState<Grid | null>(null);
  const [numOfColumns, setNumOfColumns] = useState<number | null>(null);
  const [score, setScore] = useState<number>(0);
  const [shootBlock, setShootBlock] = useState<number | null>(null);
  const [nextShootBlock, setNextShootBlock] = useState<number | null>(null);
  const [waiting, setWaiting] = useState<boolean>(false);
  const [siguienteVisible, setSiguienteVisible] = useState(false);
  const [ayudaActiva, setAyudaActiva] = useState(false);
  const [columnaAyuda, setColumnaAyuda] = useState<number | undefined>(undefined);
  const [ayudaText, setAyudaText] = useState("");
  const [messageQueue, setMessageQueue] = useState<string[]>([]);
  const [currentMessage, setCurrentMessage] = useState<string | null>(null);
  const [finDelJuego, setFinDelJuego] = useState(false);
  const colaBloquesAEliminar = useRef<number[]>([]);
  const [bloquesYaDesbloqueados, setBloquesYaDesbloqueados] = useState<number[]>([]);
  const [bloquesYaEliminados, setBloquesYaEliminados] = useState<number[]>([]);

  const enqueueMessage = (message: string) => {
  setMessageQueue(prev => [...prev, message]);
  };

  //Se utiliza para mostrar mensajes en pantalla y que no se superpongan entre si
  useEffect(() => {
  if (!currentMessage && messageQueue.length > 0) {
    // Sacar el primero de la cola y mostrarlo
    const nextMessage = messageQueue[0];
    setCurrentMessage(nextMessage);
    setMessageQueue(prev => prev.slice(1));

    // Auto-cerrar después de 4 segundos
    const timer = setTimeout(() => {
      setCurrentMessage(null);
    }, 4000);

    return () => clearTimeout(timer);
  }
  }, [messageQueue, currentMessage]);

  /*
   * Muestra los mensajes de los combos obtenidos.
   */
function mostrarMensajeCombo(combo: number) {
  const mensajeDiv = document.getElementById('mensaje-combo');

  if (!mensajeDiv)
     return;  

  mensajeDiv.textContent = `Combo x${combo}`;

  let bgColor = '#bd0000ff';

  switch(combo){
    case 3: bgColor = '#33ccff'; 
            break;
    case 4: bgColor = '#ffd700';
            break;
    case 5: bgColor = '#ff4d4d';
            break;
  }

  mensajeDiv.style.background = bgColor;

  // Mostrar con animación
  mensajeDiv.style.opacity = '1';
  mensajeDiv.style.transform = 'translate(-50%, -50%) scale(1.2)';

  // Ocultar después de 1 segundo
  setTimeout(() => {
    mensajeDiv.style.opacity = '0';
    mensajeDiv.style.transform = 'translate(-50%, -50%) scale(1)';
  }, 1000);
}

  //Se encarga de ocultar el booster bloque siguiente al pasar algunos segundos. 
  useEffect(() => {
    let timer: NodeJS.Timeout;

    if (siguienteVisible) {
      timer = setTimeout(() => {
        setSiguienteVisible(false);
      }, 10000);
    }

    return () => clearTimeout(timer);
  }, [siguienteVisible]);

  useEffect(() => {
    // This is executed just once, after the first render.
    connectToPenginesServer();
  }, []);

  useEffect(() => {
    if (pengine) {
      // This is executed after pengine was set.
      initGame();
    }
  }, [pengine]);

  async function connectToPenginesServer() {
    setPengine(await PengineClient.create()); // Await until the server is initialized
  }

  async function initGame() {
    const queryS = 'init(Grid, NumOfColumns), randomBlock(Grid, Block), randomBlock(Grid, NextBlock)';
    const response = await pengine!.query(queryS);
    setGrid(response['Grid']);
    setShootBlock(response['Block']);
    setNextShootBlock(response['NextBlock']);
    setNumOfColumns(response['NumOfColumns']);
  }

  /**
   * Called when the player clicks on a lane.
   */
  async function handleLaneClick(lane: number) {
    // No effect if waiting.
    if (waiting) {
      return;
    }
    /*
    Build Prolog query, which will be something like:
    shoot(2, 2, [4,2,8,64,32,2,-,-,4,16,-,-,-,-,2,-,-,-,-,16,-,-,-,-,2,-,-,-,-,-,-,-,-,-,-], 5, Effects), last(Effects, effect(RGrid,_)), randomBlock(RGrid, Block).
    */
    const gridS = JSON.stringify(grid).replace(/"/g, '');
    const queryS = `shoot(${shootBlock}, ${lane}, ${gridS}, ${numOfColumns}, Effects), last(Effects, effect(RGrid,_)), randomBlock(RGrid, Block)`;
    setWaiting(true);
    const response = await pengine.query(queryS);    
    if (response) {      
      animateEffect(response['Effects']);
      setShootBlock(nextShootBlock);
      setNextShootBlock(response['Block']);
    } else {
      setWaiting(false);
    }

    //Chequea el fin del juego
    const effects = response['Effects'];
    const effect = effects[effects.length-1];   
    const [effectGrid, effectInfo] = effect.args;
    const prologList = JSON.stringify(effectGrid).replace(/"/g, '');
    const queryS2 = `finDeJuego(${numOfColumns}, ${prologList})`;
    const response2 = await pengine.query(queryS2);   
    if (response2) {      
      if (response2['more'] === true){
        enqueueMessage("Fin del juego :(");
        setWaiting(true);
        setFinDelJuego(true);
      }
    }
    setAyudaActiva(false);
    setColumnaAyuda(undefined);
  }
  
  /**
   * Displays each grid of the sequence as the current grid in 1sec intervals, and considers the other effect information.
   * @param effects The list of effects to be animated.
   */
  async function animateEffect(effects: EffectTerm[]) {
    const effect = effects[0];   
    const [effectGrid, effectInfo] = effect.args;
    setGrid(effectGrid);
    effectInfo.forEach((effectInfoItem) => {
      const { functor, args } = effectInfoItem;
      switch (functor) {
        case 'newBlock':
          setScore(score => score + args[0]);
          break;
        case 'combo':
          if (args[0] >= 3){
            mostrarMensajeCombo(args[0]);
          }
          break;
        case 'bloqueAgregado':
          if (!bloquesYaDesbloqueados.includes(args[0])){
            enqueueMessage("Nuevo bloque desbloqueado! N°"+args[0]);
            setBloquesYaDesbloqueados(prev => [...prev, args[0]]);
          }
          break;
        case 'bloqueEliminado':
          if (!bloquesYaEliminados.includes(args[0])){
            enqueueBloqueAEliminar(args[0]);
            setBloquesYaEliminados(prev => [...prev, args[0]]);
            enqueueMessage("Se ha eliminado el bloque N°"+args[0]);
          }

          if (shootBlock === args[0]){
              handleShootBlockEliminated();
          }
          break;
        default:
          break;
      }
    });
    const restRGrids = effects.slice(1);
    if (restRGrids.length === 0) {
      setWaiting(false);

      if (colaBloquesAEliminar.current.length != 0){
        limpiarBloquesEliminados(effectGrid);
      }
      
      return;
    }
    await delay(1000);
    animateEffect(restRGrids);
  }

  /**
   * Se encarga de manejar el caso en que haya un bloque para lanzar que haya sido eliminado
   * en la jugada anterior.
   */
  async function handleShootBlockEliminated(){
    const gridActual = JSON.stringify(grid).replace(/"/g, '');
    const querySBE= `randomBlock(${gridActual}, NewBlock)`;
    const response = await pengine.query(querySBE);
    if (response){
        setShootBlock(response['NewBlock']);
    }
  }

  function enqueueBloqueAEliminar(bloqueParaEliminar:number){
      colaBloquesAEliminar.current.push(bloqueParaEliminar);
  }

  function desencolarBloqueAEliminar() {
      colaBloquesAEliminar.current.shift();
}

/*
 * Se encarga de eliminar los bloques ya eliminados del tablero de juego.
*/
  async function limpiarBloquesEliminados (grillaVieja: Grid | null) {
    await delay(9000);
    const grillaConBloquesAntiguos = JSON.stringify(grillaVieja).replace(/"/g, '');
    const queryEliminar = `eliminarBloque(${grillaConBloquesAntiguos}, ${colaBloquesAEliminar.current[0]}, ${numOfColumns}, EffectsOut)`;
    setWaiting(true);
    const responseEliminar = await pengine.query(queryEliminar);    
    if (responseEliminar) {  
      const efectos = responseEliminar['EffectsOut'];
      desencolarBloqueAEliminar();
      animateEffect(efectos);
    } else {
      setWaiting(false);
    }
  }

  function mostrarSiguienteBloque(){
    if (!finDelJuego){
      setSiguienteVisible(true);
    }
  }

  async function mostrarAyuda(){
    if (!finDelJuego && !waiting){
      const grillaActual = JSON.stringify(grid).replace(/"/g, '');
      const queryAyuda = `boosterHint(${shootBlock}, ${grillaActual}, ${numOfColumns}, AyudaEffects)`;
      setWaiting(true);
      const response3 = await pengine.query(queryAyuda);   
      let mejorColumna = 0; 
      let maximoPuntaje = 0;

      if (response3) {      
        const ayudaEffects = response3['AyudaEffects'];
        let nuevoTextoAyuda = "";
        for (let i = 0; i < ayudaEffects.length; i++){
            const efecto = ayudaEffects[i];
            const args = efecto.args;
            const [columna, puntaje] = args;

            if (puntaje > maximoPuntaje){
              mejorColumna = columna;
              maximoPuntaje = puntaje;
            }

            nuevoTextoAyuda += " "+puntaje;
        }
        setAyudaText(nuevoTextoAyuda);

      } else {
        setWaiting(false);
      }

      setWaiting(false);
      setAyudaActiva(true);
      if (mejorColumna > 0){
          setColumnaAyuda(mejorColumna);
      }
  }
  }

  if (grid === null) {
    return null;
  }
  return (
    <div className="game">
      <div className="header">
        {ayudaActiva && <div className="boosterHintColumna">{ayudaText}</div>}
        {!ayudaActiva && <div className="score">{score}</div>}
      </div>
      <Board
        grid={grid}
        numOfColumns={numOfColumns!}
        onLaneClick={handleLaneClick}
        ayudaActiva={ayudaActiva}
        columnaAyuda={columnaAyuda}
      /> 
      {currentMessage && (
        <Modal
          message={currentMessage}
          onClose={() => setCurrentMessage(null)}
        />
      )}
      <div id="mensaje-combo"></div>
      <div className='footer'>
        <button className="button-19" title= "Muestra cuál es el mejor movimiento que genera más puntaje para el próximo bloque." role="button" onClick={mostrarAyuda} >Pista de jugada</button>
        <div className='blockShoot' title="Bloque a lanzar en este turno"> 
          <Block value={shootBlock!} position={[0, 0]} />
        </div>
        {siguienteVisible && (<div className='nextBlock' title="Siguiente bloque a lanzar en el proximo turno" style={{display: siguienteVisible ? 'flex' : 'none' }}>
          <Block value={nextShootBlock!} position={[0, 0]} />
        </div>)}
        <button className="button-19" id="boosterSiguienteBloque" title="Muestra por unos breves segundos cuál es el bloque siguiente." role="button" onClick={mostrarSiguienteBloque} >Mostrar siguiente</button>
      </div>
    </div>
  );
}
// el segundo shootbloq seria el proximo a lanzarse
export default Game;