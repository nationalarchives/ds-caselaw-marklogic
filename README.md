# The National Archives: Find Case Law

This repository is part of the [Find Case Law](https://caselaw.nationalarchives.gov.uk/) project at [The National Archives](https://www.nationalarchives.gov.uk/).

# Marklogic Database Configuration

This folder specifies the configuration of the Marklogic database used by the Case Law public access system.
It uses the [ml-gradle](https://github.com/marklogic/ml-gradle) to manage and maintain a versioned configuration.

For full details of what can be set in the files here, see the [ml-gradle documentation](https://github.com/marklogic-community/ml-gradle/wiki).
The file layout is explained in the [project layout documentation](https://github.com/marklogic-community/ml-gradle/wiki/Project-layout).

## Setup

1. Install `gradle`. On MacOS, you can use `brew install gradle`.

2. If you're running against anything other than development, copy `gradle-development.properties`
   to `gradle-{environment}.properties` and set the credentials and hostname for your Marklogic server.

## Release process

<!-- last_review: 2026-04-14 -->

1. Create a [new release](https://github.com/nationalarchives/ds-caselaw-marklogic/releases).
1. Set the tag and release name to `vX.Y.Z`, following semantic versioning.
1. Publish the release.

## Deployment

<!-- last_review: 2026-04-14 -->

MarkLogic changes are deployed manually to both staging and production.

1. Make sure you've created a [release](#release-process) and your local code is up to date.
1. Run `gradle mlDeploy -PenvironmentName={environment}`, with the appropriate environment name.

### Notes

- The `development` environment will be used by default if you don't specify `-PenvironmentName`.
- Deployment is idempotent, and will automatically configure databases, roles, triggers and modules.
- The DLS retention rule is applied by the `applyRetentionPolicy` task at the end of `mlDeploy`. (The
  `set-retention-policy` trigger only fires when the database comes online, which a deployment to a
  running server doesn't cause.) Without the rule, earlier versions of documents are not readable.

## Local Setup

The quickest way to get a local MarkLogic with test documents in it is:

```
docker network create caselaw
docker compose run --rm --build setup
```

Each app's user gets its own name as a password, for example `caselaw-editor-ui`. Run the `docker compose` command again
after changing the configuration.

The numbered steps below do this by hand, apart from the passwords, so apps then need to connect as `admin`.

### 1. Run a marklogic docker container

A `docker-compose.yml` file for running Marklogic locally is included.

It expects a `caselaw` docker network to be created already.

If it does not exist yet, run `docker network create caselaw`

Then run `docker-compose up -d` to start the service; it takes a minute or so, and will raise various HTTP errors if you visit `localhost:8000` before that point.

Note: There is currently a [known issue](https://github.com/marklogic/marklogic-docker/issues/212) with [marklogic-docker](https://github.com/marklogic/marklogic-docker) so instead you might need to run `development_scripts/run_local_docker`

### 2. Deploy the marklogic configuration

Run `gradle mlDeploy`. `-Penvironmentname` will default to `development`.

### 3. Make clients point to the local docker container

Ensure that `MARKLOGIC_HOST` in `.env` in the editor and public ui is set to `host.docker.internal` in `.env` and that the username and password are both `admin` if you want to use them with the local instance.

### 4. (Optional) Populate test fixtures in the local database

To load test fixtures, if you have `python3` installed you can run `development_scripts/populate_from_caselaw.py`. This will load a variety of documents.

You will first need to install the python dependencies for this script manually or by installing the poetry env and and deps via

`poetry install` as long as you have `poetry` installed on your sysren.

There are also other ways other importing data as detailed further down the readme but haven't been tested for a while.

You will need to run `./corb migrate-ncn` in the `corb2` directory to ensure the files have ids.

### 5. (Optional) Populate publication metrics

To create a small set of published documents with randomized publication metrics covering the last three months, run:

`python3 development_scripts/populate_metrics.py`

The script replaces only its own `metrics-seed` collection when rerun. It prints a replay command containing the
document count, random seed, and reference time; run that command to reproduce the same timestamps and metric values.

### 6. (Optional) Run unit tests

You can run the unit tests with `gradle mlUnitTest`. This relies on the tests being deployed; use `gradle mlDeploy` in the first instance,
and make sure that you have `gradle mlWatch -i` running to automatically deploy changes as you make them.

`gradle mlGenerateUnitTestSuite` will create a new stub test suite, and `gradle mlClearModulesDatabase` might be needed if you create
tests and then later delete them.

## Release versioning

The releases are currently manually tagged. Please do not deploy to production without tagging a release.
Currently there is no auto-deployment of releases, but we are using releases & tags to keep track of what
has been deployed to production.

To create a versioned release, use Github's [release process](https://github.com/nationalarchives/ds-caselaw-marklogic/releases)
to create a tag and generate release notes.

When deploying to production, check out the tag you want to deploy using (for example) `git checkout tags/v1.0.0`
then deploy from there. Git will put you into a "detatched head" state, and once you have finished deploying you can
switch back to the main branch (or any branch) by using `git checkout branchname` as normal.

TODO: Automatically deploy main to staging, and tags to production using CodeBuild.

## Bulk export

To export the latest versions of all documents, for instance for bulk processing, you can use:
` gradle mlExportToZip -PwhereUrisQuery="const dls = require('/MarkLogic/dls'); cts.uris('', [], dls.documentsQuery())" -PenvironmentName=<env> -PexportPath=export.zip`

### Marklogic URL Guide

- http://localhost:8000/ this is the query interface where you can browse documents in the `Judgments` database.
- http://localhost:8001/ this is the management console where you can administer your database.
- http://localhost:8002/ this is the monitoring dashboard.
- http://localhost:8011/ this is the application server for the Marklogic REST interface

All four URLs use basic auth, username and password are both `admin`.
