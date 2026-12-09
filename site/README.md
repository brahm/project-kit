# The kit's landing page

The page at <https://brahm.github.io/project-kit/>, made from the kit's
presentation. `index.html` holds the text in Brazilian Portuguese, at the
root, and `en/index.html` the same page in English; the two change
together, and the build fails when their sections differ in number. A
script in the head of each sends a visitor whose browser is in any kind of
Portuguese to the first and anyone else to the second, unless they chose a
language with the link in the footer. `manual/index.html` and
`en/manual/index.html` are the manual, in the same two languages: how to
set the kit up in each case and how to use it, with
commands to copy (`.codebox`), animated terminals and conversations
(`.anim`, played when they scroll into view, with a button to replay) and
illustrations of the screens where the maker acts (`.shot`, drawn in HTML
and marked as simplified). The home page points to the manual from its
menu and from a card under the cover, and the manual's menu leads back
home. The build leaves a page at the manual's old addresses, `guias/`
and `en/guides/`, that sends the visitor on. The theme follows the visitor's system
until they choose one with the button in the menu;
`style.css` and `main.js` the look and the motion; `img/` the bricks and
screenshots of the presentation, the favicon (made from
`assets/project-kit-icon.svg`) and `og.png` and `og-en.png`, the picture
a shared link shows (the English one is `assets/social-preview.png`); `fonts/` Figtree and JetBrains Mono,
subset to Latin, with their OFL licences.

`tools/build-site.py` fills the `{{placeholders}}` of each page from
the repository (the version, the skills, the credits, the logo) and
writes `_site/`. `.github/workflows/site.yml` runs it and
publishes `_site/` with GitHub Pages on every push to `main`. To see the
page locally:

```sh
python3 tools/build-site.py && python3 -m http.server -d _site
```
