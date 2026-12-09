# Terraform — planned adoption

No resources or provider have been selected. Before implementation: confirm node mapping, VM identities, storage/network identifiers, provider support and version, access scope, and a protected state backend with locking and backup.

For every existing VM: map its remote identity to a proposed resource, back up state, use the chosen provider's supported import process, then review a full plan. Stop on unexpected create, replace, or destroy actions. Import alone does not prove configuration matches. Never apply an invented VM definition to an existing guest. Keep credentials and state outside Git; review sensitive plan output locally.
