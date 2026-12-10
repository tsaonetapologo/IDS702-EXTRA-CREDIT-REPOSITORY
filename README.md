# The Diploma Dividend

An interactive data scrollytelling story for the **CAUSE Data Scrollytelling contest**
(IDS 702 extra credit, individual submission by Tsaone Tapologo).

The story explores education, weekly earnings, and sex among U.S. wage and salary
workers aged 25–64 using the 2024 CPS Merged Outgoing Rotation Group (MORG) extract
from NBER — the same dataset as the IDS 702 team project.

## Files

| File | Purpose |
| --- | --- |
| `index.qmd` | The scrollytelling story (Quarto + [Closeread](https://closeread.dev)) |
| `story_plots.R` | Shared data prep and ggplot figures (all numbers computed here) |
| `story-word.qmd` | Static Word-document companion with the same narrative |
| `_extensions/` | The Closeread Quarto extension |

## Data

Download `morg24.dta` from
[NBER CPS MORG](https://www.nber.org/research/data/current-population-survey-cps-merged-outgoing-rotation-group-earnings-data)
(direct link: <https://data.nber.org/morg/annual/morg24.dta>) and place it in this
folder or the repo root. The data file is **not** committed to git.

## Render

```sh
quarto render index.qmd        # interactive story -> index.html (self-contained)
quarto render story-word.qmd   # Word companion    -> story-word.docx
```

## Publish (GitHub Pages)

`index.html` is fully self-contained. Commit it to the publishing repo, then in
GitHub: Settings → Pages → Deploy from branch → `main` / root. The story will be
live at `https://<user>.github.io/<repo>/`.

Submit the live URL to the contest: <https://forms.gle/evgmhLSTAR6raE5v7>
(Fall deadline: **December 18**).
