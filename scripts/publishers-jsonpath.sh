#!/bin/bash

JSONPATH_publishers='[.["ore:describes"] | recurse(.["schema:isPartOf"]? // empty) | select(.["schema:name"] != null) | .["schema:name"]]'

# example dataset   
# https://dataverse.nl/dataset.xhtml?persistentId=doi:10.34894/0SI1SQ
DATASET_ORE='https://dataverse.nl/api/datasets/export?exporter=OAI_ORE&persistentId=doi%3A10.34894/0SI1SQ'
echo $DATASET_ORE
curl -s $DATASET_ORE | jq "$JSONPATH_publishers"
curl -s $DATASET_ORE | jq "$JSONPATH_publishers" | jq '.[-2]'


echo -e "\n"

# example dataset 2
DATASET_ORE='https://dataverse.nl/api/datasets/export?exporter=OAI_ORE&persistentId=doi%3A10.34894/VIURPF'
echo $DATASET_ORE
curl -s $DATASET_ORE | jq "$JSONPATH_publishers" 
curl -s $DATASET_ORE | jq "$JSONPATH_publishers" | jq '.[-2]'


# This pipeline extracts schema:name values while traversing ore:describes and its schema:isPartOf chain:
# .["ore:describes"] — Starts at the top-level key ore:describes.
# recurse(.["schema:isPartOf"]? // empty) — Traverses the starting object and any nested objects referenced by schema:isPartOf.
# ? prevents missing keys from causing errors.
# // empty means “if no value exists, produce no next node.”
# .["schema:name"] — Outputs each selected name.

# output example:
# [
#   "26.092 Haarlem - Oude Stad",
#   "Van Daalen Dendrochronologie",
#   "DCCD",
#   "Rijksdienst voor het Cultureel Erfgoed",
#   "DataverseNL"
# ]
# "Rijksdienst voor het Cultureel Erfgoed"

