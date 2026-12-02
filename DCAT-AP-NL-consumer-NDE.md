# The 'Netwerk Digitaal Erfgoed' (NDE) registry

The NDE registry will allow the public to find heritage datasets online. 
Information about the registry: [NDE Dataset Register](https://datasetregister.netwerkdigitaalerfgoed.nl/). 

The wish of DANS (via the SSHOC-NL project) is to have the DCAT-AP-NL metadata export of our datasets 'consumed' and made available by the NDE registry. 
For now the NDE is only interested in the 'Humanities' content of our SSH Datastation. The first of the DANS Datatstation to support the DCAT-AP-NL export is the SSH Datastation, so we will focus on the DCAT-AP exporter configuration of that Datastation. It might be that we want to have other datasets from  Datastations and or DataverseNL to be registered in the NDE in the future.  

While NDE registry supports other types of metadata, we want to use our DCAT-AP-NL exports because it is the most promising RDF based export that we are working on at DANS. The 'Schema.org' export was an alternative, but it is very limited right now and we are not going to put effort in improving it. 

The DCAT-AP metadata can be consumed by 'clients' like the NDE registry. However, NDE registry does not Harvest out OAI-PMH endpoint, instead we need to register our datasets (export links) and then the NDE registry will retrieve that on a regular basis. This is described in the [NDE registration documentation](https://docs.nde.nl/register/)

Automating the registration would mean that DANS has to do that harvesting (or aggregating) of the dataset URL's, which can be constructed from the persistent identifiers (PIDs, which are DOIs at DANS). With the 'list' of URL's we can then use the registration API that NDE provides to do that dataset registration. 
DANS has a Github repository that contains scripts to do that: [oai-to-nde](https://github.com/Dans-labs/oai-to-nde). 


## Fully automated process

We can keep track of the PIDs, or only the ones we need to register and possibly the failed ones.
To keep the registry in sync (up-to-date) with the SSH Datastation the OAI-PMH option to retrieve only identifiers for new or mutated datasets can be used.  
Automation tasks:
- Additions
  add new ones, we should therefore keep track of the new ones, otherwise we have to send everything all the time, which is not efficient. Note there is no problem in registering the same thing twice.
- Mutations of registered datasets are not a problem, because NDR retrieves it automatically, however the changed metadata could make it a validation 'failed' dataset. Failed datasets are removed from the registry and therefore must be re-registered. We need to keep track of the identifiers of those failed datasets in order to be able to do that. 
- Deletions
  If the dataset is completely removed, with DOI and all, the registry fails in retrieving and it gets marked removed.
  If it is deaccessions, we do have a resolving DOI and a dataset landing page; but that export will fail because the metadata request will give a HTTP 400 status (Bad Request) with an error message. This also makes validation fail and the registration of the dataset will be removed. 
  Note that there is an API endpoint for deleting datasets from the registry, but it is an 'administrative' action that requires some key or token. Since it is rare anyway, if we must we could request for deletions 'manually' by sending an email to the maintainers of the registry. 


## Validation

Before actually registering we need to make sure that the metadata that we expose does validate at the NDE registry, otherwise our datasets do not become available in the registry search site. 
The NDE registry provides an API fort this, but also a human friendly web-page [](). 

### Failures

When trying to validate a dataset that had a 'restricted' file, the validation failed. The registry tries to retrieve (might be a HEAD request) the file when there is a download URL specified in the metadata. Obviously that URL does not work if you have no permission to download. One could argue that the URL should not be exposed then, but we are trying to have the registry skip those URLs when the file is 'restricted`. When this change is not implemented we could re-configure our export plugin to differentiate the metadata for the files depending on the fact if it is restricted or not. In practice we would have to use two properties files; one for restricted and one for unrestricted, with the only difference that the restricted one lacks that URL. 

### Suggestions for improvements

The good thing about having your exported metadata consumed by another organization is that it forces you to (re)consider it's usefulness. With the initial implementation of the exporter we focussed on getting it valid according to DCAT-AP-NL, which means we need to supply the mandatory information. Only added extra information if it was both relatively simple to achieve and of some importance. 

The registry expose the metadata on its [datasets page](https://datasetregister.netwerkdigitaalerfgoed.nl/datasets), where it offers search and exploration functionality to the public. 
Searchers will read the metadata displayed there in order to asses it's relevance and getting useful information for further investigation. Because our exported metadata is a bit minimal we are missing important information, needed to answer the ever important what, when and where questions. 
Information that we can try to also export: 
- Language (what); of the content not the metadata
- Temporal coverage (when)
- Spatial coverage (where)

#### Language

We use the `language` field in the citation metadata block. 
For mapping we used the three-letter code from the TSV https://github.com/IQSS/dataverse/blob/master/scripts/api/data/metadatablocks/citation.tsv
These seem to be equal to the three-letter code (capitalized) in [the authority list](http://publications.europa.eu/resource/authority/language). 

Complete coverage of all almost eight thousand langues in that 'tsv' file seems unfeasible. English and Dutch are by far the most common ones, but we can also add some more, as shown below. 

The properties for the datasets that can be used to map to `dct:language` in DCAT-AP. 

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

__NOTE__ mapping "Spanish, Castilian" to SPA is special because we need to escape spaces in that property name

#### Temporal coverage

We use the `timePeriodCovered` field from the citation metadata block. 
Because it is structured we need to use a separate properties file for this. 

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

It might not be used much on SSH Datastation, but possibly much more on the DataverseNL service, where we have the substantial DCCD sub-verse with dendrochronological data on dating of wooden objects. 
DataverseNL (DCCD) mapping:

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


#### Spatial coverage

We can use the geospatial metadata block for that. 
This `geospatial` block can have multiple `geographicBoundingBox`'s, but we only use the first one for now, otherwise we need to create a separate properties file for that. The properties below are copied (with minor adjustments) from the examples in the DCAT-AP exporter plugin code. 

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


Here again SSH might not have much of these but DCCD does have it and more so, we have lots of coordinates in the Archaeology Datastation. Archaeology is using a coordinate system that is not de commonly used WGS84, but instead the Dutch 'Rijksdriehoek' coordinates. For Archaeology we should use `<http://www.opengis.net/def/crs/EPSG/0/28992>`. 

DataverseNL: 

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
