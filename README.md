# Personal Website

This repository contains the source code for my personal academic website.

The site is built using **[Quarto](https://quarto.org/)** and deployed with **GitHub Pages**.  
It includes versions in three languages:

- 🇬🇧 English
- 🇪🇸 Español
- 🇧🇷 Português

## Structure

Each language has its own Quarto project:


En/ → English version
Es/ → Spanish version
Pt/ → Portuguese version


When rendered, each project generates a `_site` folder which is later copied into the `docs` directory for GitHub Pages deployment.

## Shared files (edit once, used by all three languages)

Everything that is the same in every language lives in `shared/`:

- `shared/_common.yml` — footer, social links, theme, colors, fonts
- `shared/styles.scss`, `shared/custom.css` — styling
- `shared/_extensions/` — icon extensions (Font Awesome, Academicons)
- `shared/images/` — profile.jpg, index.png, index1.png
- `shared/Publications/publications.yml` — the publication list

`tools/sync.ps1` copies these into `en/`, `es/` and `pt/` (it runs automatically in
`build.bat` and `preview.bat`). The copies are git-ignored: **always edit the file in
`shared/`**. If you edit a copy by mistake, the sync stops and tells you which file.

Translated content (`*.qmd` pages, navbar labels in each `_quarto.yml`) stays per language.

## Everyday workflow

1. `git status` — start with nothing left over.
2. Make the change once: in `shared/` (design, footer, images, publications) or in the
   Spanish page, then update `en/` and `pt/` to match.
3. `preview.bat es` (or `en`, `pt`) — live preview while editing.
4. `build.bat` — sync, render all three, rebuild `docs/`, then run the checks
   (`tools/check.ps1`). Errors stop the build; warnings are just worth a look.
5. `serve.bat` — look at `docs/` at http://localhost:8000, exactly as GitHub Pages serves it.
6. If it all looks right: `git add .`, `git commit`, `git push`.

## Build Workflow (details)

To simplify the publishing process, this repository includes a script:


build.bat


This script automates the entire workflow:

1. Render the **English** site (`En`)
2. Render the **Spanish** site (`Es`)
3. Render the **Portuguese** site (`Pt`)
4. Recreate the `docs` directory
5. Copy all rendered websites into:


docs/en
docs/es
docs/pt


6. Copy the main `index.html` into `docs/`

After running the script, the site is updated with:

```bash
git add .
git commit -m "Update site"
git push
```

This avoids manually rendering and copying files every time the website is updated.

## Deployment

The docs/ folder is used as the GitHub Pages publishing directory, allowing the website to be automatically served after each push.

Acknowledgment

The initial structure and idea for this workflow were inspired by the following tutorial:

https://www.youtube.com/watch?v=l7r24gTEkEY

The implementation here has been adapted and expanded to support a multilingual academic website.

Author

Juan Sebastián Felipe Olmos Núñez
Anthropologist | Complex Systems Modeling | Computational Social Science