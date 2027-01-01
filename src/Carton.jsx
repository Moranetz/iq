import { useId } from "react";

/* One egg in the carton. When you get something wrong it hatches. */
export function Egg({ hatched }) {
  const id = useId();
  return (
    <svg viewBox="0 0 100 130" className={hatched ? "egg hatched" : "egg"} aria-hidden="true">
      <ellipse cx="50" cy="114" rx="40" ry="13" fill="#b9780f" />
      {!hatched && <>
        <ellipse cx="50" cy="80" rx="32" ry="40" fill="#fff" />
        <path d="M50 120a32 40 0 0 0 30-54c2 30-22 44-52 38 6 10 14 16 22 16z" fill="#e6d9cf" />
        <ellipse cx="40" cy="58" rx="9" ry="6" fill="#fff" />
      </>}
      {hatched && <>
        <path d="M21 84l9-12 7 11 8-13 9 13 8-12 9 12 8-10-4 30H24z" fill="#cdbcb0" />
        <g className="cobra">
          <clipPath id={id}><path d="M50 28C36 31 18 44 14.5 51c6 14 23 16 27.5 34v32h17V86c4-19 18-21 24.5-35C80 44 64 31 50 28z" /></clipPath>
          <path d="M50 22C34 26 13 41 10 51c5 17 25 17 29 33v32h24V86c4-18 22-18 27-35-3-10-24-25-40-29z" fill="#15913f" />
          <g clipPath={`url(#${id})`}>
            <rect x="15" y="30" width="70" height="90" fill="#f8e3b4" />
            {[44, 52, 60, 68, 76, 84, 92, 100].map(y => <path key={y} d={`M12 ${y}q38 8 76 0`} stroke="#e29a3c" strokeWidth="2" fill="none" />)}
          </g>
          <ellipse cx="50" cy="25" rx="21" ry="17" fill="#1ba64b" />
          <path d="M42 32h.1M58 32h.1" stroke="#0c6b2c" strokeWidth="3" strokeLinecap="round" />
          <circle cx="35" cy="18" r="9" fill="#fff" /><circle cx="65" cy="18" r="9" fill="#fff" />
          <circle cx="37" cy="19" r="4.6" fill="#1c0a14" /><circle cx="63" cy="19" r="4.6" fill="#1c0a14" />
          <path d="M50 37v9m0 0l-5 6m5-6l5 6" stroke="#f0323c" strokeWidth="3.4" strokeLinecap="round" fill="none" />
        </g>
        <path d="M18 88l8-9 7 12 8-12 9 13 9-13 8 12 8-11 7 9c0 20-14 31-32 31S18 108 18 88z" fill="#fff" />
        <path d="M82 89c0 20-14 30-32 30-8 0-15-2-20-6 24 4 42-4 46-27z" fill="#e6d9cf" />
      </>}
    </svg>
  );
}

/* The lid carries the question. The tray carries your eggs. */
export function Carton({ children, cobras = 0, total = 5, big }) {
  return (
    <div className={big ? "carton big" : "carton"}>
      <div className="lid"><div className="lid-in">{children}</div></div>
      <div className="tray" role="img" aria-label={`${total - cobras} eggs, ${cobras} ${cobras === 1 ? "cobra" : "cobras"}`}>
        {Array.from({ length: total }, (_, i) => <Egg key={i} hatched={i < cobras} />)}
      </div>
    </div>
  );
}
