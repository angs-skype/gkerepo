terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# ---------------------------------------------------
# Enable Required APIs
# ---------------------------------------------------

resource "google_project_service" "services" {
  for_each = toset([
    "container.googleapis.com",
    "artifactregistry.googleapis.com",
    "compute.googleapis.com",
    "iam.googleapis.com"
  ])

  service = each.key
  disable_on_destroy = false
}

# ---------------------------------------------------
# VPC
# ---------------------------------------------------

resource "google_compute_network" "vpc" {
  name                    = "hello-vpc"
  auto_create_subnetworks = false
}

# ---------------------------------------------------
# Subnet
# ---------------------------------------------------

resource "google_compute_subnetwork" "subnet" {
  name          = "hello-subnet"
  ip_cidr_range = "10.10.0.0/16"
  region        = var.region
  network       = google_compute_network.vpc.id
}

# ---------------------------------------------------
# Artifact Registry
# ---------------------------------------------------

resource "google_artifact_registry_repository" "repo" {
  location      = var.region
  repository_id = "hello-repo"
  description   = "Docker repo for hello app"
  format        = "DOCKER"
}

# ---------------------------------------------------
# GKE Autopilot Cluster
# ---------------------------------------------------

resource "google_container_cluster" "gke" {
  name     = "hello-gke-cluster"
  location = var.region

  enable_autopilot = true
  deletion_protection = false

  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.subnet.id

  depends_on = [
    google_project_service.services
  ]
}
