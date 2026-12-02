
odissei_prod_DOIs = 10.34894/VOL0PF 10.17026/SS/0KMYER 10.57934/0B01E41080806C62 
ssh_prod_datasets_DOIs = 10.17026/SS/4NH0OC 10.17026/DANS-29F-VHGX 10.17026/SS/VVJKUP
dvnl_test_datasets_DOIs = 10.5072/TDVNL/4T9ETT
SSH_SHACL = SHACL/DANS-SSH-shacl.ttl
DVNL_SHACL = SHACL/DANS-DVNL-shacl.ttl
TMP_CAT_TTL = tmp/all.ttl

loop: tmp
	@for i in $(odissei_prod_DOIs); do \
		echo "$$i"; \
		curl -s "https://portal.odissei.nl/api/datasets/export?exporter=dcat3-turtle&persistentId=doi%3A$$i" -o "tmp/dataset_$$i.ttl"; \
	done

make clean:
	rm -rf tmp

tmp:
	mkdir -p tmp

tmp_ssh:
	mkdir -p tmp/ssh/


download_DVNL_datasets: clean tmp
	@echo "Downloading datasets from DVNL to tmp/ dir..."
	@for i in $(dvnl_test_datasets_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "Downloading dataset: https://test.dataverse.nl/api/datasets/export?exporter=dcat3-turtle&persistentId=doi:$$i"; \
 		curl -s "https://test.dataverse.nl/api/datasets/export?exporter=dcat3-turtle&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.ttl"; \
		curl -s "https://test.dataverse.nl/api/datasets/export?exporter=dcat3-jsonld&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.jsonld"; \
		curl -s "https://test.dataverse.nl/api/datasets/export?exporter=dcat3-rdfxml&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.rdf"; \
	done

test_DVNL_datasets: download_DVNL_datasets
	@echo "Running tests for DVNL datasets..."
	@for i in $(dvnl_test_datasets_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "----> Validating against SHACL shapes: $(DVNL_SHACL) <----"; \
		echo "--------> TTL <--------"; \
		shacl validate -s $(DVNL_SHACL) -d "tmp/dataset_$$safe.ttl" -q; \
# 		echo "--------> JSON-LD <--------"; \
# 		shacl validate -s $(DVNL_SHACL) -d "tmp/dataset_$$safe.jsonld" -q; \
#  		echo "--------> RDF-XML <--------"; \
#  		shacl validate -s $(DVNL_SHACL) -d "tmp/dataset_$$safe.rdf" -q; \
	done


download_SSH_prod_datasets: clean tmp_ssh
	@echo "Downloading datasets from SSH test DS to tmp/ssh-test dir..."

	@for i in $(ssh_prod_datasets_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "Downloading dataset: https://ssh.datastations.nl/dataset.xhtml?persistentId=doi:$$i"; \
 		curl -s "https://ssh.datastations.nl/api/datasets/export?exporter=dcat3-turtle&persistentId=doi%3A$$i" -o "tmp/ssh/dataset_$$safe.ttl"; \
 		curl -s "https://ssh.datastations.nl/api/datasets/export?exporter=dcat3-jsonld&persistentId=doi%3A$$i" -o "tmp/ssh/dataset_$$safe.jsonld"; \
  		curl -s "https://ssh.datastations.nl/api/datasets/export?exporter=dcat3-rdfxml&persistentId=doi%3A$$i" -o "tmp/ssh/dataset_$$safe.rdf"; \
	done

test_json_download:
	curl -s "https://ssh.datastations.nl/api/datasets/export?exporter=dcat3-jsonld&persistentId=doi%3A10.5072/TSS/4U6YE8" -o "tmp/ssh/x.jsonld"


test_SSH_prod_datasets: download_SSH_prod_datasets
	@echo "Running tests for SSH test datasets..."
	@echo "Downloading datasets from SSH test DS to tmp/ssh dir..."
	@for i in $(ssh_prod_datasets_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "----> Validating against SHACL shapes: $(SSH_SHACL) <----"; \
		echo "--------> TTL <--------"; \
		shacl validate -s $(SSH_SHACL) -d "tmp/ssh/dataset_$$safe.ttl" -q; \
		echo "--------> JSON-LD <--------"; \
		shacl validate -s $(SSH_SHACL) -d "tmp/ssh/dataset_$$safe.jsonld" -q; \
 		echo "--------> RDF-XML <--------"; \
 		shacl validate -s $(SSH_SHACL) -d "tmp/ssh/dataset_$$safe.rdf" -q; \
	done



download_ODP_prod_datasets: clean tmp
	@echo "Downloading datasets from ODISSEI staging portal to tmp/ dir..."
	@for i in $(odissei_prod_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "Downloading dataset: https://portal.odissei.nl/dataset.xhtml?persistentId=doi:$$i"; \
 		curl -s "https://portal.odissei.nl/api/datasets/export?exporter=dcat3-turtle&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.ttl"; \
 		curl -s "https://portal.odissei.nl/api/datasets/export?exporter=dcat3-jsonld&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.jsonld"; \
 		curl -s "https://portal.odissei.nl/api/datasets/export?exporter=dcat3-rdfxml&persistentId=doi%3A$$i" -o "tmp/dataset_$$safe.rdf"; \
	done

test_ODP_prod_datasets: download_ODP_prod_datasets
	@echo "Running tests for ODISSEI production Portal datasets..."
	@echo "Downloading datasets from ODISSEI production portal to tmp/ dir..."
	@for i in $(odissei_prod_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		echo "----> Validating against SHACL shapes: $(SSH_SHACL) <----"; \
		echo "--------> TTL <--------"; \
		shacl validate -s $(SSH_SHACL) -d "tmp/dataset_$$safe.ttl" -q; \
		echo "--------> JSON-LD <--------"; \
		shacl validate -s $(SSH_SHACL) -d "tmp/dataset_$$safe.jsonld" -q; \
		echo "--------> RDF-XML <--------"; \
		shacl validate -s $(SSH_SHACL) -d "tmp/dataset_$$safe.rdf" -q; \
	done

sparql_summary_ODP_prod_datasets: download_ODP_prod_datasets
	@echo "Generating SPARQL summary for ODISSEI production Portal datasets..."
	@for i in $(odissei_prod_DOIs); do \
		safe=$$(echo "$$i" | tr '/' '_'); \
		cat "tmp/dataset_$$safe.ttl" >> $(TMP_CAT_TTL); \
	done
	sparql --data "$(TMP_CAT_TTL)" --query sparql/datasets-details.rq
	rm $(TMP_CAT_TTL)

download_EU_data_theme: tmp
	@echo "Downloading EU data theme from https://publications.europa.eu/resource/authority/data-theme to tmp/ dir..."
	curl -H "Accept: application/rdf+xml" \
  	"https://publications.europa.eu/resource/authority/data-theme" \
  	-o "tmp/eu_data_theme.rdf"
	
eu_data_theme_query: download_EU_data_theme
	sparql --data "tmp/eu_data_theme.rdf" --query sparql/query-data-theme.rq --results=csv