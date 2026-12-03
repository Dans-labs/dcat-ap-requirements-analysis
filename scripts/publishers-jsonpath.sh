#!/bin/bash

JSONPATH_publishers='.["ore:describes"]  | recurse(.["schema:isPartOf"]? // empty) | .["schema:name"]'

# example dataset
# https://dataverse.nl/dataset.xhtml?persistentId=doi:10.34894/0SI1SQ
DATASET_ORE='https://dataverse.nl/api/datasets/export?exporter=OAI_ORE&persistentId=doi%3A10.34894/0SI1SQ'
echo $DATASET_ORE
curl -s $DATASET_ORE | jq "$JSONPATH_publishers"
echo -e "\n"

# example dataset 2
DATASET_ORE='https://dataverse.nl/api/datasets/export?exporter=OAI_ORE&persistentId=doi%3A10.34894/VIURPF'
echo $DATASET_ORE
curl -s $DATASET_ORE | jq "$JSONPATH_publishers"


# This pipeline extracts schema:name values while traversing ore:describes and its schema:isPartOf chain:
# .["ore:describes"] — Starts at the top-level key ore:describes.
# recurse(.["schema:isPartOf"]? // empty) — Traverses the starting object and any nested objects referenced by schema:isPartOf.
# ? prevents missing keys from causing errors.
# // empty means “if no value exists, produce no next node.”
# .["schema:name"] — Outputs each selected name.

