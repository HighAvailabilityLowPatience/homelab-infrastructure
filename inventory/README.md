# Inventory

`lab.json` combines the historical THE LAB snapshot with the December 9, 2026 user walkthrough. Software records identify their source. User-confirmed placements and execution modes supersede the snapshot where stated; hardware, addresses and observed ports remain historical. No live checks were performed.

Schema version 2 uses `inventory_id` for stable references: `vm100` through `vm104`, plus `nfs-vm`, whose Proxmox identity is unknown. There are five VMID-known records and one additional user-confirmed VM. `null` means unknown; an empty IP list means no address documented. Disk `G` values preserve source notation.

`software` records purpose, placement, execution mode, connectivity and missing operational details. `docker_network_groups` uses descriptive labels, not actual Docker network names. Historical `services_observed` and `containers_observed` are retained as observations; webhook is excluded from active tracked application scope, not asserted removed.

Keep known VMIDs unique, preserve provenance, and set `verified_at` only after an actual verification. Update architecture and gaps with changed records. Store secret references only.
