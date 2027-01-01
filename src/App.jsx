import { useEffect, useRef, useState } from "react";
import { ROUNDS } from "./rounds.js";
import { Carton } from "./Carton.jsx";
import { sound } from "./sound.js";
import "./style.css";

const EGGS = 5;
const KINDS = [
  { type: "highlight", name: "Find the Flaw", desc: "Tap what breaks the argument" },
  { type: "classic", name: "Spot It", desc: "Pick the mistake" },
  { type: "chain", name: "Build the Chain", desc: "Say what happens next" },
  { type: "slider", name: "Calibrate", desc: "Guess the odds" },
  { type: "scale", name: "Weigh Evidence", desc: "Sort it onto a scale" },
  { type: "rewrite", name: "Fix It", desc: "Repair a bad argument" },
  { type: "persuade", name: "Build Your Case", desc: "Put an argument in order" },
];

const shuffle = list => {
  const a = [...list];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
};
const plural = (n, one, many = one + "s") => `${n} ${n === 1 ? one : many}`;
const WORDS = ["no", "one", "two", "three", "four"];

/* ── the seven kinds of question ── */

// Tap the parts that break the argument
function Highlight({ r, answer, done }) {
  const [on, setOn] = useState([]);
  const need = r.flawIdx.length;
  const toggle = i => { sound.tap(); setOn(o => o.includes(i) ? o.filter(x => x !== i) : [...o, i]); };
  return <>
    <p className="ask">Tap the {need === 1 ? "part that breaks" : `${WORDS[need]} parts that break`} it</p>
    <div className="line">
      {r.text.map((t, i) => {
        const bad = r.flawIdx.includes(i);
        const look = !done ? (on.includes(i) ? "on" : "") : bad ? "right" : on.includes(i) ? "wrong" : "faded";
        return <button key={i} className={`card ${look}`} disabled={done} aria-pressed={on.includes(i)} onClick={() => toggle(i)}>{t}</button>;
      })}
    </div>
    {!done && <button className="main" disabled={on.length !== need} onClick={() => answer(r.flawIdx.every(i => on.includes(i)))}>Check</button>}
  </>;
}

// Put each piece of evidence on a side
function Scale({ r, answer, done }) {
  const [side, setSide] = useState({});
  const weigh = s => r.cards.reduce((sum, c, i) => side[i] === s ? sum + c.weight : sum, 0);
  const tilt = Math.max(-14, Math.min(14, (weigh("right") - weigh("left")) * 2.4));
  const check = () => answer(r.cards.filter((c, i) => side[i] === c.side).length >= Math.ceil(r.cards.length * 0.6));
  return <>
    <div className="beam" aria-hidden="true">
      <svg viewBox="0 0 400 132">
        <path d="M200 40l26 88h-52z" fill="#8c0070" />
        <g style={{ transform: `rotate(${tilt}deg)`, transformOrigin: "200px 42px" }}>
          <rect x="44" y="36" width="312" height="12" rx="6" fill="#f6d050" />
          {["left", "right"].map((s, k) => <g key={s} transform={`translate(${k ? 340 : 60} 48)`}>
            <path d="M0 0l-44 40h88z" fill="none" stroke="#ffe894" strokeWidth="3" />
            <path d="M-52 40h104q-10 20-52 20t-52-20z" fill="#f6d050" />
          </g>)}
        </g>
      </svg>
      <div className="ends"><b>{r.left.label}</b><b>{r.right.label}</b></div>
    </div>
    {r.cards.map((c, i) => <div className="sort" key={i}>
      <span>{c.text}</span>
      <div>{["left", "right"].map(s => {
        const on = side[i] === s;
        const look = !done ? (on ? "on" : "") : s === c.side ? "right" : on ? "wrong" : "";
        return <button key={s} className={look} disabled={done} aria-pressed={on} onClick={() => { sound.tap(); setSide({ ...side, [i]: s }); }}>{r[s].label}</button>;
      })}</div>
    </div>)}
    {!done && <button className="main" disabled={Object.keys(side).length < r.cards.length} onClick={check}>Weigh it</button>}
  </>;
}

