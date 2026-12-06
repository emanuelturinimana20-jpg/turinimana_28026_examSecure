# ExamSecure

## Student Information

- **Name:** Turinimana Emanuel
- **Student ID:** 28026

## Project Overview

ExamSecure is a repository for developing a secure academic examination management and monitoring system. It brings together research evidence, project documentation, presentation materials, raw data, database assets, and future innovation work in a structured layout.

## Repository Structure

- `docs/research/` - Research log and supporting academic sources
- `docs/proposal/` - Project proposal documents
- `docs/presentation/` - Presentation slides and related materials
- `data/` - Raw and processed project datasets
- `database/` - Database design and implementation files for future phases
- `innovation/` - Innovative features and experimental work for future phases

## Phase I – Business Process Modeling

- **Selected business process:** `[Student to enter the selected ExamSecure business process after independent research]`
- **Modeling tool:** `[draw.io, Lucidchart, or Canva]`
- **Published diagram link:** `[Add the direct public/viewable diagram link after publishing it in the selected tool]`
- **Supporting explanation:** `[Link to docs/business_process/business_process_explanation.pdf]`

The diagram and one-page explanation must be created independently and uploaded to `docs/business_process/`.

## Phase 2: Data Preparation

The raw Phase 2 dataset is stored at:

`data/raw/exam_data.csv`

The raw data file has 649 records covering the Portuguese course subset and 33 columns. The quality findings are documented in [data/dataset_card.md](data/dataset_card.md).

## Phase II – Logical Data Design

- [Normalization process](docs/design/normalization.md)
- [Field mapping and logical data dictionary](docs/design/data_dictionary.md)
- **Published logical ERD link:** `[Add the direct public/viewable draw.io or Lucidchart link]`
- **Logical ERD file:** `[Add the editable ERD file to docs/design/]`

The logical ERD must use Crow's Foot notation and logical data types such as String, Number, and Date.

## Phase III – Oracle Database Setup

- **Project:** ExamSecure
- **Student:** Turinimana Emanuel (ID 28026)
- **Group:** monday
- **PDB:** `monday_28026_turinimana_exa_db`

The numbered SQL scripts in `database/setup/` are intended to be run in order.
Before running `01_create_pdb.sql`, replace its password placeholder with a
private, strong password. The scripts use local Oracle data-file paths and may
need adjustment on another installation.

The `screenshots/` directory contains SQL Developer DBA-panel and query-output
evidence. The local EM Express URL returned HTTP 501, so no successful EM
Express screenshot is included. Each included evidence screenshot shows the
project PDB in the connection tree or query output, along with the desktop
date/time where visible.

## Repository Status

The repository is organized for phased development. Future work will expand the database schema, examination management features, analytics, and security controls.
