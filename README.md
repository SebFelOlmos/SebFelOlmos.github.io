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

## Build Workflow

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