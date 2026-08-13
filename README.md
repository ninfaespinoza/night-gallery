# The Night Gallery

Twelve paintings, hung in a dark room, cut into jigsaw puzzles. Pick one off
the wall and put it back together.

`index.html` is a single self-contained file — no build step to run it, no
server, no network. The twelve pictures are embedded in it as data URIs, so it
works from a folder, from a drag-and-drop host, or with the wifi off.

## Editing it

**Edit `template.html`, not `index.html`.** `index.html` is generated:

```
powershell -ExecutionPolicy Bypass -File build.ps1
```

`build.ps1` resizes the twelve source PNGs in `Downloads\Images Jigzaw` to
1100px wide, re-encodes them as JPEG at quality 84, and injects them into the
template. The originals are ~2.5 MB each — 30 MB in total, far too much for one
file. At 1100px they come to 2.0 MB, which is 2.9 MB once base64 adds its third,
and 1100px is still more than the board is ever drawn at.

It also picks a colour for each frame's glow. The first version averaged the
whole picture and produced twelve identical beiges, because opposite colours
cancel out. It now buckets pixels by hue, weights each by how vivid it is, and
takes the winning bucket's own average — which gives Haring his red, Frida her
blue and Warhol his yellow.

## The pictures

Every one is an **AI-generated tribute**, painted after the artist named on the
plaque. None is a photograph of an original work, and the page says so under
the gallery. Van Gogh, Monet, Dalí, Picasso, Kahlo, Degas, Manet, Warhol,
Basquiat, Haring, Banksy, Koons.

## Type

**Kensington was asked for and is not a system font**, and this file fetches
nothing — so it is named first in all three stacks and will be picked up the
moment it is installed, but it is not what renders today. To embed it properly
the font file itself is needed, and a desktop licence generally does not cover
publishing a face on a web page.

What renders is four roles, all of them faces that are actually present:

| role | face | used for |
|---|---|---|
| gothic | **Old English Text MT** | the masthead and the win card, nothing else |
| display | **Bodoni MT** | painting titles, the clock, the score |
| titling | **Engravers MT** | plaques, labels, buttons — caps only |
| body | **Book Antiqua** | notes, descriptions, controls |

Blackletter is used for **one big word at a time**, the way the reference tee
does it — a page set in it would be unreadable. It is also never italicised:
blackletter has no true italic, and the browser would synthesise a slanted one
that reads as a mistake.

A Didone for display because its hairline thin-to-thick is the same line as the
gold filigree; an engraved caps face for the plaques because that is literally
what museum plaques are set in; a warm old-style for reading, since neither of
the other two is comfortable at 14px on black.

Verified by measurement, not by looking: a missing face renders in the generic
fallback, so each was checked against the width of `serif` and of Georgia.
Kensington measures **exactly** the generic serif width — absent, confirmed.
The three roles measure 436, 631 and 445 against Georgia's 439 — none of them
fell back.

Engravers MT is **44% wider than Georgia**, which is why the letter-spacing on
every label came down when it went in. Checked at 375px: no label clipped, no
artist name wrapped — not even "Jean-Michel Basquiat" — and no horizontal
scroll.

Each chain ends in Georgia, so a phone or a Mac without the Microsoft Office
fonts still gets a serif and not a system sans. The page will not look identical
on every machine; it will look right on all of them.

## Look

**Romantasy over filigree.** The bones are still filigree — hairline scrollwork,
double rules — but the palette, the type and half the ornament now come from
the reference: a black tee with a blackletter word, Victorian engraved cherubs,
pink lilies, sage foliage, amber bells and a sunburst.

The two are combined rather than swapped. Every card frame carries **a filigree
scroll on one diagonal and a floral spray on the other** — literally the two
styles on the same object.

### The palette

Four given colours. Everything on the page is one of them, a tint of one, or a
shade of one.

| | | |
|---|---|---|
| deep | `#0F2E40` | the ground and the puzzle table |
| slate | `#47495A` | the foliage — there is no green here |
| clay | `#A66F63` | rules, borders, ornament |
| peach | `#D89C7C` | the sunburst, labels, small type |

**The ground is no longer black.** It is the deep teal, which is dark enough to
keep the night in *Night Gallery* but warms the whole page. That one change
broke two things, and both had to be measured to find:

- **Five text roles fell under contrast minimum.** Clay is a mid-tone: as text
  on the deep it lands at **3.94:1**, under the 4.5:1 floor for small type. Clay
  now keeps the rules, borders and ornament, where minimums do not apply, and
  every small label moved to the peach. The win card's panel had the same
  problem from the other direction — it was lighter than the page, so the same
  text lost contrast against it, and it was darkened to `#273140`. Audited
  across the gallery, the win card and the HUD: **nothing below 5.55:1**.

- **The sunburst all but vanished**, from a 22-level separation down to 6. The
  old ground read at luminance 19; the deep teal reads at 41, so the same ray
  washes out. Recolouring to peach at the old alpha changed nothing — *clay at
  .18 and peach at .11 land within one level of each other*, because the green
  channel carries luminance and both mixes arrive at the same green. Peach adds
  ~126 luminance per unit alpha over this ground, so `.18` buys back the missing
  levels. Measured at **19 levels, a ratio of 1.33**, sampling only where a ray
  is actually visible — the first measurement averaged in points that landed on
  the board, where no ray shows at all, and was diluted by half.

Boldness is spent in one place: **the sunburst**. Forty-four tapered rays are
drawn out of the middle of the board and then covered by the board itself, so
what you see is a halo around the painting.

