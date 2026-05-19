# Slides

This repository contains root-level HTML slide files that can be published to GitHub Pages with the manual `Deploy Slides` GitHub Actions workflow.

## Deploying the Slides

The deployment workflow is manual only. It does not run on push or on a schedule.

1. In GitHub, open the repository's **Actions** tab.
2. Select **Deploy Slides**.
3. Click **Run workflow**.
4. Choose the branch to deploy from.
5. Click **Run workflow** again to start the deployment.

The workflow copies every root-level `*.html` file into the Pages artifact and deploys it to GitHub Pages. If there is exactly one root-level HTML file, it is also copied as `index.html`, so the slide is available from the Pages site root.

If there are multiple root-level HTML files, the workflow creates a simple `index.html` page that links to each slide file.

## GitHub Pages Setup

Before the first deployment, configure GitHub Pages for the repository:

1. Open **Settings**.
2. Open **Pages**.
3. Set **Source** to **GitHub Actions**.

After a successful run, the deployed URL is shown in the workflow's `deploy` job summary and in the GitHub Pages environment.
