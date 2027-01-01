include "racine" {
  path = find_in_parent_folders("racine.hcl")
}

inputs = {
  versionnement   = true
  retention_jours = 14
}
