# Source and local preparation

Source: [THE LAB](https://docs.google.com/document/d/1ZgFM7eiTgRzACesitM_N638TEOmPs6qoASvXznziMhY/edit), organized November 25, 2026. The coordinator supplied the extracted snapshot used here. Capture dates in that source are inconsistent; individual observation dates are unknown. Preparation date: December 9, 2026. No live infrastructure verification was performed.

Read-only GitHub metadata on preparation day identified `HighAvailabilityLowPatience/homelab-infrastructure` as **public**, owned by user `HighAvailabilityLowPatience` (ID 179540491). The authenticated connector returned the same login and ID, with repository admin, maintain, pull, and push permissions. The clone contained commit `2816aa7` and only a one-line README; no repository instructions or existing implementation were present.

The earlier automatic approval review rejected publishing sensitive lab inventory to a destination whose ownership/visibility had not been verified. Ownership and visibility evidence was subsequently recorded. On December 9, 2026, the user explicitly superseded the local-only restriction and approved committing and pushing the documented inventory to this public repository, stating that they would make it private separately. Repository visibility is not changed by this work. Credentials and secrets remain excluded.

## User walkthrough — December 9, 2026

User-confirmed software placement and execution modes are recorded in the [software inventory](software.md) and JSON. The final correction places Nextcloud on a separate NFS VM, not dev. The ambiguous “Loki rslog” statement is retained as a log-forwarding coverage report requiring clarification, not proof of Loki on all VMs. No live server checks or changes accompanied this update.
