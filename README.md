## This was originally written and produced by Angel Hernandez. I have made some minor adjustments based on some recent events.

# Overview

This respository is intended to serve as an example development environment for querying demo resources (thanks again Angel) loading in our multiple destinations. Angel has made multiple destinations with the same named connectors which is how this repo becomes easier to use (source.yml). 

# Models
The dbt packages are designed to be destination agnostic but the custom '/models' will succeed given a specific destination type. Here are a few connectors that we have pre-built SQL packages available for but the full list is available at (https://fivetran.com/docs/transformations/data-models). 

1. fivetran_log
2. facebook_ads
3. facebook_pages
4. github
5. google_ads
6. hubspot
7. jira
8. netsuite
9. salesforce
10. zendesk
11. stripe
12. twitter_ads
13. ad_reporting

## Custom Models
These can be found the `models` directory under `alation` and `final`, and showcase what it's like to run non-Fivetran-dbt-package models such as those than run custom SQL against data that is loaded by a given database connector.

Currently this repo is configured with the following destinations in the `Fivetran_Sales_Demo` Account. The data produced by the dbt transformations will be written to the schema `dbt_prod` in each of destinations below:
1. SNOWFLAKE_DEMO_01
2. REDSHIFT_DEMO_01
3. BIGQUERY_DEMO_01
4. POSTGRES_DEMO_01
5. AWS_DATABRICKS_DEMO_01
6. AZURE_DATABRICKS_DEMO_01

dbt Core Transformations are also available in the destinations below but have not be preconfigured since we do not support Fivetran dbt Packages for those destinations. We do however, support custom models, we just don't have very many yet that will work with these destinations
1. SQL_SERVER_DEMO_01
2. SYANPSE_DEMO_01


# Running Locally
To this repo locally you'll first need to start with cloning the repository. I'd suggest placing in your `~/Fivetran` folder. Run the command:
	`git clone https://github.com/fivetran/ts_dbt_transformations_demo.git ~/Fivetran`
Or if you're using SSH keys for git auth:
	`git@github.com:fivetran/s_dbt_transformations_demo.git ~/Fivetran`

You'll need to have version `1.6.0` of dbt or greater for this to work properly. For help setting up dbt locally and integrating with Fivetran you can follow the following docs (we actually leverage these for our Hands on Labs:
* https://docs.google.com/document/d/1khW4Wa2tPrdNPExZgd4n3NLzMI5N-kkOUQ2YJ3GC5Ck/edit#
* https://docs.google.com/document/d/1T7XVEmQ385ehu_E74qamYw_yKpaQ30YVIgkEgv8yeUc/edit#heading=h.j33fsj5purw6

## Important
The `profiles.yml` folder is specific to each individual. It sits in its own specific folder outside of the repository and it should **never be versioned** with the rest of your code. Fivetran automatically creates and maintains it's own `profiles.yml` file based on the configured destinations in your account and information entered in the DBT setup, so there's no need to push you local `profiles.yml` into git, or anywhere else. Doing so would just expose your password to everyone, which is bad.

## Commands to Try Out Locally
```sh
dbt run #runs everything in dbt_modules and models
dbt run --models fivetran_log #runs only the fivetran_log package
dbt run --models +zendesk #runs zendesk_source and zendesk packages
dbt run --mdoels +salesforce #runs salesforce_source and salesforce package
dbt run --models netsuite
dbt run --models +stripe
dbt run --models +github
dbt docs generate && dbt docs serve #generates docs per model based on the schema.yml and also shows the lineage graph
```

# How to Demo
Take a look at this [Slab article](https://fivetran.slab.com/posts/fivetran-dbt-transformations-demo-tj1d0xmq) for fully outlined demo flow.

Additionally, take a look at this [video](https://drive.google.com/file/d/1iYTbSgL9FKyBQQIW4RrR_C_JPY7CpXDq/view) for an overview of DBT and the demo flow outlined in the Slab article above.

# Contributing
Make a new branch and submit a PR. Include updates to this readme as needed. Please be sure to test locally and ensure that all the packages are still working correctly, e.g. `dbt run`.

# Tests
Ensure that `dbt run` completes with no errors. We'll work only formalizing this more. Include the output as a comment on the PR, for audit purposes.

# Issues
If you run into any bugs, see a typo, etc then create an github issue. If you know how to fix it, then create a PR.
