# CORTEX

<img src="docs/cash-for-cobras.jpg" width="440" alt="An egg carton of hatching baby cobras. The lid says CASH FOR COBRAS.">

A test can be right 99% of the time and wrong about almost everyone it flags.

In this game Priya tests positive for a disease that one person in 10,000 has. You drag a slider to say how worried she should be, and most of the scale is wrong: the answer is about 1%, because the healthy people who get a false alarm far outnumber the sick.

It's a reasoning game for teenagers, on the web and iPhone. You start with a carton of eggs, and every mistake hatches a cobra. Being told a rule and using it are different skills, so each kind of question makes you do something. You tap the words that break an argument, weigh evidence on a scale, or work out what happens after a town starts paying for dead cobras.

The game slipped on its own subject. Its scale used to tip the wrong way, two of its facts had no source I could find, the right multiple-choice answer was always the first one, and Fix It said you were right whatever you did. Those are fixed. It has 23 questions, so you can finish it in one sitting, and nobody has measured whether that sitting does any good.

<p align="center"><img src="screenshot.png" width="600" alt="The front page in a browser: an open egg carton with five eggs, and a list of the seven kinds of question" /></p>

## The seven kinds of question

| Kind | What you do | Questions |
|---|---|---|
| Find the Flaw | Tap the words that break the argument | 4 |
| Build Your Case | Put the parts of an argument in order | 4 |
| Spot It | Pick the mistake from four answers | 4 |
| Build the Chain | Put consequences in order | 3 |
| Calibrate | Guess a probability, then see the answer | 3 |
| Fix It | Find the part a better line should replace | 3 |
| Weigh Evidence | Sort evidence onto a scale | 2 |

The topics include survivorship bias, base rates, sunk costs, correlation and Goodhart's law.

<p align="center">
  <img src="screenshots/03-highlight.png" width="220" alt="Find the Flaw: a wrong answer, and the first egg has hatched into a cobra" />
  <img src="screenshots/04-scale.png" width="220" alt="Weigh Evidence: sorting five pieces of evidence onto a scale" />
  <img src="screenshots/06-slider.png" width="220" alt="Calibrate: guessing a number by sliding an egg along a bar" />
</p>

## Why it isn't a quiz

In a multiple-choice quiz you can guess right and learn nothing. Here I tried to make the action match the skill, so practising base rates means moving a slider to a number and finding out how far off you were.

## Run it

```bash
npm install
npm run dev
```

Then open `http://localhost:5173`. The web version is React: the screens are in `src/App.jsx` and the questions are in `src/rounds.js`. It doesn't save progress between visits. The iPhone version is in `CORTEX/`. It does, and adds a daily game of five questions and three eggs.

## License

All rights reserved. See [LICENSE](LICENSE).