The masthead has its own sunburst, built from a single
`repeating-conic-gradient` faded out with a radial mask so it never ends in a
hard circle. Over everything sits a 4px halftone dot screen, which is what makes
a printed tee look printed.

There are **seven ornaments** in the file — a corner scroll, a centre rule, a
sprig, a lily, a corner spray, a pair of bells and an angel wing — drawn once in
`<defs>` and pulled in with `<use>`. They inherit `currentColor`, so the same
spray is rose in one corner and sage in the other at no cost. The lily is five
copies of one petal at 72° apart; the spray embeds the lily with a nested
`<use>`.

The wall behind the gallery is papered in the same hand: a quatrefoil medallion
with stems running out to all four edges, so the lattice joins up across tiles.
**It tiles seamlessly, and the trick is worth writing down.** The motif is
allowed to run past the edges of its 200px tile, and the tile then stamps that
same motif nine times, at every combination of −200, 0 and +200. Whatever leaves
the right edge arrives back on the left. Measured: the column at the tile
boundary sits at the **5th percentile** of adjacent-column difference across a
2×2 render — it is far quieter than an average column, not a seam.

The puzzle table is papered in it too. Rather than redraw the motif in canvas
commands, the live `<g id="pm">` is serialised to an SVG image and handed to
`createPattern` — one ornament, one source of truth.

The corner scrolls on the frames stand **12px proud of the frame**, out in the
dark, rather than flush. Flush, a 42px ornament covered the corner of the
painting, which is the one thing you need to look at.

## The cut

Pieces are generated, not drawn. Each internal seam gets one random direction,
shared by the two pieces that meet along it with the sign flipped for the
second, since it walks that seam the other way round. Every edge is three cubic
curves — an undercut neck, a round head, a neck back out.

Knob size is set from the **shorter** side of a piece, so the tall edges and the
wide edges carry the same size of knob.

Verified by rasterising the finished puzzle: **zero holes** across 668,560 board
pixels, and no two neighbours overlapping by more than 3% of a piece. The cut is
watertight.

Each piece is baked once into its own small canvas with a lit top-left lip and a
shaded bottom-right one, so a frame costs 100 `drawImage` calls and nothing
else. Each also keeps a one-byte-per-pixel mask, so clicking a pile picks the
piece actually under the cursor rather than the one with the nearest box.

## Playing

- **Drag pieces together.** They click when they fit, and stay joined.
- **A joined group moves as one**, and locks onto the board as one.
- Snap tolerance is 30% of the short side of a piece. A piece dropped 40px out
  stays loose; one dropped 5px out goes in.
- **Guide** puts a faint ghost of the painting on the board. **Hint** places one
  loose piece for you — it prefers a lone piece, since flying a whole assembled
  group home would feel like cheating.
- The board is kept in the browser and picked up where you left it, including
  which pieces were joined to which.
- Mouse wheel or pinch to zoom, drag the bare table to pan, `⤢` to fit.
- Keys: `G` guide, `H` hint, `M` sound, `F` fit, `Esc` back to the gallery.
- Sound is synthesised and **off by default**.

## Sizes

| | grid | piece shape |
|---|---|---|
| 24 | 6×4 | nearly square |
| 54 | 9×6 | nearly square |
| **100** | 10×10 | wide |

**100 pieces means 10×10, and 10×10 on a 16:9 painting makes wide pieces.**
Square pieces need the grid to match the picture's proportions, and the only
factorisations of 100 are 10×10, 20×5 and 25×4 — none of which is 16:9. 13×8
would cut square pieces but comes to 104. The headline number was kept exact and
the shape was allowed to give; 24 and 54 both cut nearly square.

## The table is cut to the shape of the screen

The board is a fixed 1100 world units wide. The **table around it** is sized to
the aspect of the window, with room for about 2.7 boards in total.

This started as a fixed landscape table, which on a portrait phone wasted two
thirds of the height and left pieces **23px across**. Matching the aspect gets
them to 33px on the same phone, and 73px on a desktop, with the same amount of
room to pile them in.

That has a consequence: a board saved on a laptop and reopened on a phone is in
a differently shaped world. On restore, everything is shifted by however far the
board itself moved — which keeps the piles exactly where they were relative to
the picture — and any group that would then land off the table, or on top of the
painting, is moved into whichever strip of table has room. Strips are picked at
random in proportion to area; always taking the biggest stacked every displaced
pile in one corner. Verified: 100 pieces restored from a forged 1881×969 save
into a 1210×2315 table, **0 off the table and 0 on the board**, with joined
groups still joined and still aligned.

## Two bugs worth remembering

**The canvas grew without bound on every retina screen.** A canvas is a replaced
element, so its `width`/`height` attributes are its intrinsic size — and with
the default `min-width:auto` a flex item may not shrink below that. Setting the
backing store to `rect.width × dpr` enlarged the element, which enlarged the
rect, which enlarged the backing store. On a 2× screen the canvas doubled on
every resize until it was 718px wide inside a 375px phone and half the table
hung off the side. Fixed with `min-width:0; min-height:0`, and by measuring the
holder rather than the canvas.

**An `<svg>` ignores `inset:0`.** The wallpaper layer was `position:fixed;
inset:0` and rendered at 300×150 — an SVG is a replaced element and keeps its
intrinsic size unless `width`/`height` are spelled out.

Neither showed up in the console. Both were found by measuring the page.

A third, smaller one: the masthead sunburst was `min(620px, 104vw)` and put a
14px scrollbar on the page. Decoration is allowed to bleed past the text column
but never to scroll the page, so `html, body` now carry `overflow-x: clip` —
`clip` rather than `hidden`, so neither turns into a scroll container.
