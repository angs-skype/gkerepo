output "cluster_name" {
  value = google_container_cluster.gke.name
}

output "artifact_registry_repo" {
  value = google_artifact_registry_repository.repo.repository_id
}

output "vpc_name" {
  value = google_compute_network.vpc.name
}
