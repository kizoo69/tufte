# Tufte Hugo Theme

A Hugo theme based on Edward Tufte's distinctive typography style.

**Demo**: [kizoo.gitlab.io](https://kizoo.gitlab.io)

## History

This is a fork of [loikein/hugo-tufte](https://github.com/loikein/hugo-tufte), which itself evolved through:

1. [shawnohare/hugo-tufte](https://github.com/shawnohare/hugo-tufte) (original)
2. [slashformotion/hugo-tufte](https://github.com/slashformotion/hugo-tufte)
3. [loikein/hugo-tufte](https://github.com/loikein/hugo-tufte)

This fork aims to restore styles closer to the original [tufte-css](https://github.com/edwardtufte/tufte-css) while keeping Hugo integration improvements.

## Changes from loikein/hugo-tufte

### Restored to Original tufte-css

| Item | Original tufte-css | loikein fork | This fork |
|------|-------------------|--------------|-----------|
| Sidenote numbering | CSS counter | Hugo Scratch | CSS counter |
| h2/h3 margin-bottom | 1.4rem | 0 | 1.4rem |
| h2 margin-top | 2.1rem | 5.5rem | 2.1rem |
| font-display | swap | missing | swap |
| Math rendering | MathJax | KaTeX | MathJax 3 |
| body width | 87.5% | removed | 87.5% |
| subtitle selector | `p.subtitle` | `.subtitle` | `p.subtitle` |
| epigraph margin | 5em | 3em | 5em |
| blockquote width | 55% | 50% | 55% |
| blockquote margin-right | 40px | removed | 40px |
| list width | 50% | 45% | 50% |
| list item spacing | 0.25rem | 0.5rem | 0.25rem |
| link underline | offset + thickness | removed | restored |
| code font-size | 1.0rem | 1.125rem | 1.0rem |
| pre > code overflow-x | auto | scroll | auto |
| .sans > code | 1.2rem | removed | 1.2rem |
| pre.fullwidth > code | width: 90% | removed | width: 90% |
| table-wrapper overflow-x | auto | scroll | auto |
| 760px body padding | 84%, 8% | removed | restored |
| 760px blockquote margin | 1.5em 0 | removed | restored |
| 760px label cursor | pointer | removed | pointer |

### Why These Changes?

**Sidenote CSS Counter**

The original tufte-css uses CSS counters for sidenote numbering:

```css
body { counter-reset: sidenote-counter; }
.sidenote-number { counter-increment: sidenote-counter; }
.sidenote-number:after { content: counter(sidenote-counter); }
```

loikein switched to Hugo's `.Scratch` for server-side numbering. However, this was likely a workaround for a KaTeX conflict—KaTeX CSS overwrites `body`'s `counter-reset`, breaking sidenote numbering. By switching to MathJax 3, we can use the original CSS counter approach.

**h2/h3 Margin**

loikein merged h2 and h3 styles:

```scss
h2, h3 {
    font-style: italic;
    margin-bottom: 0;  /* was 1.4rem in original */
}
```

While more concise, this creates coupling between heading levels and loses the original spacing. We restored individual declarations with `margin-bottom: 1.4rem`.

**MathJax 3**

Switched from KaTeX to MathJax 3 because:
- KaTeX's CSS conflicts with sidenote counters
- MathJax 3 doesn't overwrite `body`'s `counter-reset`
- CDN primary with local fallback for reliability

### Other Improvements

- Client-side search with multi-language support (including CJK) via [FlexSearch](https://github.com/nextapps-de/flexsearch).
- `.author`, `.date` selectors scoped to `.content-meta` to prevent style leaks
- Separated blog-specific styles from tufte.scss core
- Mermaid diagram support (conditional loading)
- Back-to-top button (appears on scroll)
- Home page filters out `type: book` pages
- **Table Layout Fix**: Added a table render hook to wrap Markdown tables in a scrollable container (`.table-wrapper`), preventing overlap with margin notes on narrow screens.
- **Details Layout Fix**: Improved `details` tag styling to respect the 55% content width and fixed double-shrinking of nested elements.
- **Marginnote/Sidenote/Figure `<p>`-in-`<span>` Fix**: `figure.html` (`caption`/`title`/`attr`), `marginnote.html`, and `sidenote.html` all run their content through `markdownify`, which wraps it in `<p>...</p>`. That's invalid HTML inside `<span class="marginnote">`/`<span class="sidenote">` — a block-level `<p>` can't legally nest inside an inline `<span>`. Browsers "fix" it by closing the *enclosing* paragraph the moment they hit the inner `<p>`, so the marginnote/sidenote content spills out of the span and lands after whatever block happened to be open at that point (e.g. a `<ul>`), instead of staying attached to its image. This was always broken, in any context — it just went unnoticed when the enclosing text was short enough, or the misplaced fragment landed somewhere visually unremarkable. Nesting inside our own `details` shortcode (which re-parses its `.Inner` via `RenderString`) made it obvious, because the corruption showed up right next to clearly related content. Fixed by stripping `markdownify`'s `<p>`/`</p>` wrapper (single paragraph: `figure.html`) or replacing inter-paragraph `</p><p>` boundaries with `<br><br>` (multi-paragraph: `marginnote.html`, `sidenote.html`) so the span's content is pure inline HTML.

## Installation

Requires Hugo and [Dart Sass](https://gohugo.io/functions/css/sass/#dart-sass) (for SCSS support).

```shell
cd your-site/themes/
git clone https://github.com/kizoo69/tufte.git
```

Add to your `config.yaml`:

```yaml
theme: 'tufte'
```

### Agent skill

The theme ships an [agent skill](skills/tufte-shortcodes/SKILL.md) that teaches Claude Code how to use its shortcodes. From the root of your site:

```shell
./themes/tufte/install-skills.sh
```

This links the skill into `.claude/skills/`, so it is updated along with the theme. If the theme is not in `themes/`, pass the site directory as an argument. Where symlinks do not work, use `-c` to copy the skill instead; after updating the theme, remove the copy and run the script again.

## Configuration

### Site Parameters

```yaml
params:
  subtitle: "Your subtitle"
  showPoweredBy: true
  copyrightHolder: "Your Name"
  math: true              # Enable MathJax site-wide
  codeBlocksDark: false   # Dark theme for code blocks
```

### Mermaid Diagrams

```yaml
params:
  mermaid:
    theme: neutral    # Mermaid theme
    themeCSS: |       # Optional custom CSS
      * { font-family: 'Mona Sans', sans-serif !important; }
```

Use fenced code blocks with `mermaid` language:

~~~markdown
```mermaid
graph LR
    A --> B --> C
```
~~~

Mermaid JS is loaded only on pages that use diagrams.

### Search

This theme includes client-side search functionality powered by [FlexSearch](https://github.com/nextapps-de/flexsearch), with support for multi-language content including CJK.

To enable it, add the following to your site configuration:

```yaml
params:
  search:
    enable: true
    # For CJK language support, FlexSearch requires custom configuration.
    # 'encode: false' is needed to prevent default encoding from interfering
    # with CJK tokenization. A custom 'tokenize' function (typically in JavaScript)
    # is also required to split CJK characters appropriately.
    # Refer to FlexSearch documentation for detailed CJK setup.
    encode: false
```

A search icon will appear in the header. The search index is automatically generated during the build process.

### Page Parameters

```yaml
---
title: "Post Title"
math: true      # Enable MathJax for this page
meta: true      # Show author/date metadata
toc: true       # Show table of contents
type: book      # Exclude from home page listing
---
```

## Shortcodes

- `sidenote` - Numbered side notes
- `marginnote` - Unnumbered margin notes
- `figure` - Images in the text, in the margin, or at full width
- `newthought` - Small-caps opening of a paragraph
- `epigraph` - Opening quotations
- `blockquote` - Block quotations with attribution
- `cols` - Multi-column layout (with `lang` option for language-specific content)
- `details` - Collapsible blocks
- `tabs` - Tabbed panels
- `tab` - One panel inside `tabs`
- `cite` - Inline `<cite>`
- `div` - `<div>` wrapper with `class` and `id`
- `section` - `<section>` wrapper with `class` and `id`

Parameters, examples and pitfalls are in [skills/tufte-shortcodes/SKILL.md](skills/tufte-shortcodes/SKILL.md).
See [tufte-features.md](exampleSite/content/posts/tufte-features.md) for a demo page.

After changing a shortcode, run `skills/tufte-shortcodes/check-docs.sh`. It fails when a shortcode or a parameter is missing from the skill or from the list above.

## TODO

### Font & Accessibility
- [ ] Accessible font sizing (avoid base font-size, use relative units) - ref: [CSS-Tricks](https://css-tricks.com/accessible-font-sizing-explained/#aa-avoid-setting-a-base-font-size)
- [ ] Conditional CJK font loading (skip if not needed)
- [ ] Sans-fonts testing and configuration

### Features
- [x] Details shortcode improvements (layout and width fixes)
- [ ] Epigraph nowrap handling
- [ ] Mermaid diagram enhancements
- [ ] Dark/light theme toggle
- [ ] MathJax: LaTeX environments require backticks - see [ISSUE-mathjax-backticks.md](ISSUE-mathjax-backticks.md)

### Shortcode documentation
- [ ] cite shortcode demo
- [ ] div shortcode demo
- [ ] section shortcode demo
- [ ] youtube shortcode - loikein version not working, needs investigation

## License

MIT
