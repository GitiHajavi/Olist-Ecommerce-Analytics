# Release Checklist

[Project brief](README.md) · [Validation evidence](../docs/validation.md)

I use this checklist for the publication package, not as a second set of numerical tests. A checked item should mean that I have reviewed the actual files or release candidate being distributed. The boxes below are intentionally left open: the existence of a local report or documentation does not establish that the public repository contains the right version.

## Model and report

- [ ] Confirm the local report is the intended final version, with all eight pages and the correct default view.
- [ ] Confirm the 91 measure definitions, date logic and 11 relationships agree with the exported code and documentation.
- [ ] Compare the release model with the recorded numerical regression baseline; rerun affected checks if data or semantic logic has changed.
- [ ] Review final slicer, navigation, filter and highlight behavior in representative contexts; check the map if the environment supports it.
- [ ] Confirm the dashboard and model screenshots represent the report version being distributed.

## Reproducibility and evidence

- [ ] Include the M and DAX source files, custom theme and the appropriate validation queries; separate historical or superseded files from the current versions.
- [ ] Preserve available recorded validation results and identify diagnostics, unexecuted workloads and any missing evidence honestly.
- [ ] Ensure the setup guide names all nine source files, the `pDataFolder` parameter and the actual distributed report format.
- [ ] If possible, open the public package in a separate Power BI installation and refresh using the original dataset; record the outcome. If not tested, leave that limitation explicit.

## Licensing and privacy

- [ ] Review the dataset license, attribution, intended use and redistribution conditions, including any applicable conditions for derived materials.
- [ ] Decide which Power BI artifact can be distributed. A PBIX can contain imported data; a PBIT template should be checked rather than assumed to contain no sensitive or licensed content.
- [ ] Check the report/template, source files and images for personal paths, credentials, connection details, hidden or embedded data and unrelated information.
- [ ] Verify that excluded raw and processed data files and local PBIX files do not appear in the staged changes or existing public history. An ignore rule alone does not remove an already tracked file.
- [ ] If a distribution license is added for my own code, make its scope clear and do not imply that it relicenses the Olist dataset.

## Repository and handover

- [ ] Verify the `.gitignore` rules against the actual files to be committed; keep the documentation in `data/raw/` and `data/processed/` visible if the data itself is excluded.
- [ ] Replace any README or setup-guide links to an excluded PBIX with the actual template or release instructions; do not leave a broken report-download link.
- [ ] Open every relative documentation and image link, including the gallery and model screenshots. Check path spelling and case.
- [ ] Check artifact sizes against the current hosting limits and choose an appropriate distribution method if needed.
- [ ] Review the public repository preview for readability and consistent English terminology.
- [ ] Record the release revision and any unresolved limitations; keep the local final report separately backed up.

## After publication

When I make a new version, I would record what changed, which validations were rerun, and whether the baseline changed intentionally. I would not silently replace the results or describe a failed or unexecuted check as a pass.

References: [Setup guide](../docs/setup-guide.md), [Known limitations](../docs/known-limitations.md), [Data license](../DATA-LICENSE.md).
