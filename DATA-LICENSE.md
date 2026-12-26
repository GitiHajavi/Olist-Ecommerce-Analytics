# Data License and Attribution

## 1. Original Dataset

- **Title:** Brazilian E-Commerce Public Dataset by Olist
- **Provider:** Olist and its dataset collaborators
- **Source:** [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **License:** Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)
- **License reference:** https://creativecommons.org/licenses/by-nc-sa/4.0/
- **Full legal terms:** https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode

The original dataset is a publicly released, anonymized collection of historical marketplace transactions in Brazil. Credit for the source data remains with its original provider and contributors.

## 2. Purpose and Modifications

I developed this project as an independent BI portfolio using the public Olist dataset. It is not an official Olist report, and I am not claiming affiliation with or endorsement by Olist.

I used Power Query to standardize data types, remove exact geolocation duplicates, aggregate coordinates by postal prefix, complete category translations and handle missing or invalid values. I then built the semantic model, DAX measures and report visuals. The [data preparation documentation](docs/data-cleaning.md) explains what I changed and why.

## 3. Redistribution and Reuse

The original data may be copied, shared, and adapted subject to its applicable CC BY-NC-SA 4.0 license. In particular:

- **Attribution:** Credit the original provider, retain applicable notices, link to the source and license, and identify modifications.
- **NonCommercial:** Use the licensed material only for purposes permitted by the non-commercial condition. Obtain separate permission from the relevant rights holders if the intended use is not covered.
- **ShareAlike:** When sharing adapted material, apply CC BY-NC-SA 4.0 or another license permitted under its ShareAlike terms.
- **No additional restrictions:** Do not impose restrictions that prevent recipients from exercising rights granted by the license.

## 4. Scope Within This Repository

| Component | Applicable terms |
|---|---|
| `data/raw/` | Original Olist dataset license, if redistributed |
| `data/processed/` | CC BY-NC-SA 4.0 for adaptations of the licensed data |
| `power-bi/brazil.pbit` | Public model and report template; applicable terms still apply to licensed material included in it |
| Local `brazil.pbix` (not distributed) | The original license remains applicable to embedded source data and licensed adaptations |
| Data-derived exports and visualizations | The original license and its adaptation requirements apply wherever applicable |
| Independently authored code and documentation | Not automatically relicensed by this notice; no separate software license is granted here |

This notice does not change the original dataset license or grant additional rights to third-party material. Public availability of the repository does not by itself authorize commercial reuse.

## 5. References and Disclaimer

- [Original dataset and license listing on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- [Creative Commons license summary](https://creativecommons.org/licenses/by-nc-sa/4.0/)
- [Creative Commons legal code](https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode)
- [Dataset documentation](docs/dataset.md)

The source data is provided under the original license without warranties. The license text governs permitted use. No claim is made that the source data is complete, error-free, or representative of current Olist operations.
