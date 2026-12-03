# DCAT-AP-NL for registering DANS datasets with the Netwerk Digitaal Erfgoed

The [Netwerk Digitaal Erfgoed (NDE) Dataset Register](https://datasetregister.netwerkdigitaalerfgoed.nl/)
makes heritage datasets discoverable to the public.

## Goal and scope

Through the SSHOC-NL project, DANS aims to make the DCAT-AP-NL metadata exports of
its datasets available in the NDE Dataset Register.

The initial scope is the Humanities content of the SSH Data Station, which is the
first DANS Data Station to support DCAT-AP-NL export. Datasets from other DANS
Data Stations or DataverseNL may be added later.

Although NDE supports multiple metadata formats, DANS will use DCAT-AP-NL because
it is the most promising RDF-based export currently being developed at DANS.
Schema.org was considered as an alternative, but its current export is too limited
and is not planned for further development.

## Registration process

Clients such as the NDE Dataset Register can consume DCAT-AP metadata. However, NDE
does not harvest DANS's OAI-PMH endpoint directly. Instead, DANS must register the
metadata export URL of each dataset. NDE then retrieves the registered metadata at
regular intervals. See the [NDE registration documentation](https://docs.nde.nl/register/)
for details.

To automate registration, DANS must discover and aggregate the relevant dataset
URLs. These URLs can be constructed from persistent identifiers (PIDs), which are
DOIs at DANS. The resulting URL list can then be submitted through NDE's registration
API.

The [oai-to-nde repository](https://github.com/Dans-labs/oai-to-nde) contains DANS
scripts for this process.

### Automated synchronization

To keep the register synchronized with the SSH Data Station, automation can use
OAI-PMH to request identifiers only for new or changed datasets. DANS should track
the PIDs that need to be registered, as well as registrations that failed, to avoid
submitting the complete collection repeatedly.

| Change | Required handling |
| --- | --- |
| Addition | Register the new dataset URL. Registering the same dataset more than once is allowed, but avoiding duplicate submissions is more efficient. |
| Modification | NDE retrieves registered metadata automatically. If changed metadata fails validation, NDE removes the dataset from the register and it must be registered again. DANS therefore needs to track failed identifiers. |
| Deletion | If the dataset and DOI no longer exist, retrieval fails and NDE marks the registration as removed. If a dataset is deaccessioned but its DOI and landing page still resolve, the metadata request returns HTTP 400. Validation then fails and the registration is removed. |

NDE also provides an administrative API endpoint for deleting registrations, but it
requires a key or token. Since deletions are rare, DANS can request manual deletion
from the NDE maintainers when necessary.

## Validation

Before registration, the exposed metadata must pass NDE validation. Otherwise, the
dataset will not appear in the register's search interface. NDE provides both an API
and a browser-based validation interface.

### Restricted file failure

Validation failed for a dataset containing a restricted file. When metadata contains
a file download URL, NDE attempts to retrieve the file, possibly with a `HEAD`
request. That request fails when the client does not have download permission.

The preferred solution is for NDE to skip download URLs for restricted files. Until
that behavior is implemented, DANS can configure the exporter to omit download URLs
from restricted-file metadata. This would require separate property files for
restricted and unrestricted files; the restricted variant would omit the download
URL.

## Enriching the exported metadata

Having metadata consumed by another organization is an opportunity to review its
usefulness. The initial exporter implementation focused on satisfying the mandatory
DCAT-AP-NL properties. Additional information was included only when it was both
straightforward to export and sufficiently important.

NDE displays the metadata on its [datasets page](https://datasetregister.netwerkdigitaalerfgoed.nl/datasets),
where users can search and explore the register. To assess a dataset's relevance,
users need richer information about its content:

- **Language (`what`)**: the language of the dataset content, not of the metadata.
- **Temporal coverage (`when`)**: the period represented by the dataset.
- **Spatial coverage (`where`)**: the location represented by the dataset. 

__NOTE__ The NDE registration validation tool suggested to add this information! 


### Language

Dataverse stores this value in the `language` field of the 'citation' metadata block.
The three-letter codes come from the
[citation metadata block definition](https://github.com/IQSS/dataverse/blob/master/scripts/api/data/metadatablocks/citation.tsv).
They appear to match the uppercase three-letter codes in the
[EU language authority list](http://publications.europa.eu/resource/authority/language).

Mapping all of the nearly 8,000 languages in the TSV is not practical. English and
Dutch are the most common values, with several other common languages included
below.

The following configuration maps Dataverse language values to `dct:language`:

```properties
nodes.lang.kind            = iri
nodes.lang.type            = dct:LinguisticSystem
nodes.lang.multi       = true
nodes.lang.iri.json        = $..metadataBlocks.citation.fields[?(@.typeName=='language')].value[*]
nodes.lang.map.English = http://publications.europa.eu/resource/authority/language/ENG
nodes.lang.map.Dutch   = http://publications.europa.eu/resource/authority/language/NLD
nodes.lang.map.French  = http://publications.europa.eu/resource/authority/language/FRA
nodes.lang.map.German  = http://publications.europa.eu/resource/authority/language/DEU
nodes.lang.map.Spanish,\ Castilian = http://publications.europa.eu/resource/authority/language/SPA
nodes.lang.map.Italian = http://publications.europa.eu/resource/authority/language/ITA
nodes.lang.map.Portuguese = http://publications.europa.eu/resource/authority/language/POR
nodes.lang.map.Latin = http://publications.europa.eu/resource/authority/language/LAT
nodes.lang.map.Indonesian = http://publications.europa.eu/resource/authority/language/IND
props.language.predicate   = dct:language
props.language.as          = node-ref
props.language.node        = lang
```

> [!NOTE]
> The `Spanish, Castilian` key contains spaces and therefore must be escaped in the
> property name.

### Temporal coverage

For SSH Data Station datasets, temporal coverage comes from the
`timePeriodCovered` field in the citation metadata block. Because this field is
structured, it requires a separate properties file.

```properties
### Scope
scope.json = $..metadataBlocks.citation.fields[?(@.typeName == 'timePeriodCovered')].value[*]

### Subject IRI
# What if we have only start or end, we can not default the missing with ".." or "__"
# So, this iri only works if we have both
#subject.iri.json.1   = $.timePeriodCoveredStart.value
#subject.iri.json.2   = $.timePeriodCoveredEnd.value
#subject.iri.format   = period_${1}/${2}
#
# Now it will be a bnode (blank node)

props.startDate.predicate = dct:startDate
props.startDate.as        = literal
props.startDate.datatype  = xsd:date
props.startDate.format    = ${$.timePeriodCoveredStart.value}
props.endDate.predicate   = dct:endDate
props.endDate.as          = literal
props.endDate.datatype    = xsd:date
props.endDate.format      = ${$.timePeriodCoveredEnd.value}
props.temporal.predicate = dct:temporal
props.temporal.as        = node-ref
props.temporal.node      = temporal

# Note that we do not know for sure if the values are valid xsd:date values, but we assume that they are.
# Sadly, there is no way to do any conversion if it is not valid
```

This field may be uncommon in the SSH Data Station but can be more important in
DataverseNL. The DCCD collection in DataverseNL contains dendrochronological
dates for wooden objects. It does have temporal coverage information, but in it's own custom 'dccd' metadata block.

DataverseNL DCCD mapping:

```properties
### Scope
scope.json = $..metadataBlocks.dccd.fields[?(@.typeName == 'dccd-period')].value[*]

props.startDate.predicate = dct:startDate
props.startDate.as        = literal
props.startDate.datatype  = xsd:date
props.startDate.format    = ${$.dccd-periodStart.value}
props.endDate.predicate   = dct:endDate
props.endDate.as          = literal
props.endDate.datatype    = xsd:date
props.endDate.format      = ${$.dccd-periodEnd.value}
props.temporal.predicate = dct:temporal
props.temporal.as        = node-ref
props.temporal.node      = temporal_dccd

# For dccd we know it should be years, so numbers
# 
# Note that we do not know for sure if the values are valid xsd:date values, but we assume that they are.
# Sadly, there is no way to do any conversion if it is not valid
```


### Spatial coverage

Spatial coverage can be derived from the 'geospatial' metadata block. A
`geographicBoundingBox` value can occur multiple times, but the current
configuration uses only the first occurrence. Supporting multiple bounding boxes
would require a separate properties file.

The following configuration is adapted from examples in the DCAT-AP exporter
plugin:

```properties
props.spatial.predicate = dct:spatial
props.spatial.as        = node-ref
props.spatial.node      = loc
nodes.loc.kind          = bnode
nodes.loc.type          = dct:Location
# LOCN Geometry (+ GeoSPARQL WKT)
nodes.geom.kind                    = bnode
nodes.geom.type                    = locn:Geometry
nodes.geom.props.asWKT.predicate   = geo:asWKT
nodes.geom.props.asWKT.as          = literal
nodes.geom.props.asWKT.datatype    = geo:wktLiteral
# TODO fixed to only the first one, otherwise we need to use a separate properties file, dcat-dataset-geospatial.properties!
# bbox ? lon-lat order for CRS84 (west, south, east, north)
nodes.geom.props.asWKT.json.1      = $..geospatial.fields[?(@.typeName=='geographicBoundingBox')].value[0].westLongitude.value
nodes.geom.props.asWKT.json.2      = $..geospatial.fields[?(@.typeName=='geographicBoundingBox')].value[0].southLatitude.value
nodes.geom.props.asWKT.json.3      = $..geospatial.fields[?(@.typeName=='geographicBoundingBox')].value[0].eastLongitude.value
nodes.geom.props.asWKT.json.4      = $..geospatial.fields[?(@.typeName=='geographicBoundingBox')].value[0].northLatitude.value
# CRS84 header + CLOSED polygon ring (first == last)
nodes.geom.props.asWKT.format      = <http://www.opengis.net/def/crs/OGC/1.3/CRS84> POLYGON((${1} ${2}, ${3} ${2}, ${3} ${4}, ${1} ${4}, ${1} ${2}))
nodes.loc.props.geometry.predicate = locn:geometry
nodes.loc.props.geometry.as        = node-ref
nodes.loc.props.geometry.node      = geom
```

The 'geospatial' metadata block is used in several Datastations, but not in SSH. There the 'dansTemporalSpatial' metadata block is used in just about twenty datasets. Spatial coordinates may be uncommon in the SSH Data Station, but it is relevant to DCCD and especially the Archaeology Data Station. Archaeology uses the 'dansTemporalSpatial' metadata block  but with the Dutch
Rijksdriehoek coordinate system rather than the more commonly used WGS84 system.
For Archaeology datasets, use
`<http://www.opengis.net/def/crs/EPSG/0/28992>`.

A mapping for that 'dansTemporalSpatial' metadata block is not created yet, but there is a mapping that is relevant for the DataverseNL service. 

DataverseNL DCCD mapping:

```properties
# dccd has only one optional location (0..1). 
props.spatialDccd.predicate = dct:spatial
props.spatialDccd.as        = node-ref
props.spatialDccd.node      = locDccd
nodes.locDccd.kind          = bnode
nodes.locDccd.type          = dct:Location
nodes.geomDccd.kind                    = bnode
nodes.geomDccd.type                    = locn:Geometry
nodes.geomDccd.props.asWKT.predicate   = geo:asWKT
nodes.geomDccd.props.asWKT.as          = literal
nodes.geomDccd.props.asWKT.datatype    = geo:wktLiteral
nodes.geomDccd.props.asWKT.json.1      = $..dccd.fields[?(@.typeName=='dccd-location')].value[*]['dccd-longitude'].value
nodes.geomDccd.props.asWKT.json.2      = $..dccd.fields[?(@.typeName=='dccd-location')].value[*]['dccd-latitude'].value
nodes.geomDccd.props.asWKT.format      = <http://www.opengis.net/def/crs/OGC/1.3/CRS84> POINT((${1} ${2}))
nodes.locDccd.props.geometry.predicate = locn:geometry
nodes.locDccd.props.geometry.as        = node-ref
nodes.locDccd.props.geometry.node      = geomDccd
```