// Put the pieces in order. Used for consequences and for arguments.
function Order({ ask, items, pass, answer, done }) {
  const [order] = useState(() => shuffle(items.map((_, i) => i)));
  const [put, setPut] = useState([]);
  const add = i => { sound.tap(); setPut([...put, i]); };
  return <>
    <p className="ask">{ask}</p>
    {put.length > 0 && <div className="stack">
      {put.map((i, at) => {
        const ok = items[i].order === at;
        return <button key={i} className={`card ${!done ? "on" : ok ? "right" : "wrong"}`} disabled={done} title={done ? undefined : "Take it back out"}
          onClick={() => { sound.tap(); setPut(put.filter(x => x !== i)); }}>
          <span className="num">{at + 1}</span>{items[i].text}
          {done && !ok && <span className="mark">goes {items[i].order + 1}</span>}
        </button>;
      })}
    </div>}
    {!done && <div className="stack">
      {order.filter(i => !put.includes(i)).map(i => <button key={i} className="card" onClick={() => add(i)}>{items[i].text}</button>)}
    </div>}
    {!done && put.length === items.length &&
      <button className="main" onClick={() => answer(put.filter((i, at) => items[i].order === at).length >= pass)}>Check</button>}
  </>;
}

// Guess a number, then see the real one
function Slider({ r, answer, done }) {
  const [val, setVal] = useState(75); // no answer sits here
  const unit = r.shown ? "" : "%";
  return <>
    <p className="ask">{r.question}</p>
    <div className="guess">{val}{unit}</div>
    <div>
      <input type="range" min={0} max={100} value={val} disabled={done} aria-label={r.question} onChange={e => setVal(+e.target.value)} />
      <div className="ends" aria-hidden="true"><span>0{unit}</span><span>100{unit}</span></div>
    </div>
    {done ? <p className="ask">You said {val}{unit}. It's {r.shown ?? `about ${r.answer}%`}.</p>
      : <button className="main" onClick={() => answer(Math.abs(val - r.answer) <= r.tolerance)}>That's my guess</button>}
  </>;
}

// Here is the repair. Which part does it replace?
function Rewrite({ r, answer, done }) {
  const [pick, setPick] = useState(null);
  return <>
    <p className="ask">Which part should this replace?</p>
    <div className="line"><div className={`card ${done ? "right" : "on"}`}>{r.fix.to}</div></div>
    <div className="stack">
      {r.original.map((t, i) => {
        const bad = i === r.fix.from;
        return <button key={i} className={`card ${!done ? "" : bad ? "faded struck" : pick === i ? "wrong" : "faded"}`} disabled={done}
          onClick={() => { setPick(i); answer(bad); }}>{t}</button>;
      })}
    </div>
  </>;
}

function Classic({ r, answer, done }) {
  const [pick, setPick] = useState(null);
  // The right answer is written first in the data, so the four are shown in a new order each time.
  const [order] = useState(() => shuffle(r.o.map((_, i) => i)));
  return <>
    <p className="ask">{r.pr}</p>
    <div className="stack">
      {order.map(i => <button key={i} className={`card ${!done ? "" : i === r.a ? "right" : pick === i ? "wrong" : "faded"}`} disabled={done}
        onClick={() => { setPick(i); answer(i === r.a); }}>{r.o[i]}</button>)}
    </div>
  </>;
}

const TAGS = { hook: "Hook", problem: "Problem", stakes: "Stakes", solution: "Solution", evidence: "Evidence", action: "Action" };

function Question(props) {
  const { r } = props;
  switch (r.type) {
    case "highlight": return <Highlight {...props} />;
    case "scale": return <Scale {...props} />;
    case "chain": return <Order {...props} ask={r.prompt} items={r.steps} pass={r.steps.length} />;
    case "persuade": return <Order {...props} ask="Tap them in the most persuasive order" items={r.blocks} pass={Math.ceil(r.blocks.length * 0.65)} />;
    case "slider": return <Slider {...props} />;
    case "rewrite": return <Rewrite {...props} />;
    default: return <Classic {...props} />;
  }
}

/* ── a game ── */

function Game({ type, onHome, onAgain }) {
  const [deck] = useState(() => shuffle(type === "all" ? ROUNDS : ROUNDS.filter(r => r.type === type)).slice(0, 10));
  const [at, setAt] = useState(0);
  const [result, setResult] = useState(null); // null, true or false
  const [run, setRun] = useState(0);
  const [best, setBest] = useState(0);
  const [points, setPoints] = useState(0);
  const [cobras, setCobras] = useState(0);
  const [learned, setLearned] = useState([]);
  const [over, setOver] = useState(false);
  const told = useRef(null), top = useRef(null);
  const r = deck[at];

  useEffect(() => { top.current?.focus({ preventScroll: true }); window.scrollTo(0, 0); }, [at, over]);
  useEffect(() => {
    if (result === null) return;
    const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
    told.current?.scrollIntoView({ block: "nearest", behavior: calm ? "auto" : "smooth" });
  }, [result]);

  const answer = ok => {
    setResult(ok);
    if (ok) {
      const n = run + 1;
      setRun(n); setBest(b => Math.max(b, n)); setPoints(p => p + 12 + Math.min(n, 7) * 6); setLearned(l => [...l, r.w]);
      sound.right(n);
    } else { setRun(0); setCobras(c => c + 1); sound.wrong(); }
  };
  const next = () => {
    if (cobras >= EGGS || at + 1 >= deck.length) setOver(true);
    else { setAt(at + 1); setResult(null); }
  };

  if (over) return <main className="page">
    <Carton cobras={cobras} big>
      <h1 ref={top} tabIndex={-1} style={{ outline: "none", fontSize: cobras >= EGGS ? "clamp(34px,9vw,54px)" : undefined }}>
        {cobras >= EGGS ? "You run a cobra farm" : cobras === 0 ? "No cobras" : plural(cobras, "cobra")}
      </h1>
      <p>{learned.length} of {at + 1} right</p>
    </Carton>
    <p className="score">{plural(points, "point")}{best > 1 && `. Longest run: ${best}`}</p>
    <button className="main" onClick={onAgain}>Play again</button>
    {learned.length > 0 && <div className="stack">
      <p className="ask">What you got right</p>
      <div className="pills">{learned.map(w => <span key={w}>{w}</span>)}</div>
    </div>}
    <button className="quiet" onClick={onHome}>Pick another game</button>
  </main>;

  return <main className="page playing">
    <div className="top">
      <button className="quiet" onClick={onHome}>Leave</button>
      <span ref={top} tabIndex={-1} style={{ outline: "none" }}>{at + 1} of {deck.length}</span>
      <span>{plural(points, "point")}</span>
    </div>
    <Carton cobras={cobras}>
      <h2>{r.q ?? r.setup}</h2>
      {(r.detail || r.n) && <p>{r.detail ?? r.n}</p>}
    </Carton>
    {/* The key starts each question fresh when two of the same kind come in a row. */}
    <section className="stack" key={at}><Question r={r} answer={answer} done={result !== null} /></section>
    <div aria-live="polite" ref={told}>
      {result !== null && <div className="told">
        <h3 className={result ? "yes" : "no"}>{result ? (run > 1 ? `Right, ${run} in a row` : "Right") : "A cobra hatched"}</h3>
        <p><b>{r.w}.</b> {r.explain ?? r.l}</p>
        {r.type === "persuade" && <ol>{[...r.blocks].sort((a, b) => a.order - b.order).map(b => <li key={b.order}><b>{TAGS[b.tag]}:</b> {b.text}</li>)}</ol>}
        <button className="main" onClick={next}>{cobras >= EGGS || at + 1 >= deck.length ? "See how you did" : "Next"}</button>
      </div>}
    </div>
  </main>;
}

function Home({ onPlay }) {
  const [on, setOn] = useState(sound.on);
  return <main className="page">
    <Carton big>
      <h1>Cortex</h1>
      <p>Ten questions about bad reasoning. Every mistake hatches a cobra.</p>
    </Carton>
    <button className="main" onClick={() => onPlay("all")}>Play</button>
    <p className="ask">Or just one kind</p>
    <div className="kinds">
      {KINDS.map(k => <button key={k.type} className="card" onClick={() => onPlay(k.type)}><b>{k.name}</b><span>{k.desc}</span></button>)}
    </div>
    <button className="quiet" aria-pressed={on} onClick={() => { sound.on = !on; setOn(!on); }}>Sound is {on ? "on" : "off"}</button>
  </main>;
}

export default function App() {
  const [game, setGame] = useState(null); // { type, n }
  if (!game) return <Home onPlay={type => { sound.tap(); setGame({ type, n: 0 }); }} />;
  return <Game key={game.n} type={game.type} onHome={() => setGame(null)} onAgain={() => setGame({ ...game, n: game.n + 1 })} />;
}
