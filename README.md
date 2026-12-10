# The Diploma Dividend

This is my individual submission to the **CAUSE Data Scrollytelling contest**, created
as extra credit for IDS 702 (Modeling and Representation of Data) at Duke University.

**Story and analysis by Tsaone Tapologo.**

## What I did

I built an interactive scrollytelling story that explores education, weekly earnings,
and sex among U.S. wage and salary workers aged 25–64, using the 2024 CPS Merged
Outgoing Rotation Group (MORG) extract from NBER — the same dataset my team and I are
analyzing for our IDS 702 course project.

For this submission:

- I wrote the narrative and designed the story arc — from the overall shape of weekly
  pay, to the education "ladder," to the pay gap that persists at every rung.
- I worked on the data cleaning and analysis in R, computing survey-weighted medians
  so every number in the story comes straight from the data (nothing is hard-coded).
- I created all five figures with ggplot2 and styled them with a consistent,
  colorblind-safe palette.
- I built the scrollytelling experience with [Quarto](https://quarto.org) and the
  [Closeread](https://closeread.dev) extension, using sticky figures, scroll-triggered
  steps, and pan/zoom focus effects.
- I also produced a static Word-document version of the story for readers who prefer
  a linear format.

## Files

| File | What it is |
| --- | --- |
| `index.qmd` | The scrollytelling story I authored (Quarto + Closeread) |
| `story_plots.R` | My data prep and ggplot figures (all numbers are computed here) |
| `story-word.qmd` | The static Word companion I wrote with the same narrative |
| `_extensions/` | The Closeread Quarto extension |

## Data

I use `morg24.dta` from
[NBER CPS MORG](https://www.nber.org/research/data/current-population-survey-cps-merged-outgoing-rotation-group-earnings-data)
(direct link: <https://data.nber.org/morg/annual/morg24.dta>). Place it in this folder
or the repo root — I keep the data file out of git because it is large and publicly
available.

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
