# Slides

This repository contains root-level HTML and PDF slide files that can be published to GitHub Pages with the manual `Deploy Slides` GitHub Actions workflow. The presentation library is configured in `slides.yaml`.

## Deploying the Slides

The deployment workflow is manual only. It does not run on push or on a schedule.

1. In GitHub, open the repository's **Actions** tab.
2. Select **Deploy Slides**.
3. Click **Run workflow**.
4. Choose the branch to deploy from.
5. Click **Run workflow** again to start the deployment.

The workflow copies every root-level `*.html` and `*.pdf` file into the Pages artifact and deploys it to GitHub Pages. It also generates a responsive `index.html` presentation library with links to every deck.

Slides listed in `slides.yaml` use the configured order and metadata. Any root-level HTML or PDF not yet added to the configuration is still included automatically with a title derived from its filename.

## Slide Metadata

Add or edit entries in `slides.yaml` to control how each presentation appears:

```yaml
slides:
  - file: 2026-09-01-example-talk.pdf
    slug: example-talk.pdf
    title: The user-facing presentation title
    description: A short summary shown on the presentation card.
    tags:
      - Apache Airflow
      - Airflow Summit 2026
      - AI
    metadata:
      Event: Airflow Summit 2026
      Published: September 1, 2026
    link_label: Open slide deck
    links:
      - label: Watch on YouTube
        url: https://www.youtube.com/watch?v=VIDEO_ID
        icon: smart_display
```

The optional `slug` sets a URL-safe deployed filename without requiring the source file to be renamed; it must use the same extension as `file`. The optional `metadata` mapping accepts any label/value pairs. Every item in `links` becomes an icon-only external link with its `label` available to screen readers and as a hover tooltip, and a slide can have any number of these links. Site headings and navbar links are configured in the `site` and `navigation` sections of the same file. `icon` values use [Material Symbols](https://fonts.google.com/icons); use `github` or `linkedin` for those navbar brand logos.

## Local Preview

Run the same site build locally and start a preview server with:

```bash
make serve
```

Open <http://127.0.0.1:8000> in a browser. Press **Ctrl+C** in the terminal to stop the server.

To use another port, set `PORT` when starting the preview:

```bash
make serve PORT=3000
```

Run `make clean` to remove the generated `site/` directory. The local preview and GitHub Pages deployment use the same build script, so the preview matches the deployed index.

## GitHub Pages Setup

Before the first deployment, configure GitHub Pages for the repository:

1. Open **Settings**.
2. Open **Pages**.
3. Set **Source** to **GitHub Actions**.

After a successful run, the deployed URL is shown in the workflow's `deploy` job summary and in the GitHub Pages environment.
