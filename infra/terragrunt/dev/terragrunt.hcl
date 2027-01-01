include "racine" {
  path = find_in_parent_folders("racine.hcl")
}

inputs = {
  versionnement   = false
  retention_jours = 1
}
