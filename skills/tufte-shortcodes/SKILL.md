---
name: tufte-shortcodes
description: Usage and pitfalls of every shortcode in the tufte Hugo theme (sidenote, marginnote, figure, newthought, epigraph, blockquote, cols, details, tabs, tab, cite, div, section). Use when writing or editing content that uses these shortcodes, when a margin note or margin figure is misplaced or runs off the page, and when adding or changing a shortcode in the theme.
---

# tufte shortcodes

Call every shortcode with `{{< >}}`, not `{{% %}}`. Unless noted, the content is Markdown.

`figure` and `details` replace the Hugo shortcodes of the same name and take different parameters.
A site can override any shortcode in its own `layouts/shortcodes/`; if it does, the site's file wins
over this document.

## Placing notes

These rules apply to `sidenote`, `marginnote` and `figure type="margin"`.

- **Keep the note inside a paragraph.** Attach it to the text it comments on. A note on a line of its
  own, between blank lines, is rendered outside any `<p>`. Its width and offset are percentages of the
  paragraph, so outside one it grows and runs off the page.
- **Do not put a note right after a code block, list or quotation.** It ends up outside a paragraph
  too. Attach it to the end of the paragraph before the block.
- **Only inline content and paragraphs.** Blank lines inside a note are fine and become line breaks.
  Lists, headings, tables and code blocks are not: they are block elements inside a `<span>`, and
  browsers move them out of the note. For a list, end each line with `\`.
- **Spacing is yours.** The three shortcodes emit no surrounding whitespace, so a note can sit in the
  middle of a word (useful before Korean particles). Type a space after it when you need one.

```text
The interview{{< sidenote >}}Published in 1998.{{< /sidenote >}} is worth reading.
인터뷰 기사{{< sidenote >}}1998년에 실렸다.{{< /sidenote >}}가 생각난다.

As follows.{{< marginnote >}}In this series:\
1. [First](/first/)\
2. **Second**{{< /marginnote >}}
```

Known limit: a note nested in another shortcode, such as `details`, restarts its number, so its `id`
can repeat one used elsewhere on the page. On narrow screens, tapping it may then open the other note.

## Reference

`0` is the first positional parameter. Positional and named parameters cannot be mixed in one call.

### `sidenote`

Numbered note in the margin.

Parameters: `lang`

### `marginnote`

Note in the margin without a number. `ind` is the symbol shown on narrow screens to open the note
(default: site parameter `marginNoteInd`).

Parameters: `ind`, `lang`

### `figure`

Image. Takes no content.

Parameters: `src`, `type`, `title`, `caption`, `attr`, `alt`, `link`, `class`, `ind`, `label`

- `type`: `normal` (default) puts the image in the text and the caption in the margin; `margin` puts
  both in the margin; `full` spans the full width with the caption below.
- `title` is bold and gets a period. `attr` gets a period but no space before it, so end `caption`
  with a space when both are used.
- `title` alone does not open a margin note; in a `normal` figure it is printed above the image.
- `class` works on `normal` only.
- `alt` defaults to `Image`. Write a real one.
- Images load lazily. One in a closed `details` is downloaded when it is opened. Put the file in the page
  folder when you can: then its size is known and the text does not shift.
- `label` is the `id` of the toggle. Set it only if you need a fixed one, and keep it unique.

```text
As the plot shows,{{< figure type="margin" src="plot.png" alt="Rising curve" caption="Sales." >}} it grew.

{{< figure type="full" src="map.png" alt="Map of Seoul" caption="Seoul in 1998" >}}
```

### `newthought`

Small-caps opening of a paragraph. Leaves a space after it.

Parameters: none

### `epigraph`

Quotation at the start of a page or section. `nowrap` with any value drops the inner `<p>`.

Parameters: `author`, `cite`, `detail`, `nowrap`

### `blockquote`

Quotation with a source. Give `author` whenever you give `cite` or `detail`; without it the source
line starts with a comma. The same holds for `epigraph`.

Parameters: `author`, `cite`, `detail`

```text
{{< blockquote author="Philip Wadler" cite="The Essence of Functional Programming" detail="1992" >}}
Shall I be pure or impure?
{{< /blockquote >}}
```

### `cols`

Columns separated by `||`. `lang`, or the first positional parameter, lists one language per column,
separated by commas.

Parameters: `lang`, `0`

```text
{{< cols "en,ko" >}}
Hello
||
안녕
{{< /cols >}}
```

### `details`

Collapsible block. `summary` is plain text, not Markdown (default: `Details`). `open` with any value,
even `false`, opens it.

Parameters: `summary`, `open`, `class`

### `tabs`

Container for `tab`. Anything in it that is not a `tab` is dropped.

Parameters: none

### `tab`

One tab, used inside `tabs`. The label is the first positional parameter or `name`.

Parameters: `0`, `name`

```text
{{< tabs >}}
{{< tab "macOS" >}}`brew install hugo`{{< /tab >}}
{{< tab "Windows" >}}`winget install Hugo.Hugo.Extended`{{< /tab >}}
{{< /tabs >}}
```

### `cite`

Inline `<cite>`. The content is not Markdown. Leaves a space after it.

Parameters: none

### `div`

Wraps Markdown in a `<div>`.

Parameters: `class`, `id`

### `section`

Wraps Markdown in a `<section>`.

Parameters: `class`, `id`

## Keeping this document true

Whenever you add, remove or change a shortcode, or find that one does not behave as written here:

1. Run `check-docs.sh` in this directory. It fails if a shortcode or a parameter is missing here or in
   the README list, or is documented but no longer exists.
2. The script compares names only. For the behavior, put the shortcode in a temporary page with each
   parameter, build the site, and read the generated HTML. Try it in the middle of a sentence, on its
   own line, and inside `details`. Delete the page afterwards.
3. If the template and this document disagree, decide which one is wrong and fix that one. Do not
   describe a bug as if it were a feature.
4. Commit the template, this document and the README list together.
