# CORTEX

A reasoning game for teenagers. You sort evidence on a scale, put consequences in order, or guess a probability with a slider, and the game then shows you what you missed.

<p align="center"><img src="screenshot.png" width="600" alt="CORTEX running in a browser" /></p>

## The seven kinds of question

| Kind | What you do | Questions |
|---|---|---|
| Find the Flaw | Tap the phrase that breaks the argument | 4 |
| Build Your Case | Put the parts of an argument in order | 4 |
| Spot It | Pick the mistake from four answers | 4 |
| Build the Chain | Put consequences in order | 3 |
| Calibrate | Guess a probability, then see the answer | 3 |
| Fix It | Repair a bad argument | 3 |
| Weigh Evidence | Sort evidence onto a scale | 2 |

That is 23 questions, so you can see all of them in one sitting. The topics include survivorship bias, base rates, sunk costs, correlation and Goodhart's law.

<p align="center">
  <img src="screenshots/04-scale.png" width="220" alt="Sorting evidence onto a scale" />
  <img src="screenshots/05-chain.png" width="220" alt="Putting consequences in order" />
  <img src="screenshots/06-slider.png" width="220" alt="Guessing a probability" />
</p>

## Why it isn't a quiz

In a multiple-choice quiz you can guess right and learn nothing. Here I tried to make the action match the skill, so practising base rates means moving a slider to a number and finding out how far off you were. I haven't tested whether people reason better after playing.

## Run it

```bash
npm install
npm run dev
```

Then open `http://localhost:5173`. The web version is React in one file, `src/App.jsx`. It doesn't save progress between visits. The iPhone version is in `CORTEX/`.

The buttons and hearts are borrowed from Duolingo, the answer colors from Kahoot.

## License

All rights reserved. See [LICENSE](LICENSE).
