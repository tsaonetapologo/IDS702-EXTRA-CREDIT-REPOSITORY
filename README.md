# Does Money Buy Happiness?

This is my individual submission to the **CAUSE Data Scrollytelling contest**, created
as extra credit for IDS 702 (Modeling and Representation of Data) at Duke University.

**Story and analysis by Tsaone Tapologo.**

## What I did

I built an interactive scrollytelling story that asks whether money buys happiness,
using the 2024 General Social Survey (NORC, Release 3a) — the same dataset my team
and I analyzed for our IDS 702 final report.

For this submission:

- I wrote the narrative and designed the story arc — from the national mood, to the
  seemingly obvious income–happiness climb, to the confounder reveal (marriage), to
  the adjusted results where the climb disappears.
- I worked on the data cleaning and analysis in R, reproducing our team's
  survey-weighted proportional-odds model (with an income-by-sex interaction and the
  GSS complex sample design) and computing adjusted shares by g-computation, so every
  number in the story is computed from the data — nothing is hard-coded.
- I verified my replication against our final report: sample size (3,404), odds
  ratios (income 1.04, interaction 0.99), raw shares (17% vs 27%), marriage rates
  (21% vs 72%), and adjusted shares (20–22%; married 30% vs never married 14%) all
  match.
- I created all five figures with ggplot2 and styled them with a consistent,
  colorblind-safe palette.
- I built the scrollytelling experience with [Quarto](https://quarto.org) and the
  [Closeread](https://closeread.dev) extension, using sticky figures,
  scroll-triggered steps, and zoom focus effects.
- I also produced a static Word-document version of the story for readers who prefer
  a linear format.

## Files

| File | What it is |
| --- | --- |
| `index.qmd` | The scrollytelling story I authored (Quarto + Closeread) |
| `index.html` | The rendered, self-contained story (served via GitHub Pages) |
| `story_plots.R` | My data prep, model, and ggplot figures (all numbers are computed here) |
| `story-word.qmd` | The static Word companion I wrote with the same narrative |
| `_extensions/` | The Closeread Quarto extension |

## Data

I use the 2024 General Social Survey cross-section, Release 3a, from
[NORC at the University of Chicago](https://gss.norc.org/get-the-data.html)
(`GSS2024.dta`). Place it in this folder or the repo root — I keep the data file out
of git because it is publicly available from NORC.

## How I render it

```sh
quarto render index.qmd        # interactive story -> index.html (self-contained)
quarto render story-word.qmd   # Word companion    -> story-word.docx
```

## How I publish it

`index.html` is fully self-contained, so I commit it to this repo and serve it with
GitHub Pages (Settings → Pages → Deploy from branch → `main` / root). The story goes
live at `https://tsaonetapologo.github.io/IDS702-EXTRA-CREDIT-REPOSITORY/`.

Contest submission form: <https://forms.gle/evgmhLSTAR6raE5v7> (Fall deadline:
**December 18**).

## Related work

The team project this story grew out of lives at
[Mark7569/IDS-702_Project](https://github.com/Mark7569/IDS-702_Project).
