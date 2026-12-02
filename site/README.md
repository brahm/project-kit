# The kit's landing page

The page at <https://brahm.github.io/project-kit/>, made from the kit's
presentation. `index.html` holds the text, in Brazilian Portuguese;
`style.css` and `main.js` the look and the motion; `img/` the bricks and
screenshots of the presentation; `fonts/` Figtree and JetBrains Mono,
subset to Latin, with their OFL licences.

`tools/build-site.py` fills the `{{placeholders}}` of `index.html` from
the repository (the version, the skills, the credits, the logo, the
commit) and writes `_site/`. `.github/workflows/site.yml` runs it and
publishes `_site/` with GitHub Pages on every push to `main`. To see the
page locally:

```sh
python3 tools/build-site.py && python3 -m http.server -d _site
```
